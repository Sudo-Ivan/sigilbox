// Compiles against linux/runner/sandbox.cc and verifies the sandbox in a
// forked child against temporary directories. Exit code is non-zero when any
// check fails.

#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/prctl.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

#include "../linux/runner/sandbox.h"

namespace {

int failures = 0;

void Check(bool ok, const char* what) {
  printf("%s %s\n", ok ? "ok  " : "FAIL", what);
  if (!ok) failures++;
}

std::string Join(const std::string& a, const char* b) {
  return a + "/" + b;
}

bool WriteFile(const std::string& path, const char* text) {
  int fd = open(path.c_str(), O_WRONLY | O_CREAT | O_TRUNC, 0600);
  if (fd < 0) return false;
  ssize_t n = write(fd, text, strlen(text));
  close(fd);
  return n > 0;
}

bool TryRead(const std::string& path, int* err) {
  int fd = open(path.c_str(), O_RDONLY);
  if (fd < 0) {
    *err = errno;
    return false;
  }
  char buf[8];
  (void)read(fd, buf, sizeof(buf));
  close(fd);
  return true;
}

bool TryWrite(const std::string& path, int* err) {
  int fd = open(path.c_str(), O_WRONLY | O_CREAT | O_TRUNC, 0600);
  if (fd < 0) {
    *err = errno;
    return false;
  }
  close(fd);
  return true;
}

bool TryExec(const std::string& path) {
  pid_t pid = fork();
  if (pid == 0) {
    execl(path.c_str(), path.c_str(), nullptr);
    _exit(errno == EACCES ? 42 : 43);
  }
  int status = 0;
  waitpid(pid, &status, 0);
  if (WIFEXITED(status)) {
    if (WEXITSTATUS(status) == 0) return true;    // executed
    if (WEXITSTATUS(status) == 42) return false;  // refused with EACCES
  }
  return false;
}

int ChildMain(const char* root) {
  std::string base = root;
  std::string allowed_rw = base + "/data";
  std::string allowed_ro = base + "/etc";
  std::string allowed_rx = base + "/bin";
  std::string outside = base + "/outside";

  sigilbox::SandboxConfig config;
  config.rules.push_back({allowed_rw, sigilbox::SandboxRightsReadWrite()});
  config.rules.push_back({allowed_ro, sigilbox::SandboxRightsReadOnly()});
  config.rules.push_back(
      {Join(base, "single.txt"), sigilbox::SandboxRightsReadOnly()});
  config.rules.push_back({allowed_rx, sigilbox::SandboxRightsReadExec()});
  config.rules.push_back({"/tmp", sigilbox::SandboxRightsReadWrite()});
  config.rules.push_back({"/dev", sigilbox::SandboxRightsReadWrite()});
  // Needed so the dynamic loader and libc keep working in the exec test.
  config.rules.push_back({"/usr", sigilbox::SandboxRightsReadExec()});
  config.rules.push_back({"/lib", sigilbox::SandboxRightsReadExec()});
  config.rules.push_back({"/lib64", sigilbox::SandboxRightsReadExec()});
  config.rules.push_back({"/bin", sigilbox::SandboxRightsReadExec()});
  config.rules.push_back({"/etc", sigilbox::SandboxRightsReadOnly()});
  config.rules.push_back({"/proc", sigilbox::SandboxRightsReadOnly()});

  sigilbox::SandboxResult result = sigilbox::SandboxApply(config);
  Check(result.no_new_privs, "PR_SET_NO_NEW_PRIVS applied");
  Check(result.dumpable_off, "PR_SET_DUMPABLE cleared");
  Check(result.core_off, "RLIMIT_CORE cleared");
  if (!result.landlock) {
    printf("skip: no Landlock (%s)\n", result.reason.c_str());
    return 99;
  }
  printf("info: Landlock ABI %d active\n", result.abi);

  int err = 0;

  // A rule on a plain file makes exactly that file readable.
  Check(TryRead(Join(base, "single.txt"), &err),
        "read inside single-file rule");

  // Reading outside the allow list must fail with EACCES.
  bool read_outside = TryRead(Join(outside, "secret.txt"), &err);
  Check(!read_outside && err == EACCES, "read outside allow list is EACCES");

  // Reading a file in a read-write rule works, writing works too.
  Check(TryRead(Join(allowed_rw, "kept.txt"), &err), "read inside rw rule");
  Check(TryWrite(Join(allowed_rw, "new.txt"), &err), "write inside rw rule");

  // Writing inside the read-only rule must fail.
  bool wrote_ro = TryWrite(Join(allowed_ro, "nope.txt"), &err);
  Check(!wrote_ro && err == EACCES, "write inside read-only rule refused");

  // Executing a binary from the exec-allowed dir works, from /tmp not.
  Check(TryExec(Join(allowed_rx, "true-copy")), "exec inside exec rule works");
  Check(!TryExec("/tmp/llx-true-copy"), "exec from /tmp is refused");

  // Process hardening visible to the process itself.
  Check(prctl(PR_GET_NO_NEW_PRIVS, 0, 0, 0, 0) == 1, "no_new_privs visible");
  Check(prctl(PR_GET_DUMPABLE, 0, 0, 0, 0) == 0, "dumpable visible as 0");
  struct rlimit rl = {0, 0};
  getrlimit(RLIMIT_CORE, &rl);
  Check(rl.rlim_cur == 0, "core limit is zero");

  return failures == 0 ? 0 : 1;
}

}  // namespace

int main() {
  // The tree must live outside /tmp because the test config grants read and
  // write on /tmp and Landlock unions rules across the hierarchy.
  const char* home = getenv("HOME");
  std::string tmpl =
      std::string(home != nullptr ? home : "/var/tmp") + "/llx-test-XXXXXX";
  char* root = mkdtemp(tmpl.data());
  if (root == nullptr) {
    perror("mkdtemp");
    return 2;
  }
  std::string base = root;
  for (const char* dir : {"data", "etc", "bin", "outside"}) {
    mkdir(Join(base, dir).c_str(), 0700);
  }
  if (!WriteFile(Join(base, "outside/secret.txt"), "secret") ||
      !WriteFile(Join(base, "data/kept.txt"), "kept") ||
      !WriteFile(Join(base, "etc/settings.ini"), "ini") ||
      !WriteFile(Join(base, "single.txt"), "one")) {
    fprintf(stderr, "setup failed\n");
    return 2;
  }
  // Copy a known-good binary into the exec-allowed dir and into /tmp.
  std::string copy = "cp /bin/true " + Join(base, "bin/true-copy") +
                     " && cp /bin/true /tmp/llx-true-copy";
  if (system(copy.c_str()) != 0) {
    fprintf(stderr, "setup copy failed\n");
    return 2;
  }

  pid_t pid = fork();
  if (pid == 0) {
    int code = ChildMain(root);
    fflush(stdout);
    _exit(code);
  }
  int status = 0;
  waitpid(pid, &status, 0);
  std::string cleanup = "rm -rf " + base + " /tmp/llx-true-copy";
  (void)system(cleanup.c_str());
  if (!WIFEXITED(status)) {
    printf("FAIL child crashed\n");
    return 2;
  }
  if (WEXITSTATUS(status) == 99) {
    printf("Landlock unavailable, nothing enforced\n");
    return 99;
  }
  if (WEXITSTATUS(status) != 0) {
    printf("FAILURES in child\n");
    return 1;
  }
  printf("all landlock checks passed\n");
  return 0;
}
