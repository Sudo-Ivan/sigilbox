#include "sandbox.h"

#include <errno.h>
#include <fcntl.h>
#include <pwd.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/prctl.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <unistd.h>

#include <linux/landlock.h>

// Syscall numbers are the same on every architecture because these calls
// were added after the per-architecture tables were unified.
#define SIGILBOX_SYS_LANDLOCK_CREATE_RULESET 444
#define SIGILBOX_SYS_LANDLOCK_ADD_RULE 445
#define SIGILBOX_SYS_LANDLOCK_RESTRICT_SELF 446

// Older build headers may not know the newer rights. Only the bit values
// matter and they are stable across kernel versions.
#ifndef LANDLOCK_ACCESS_FS_REFER
#define LANDLOCK_ACCESS_FS_REFER (1ULL << 13)
#endif
#ifndef LANDLOCK_ACCESS_FS_TRUNCATE
#define LANDLOCK_ACCESS_FS_TRUNCATE (1ULL << 14)
#endif
#ifndef LANDLOCK_ACCESS_FS_IOCTL_DEV
#define LANDLOCK_ACCESS_FS_IOCTL_DEV (1ULL << 15)
#endif

namespace sigilbox {

namespace {

int LandlockCreateRuleset(const struct landlock_ruleset_attr* attr,
                          size_t size,
                          uint32_t flags) {
  return syscall(SIGILBOX_SYS_LANDLOCK_CREATE_RULESET, attr, size, flags);
}

int LandlockAddRule(int ruleset_fd,
                    enum landlock_rule_type type,
                    const void* attr,
                    uint32_t flags) {
  return syscall(SIGILBOX_SYS_LANDLOCK_ADD_RULE, ruleset_fd, type, attr, 0,
                 flags);
}

int LandlockRestrictSelf(int ruleset_fd, uint32_t flags) {
  return syscall(SIGILBOX_SYS_LANDLOCK_RESTRICT_SELF, ruleset_fd, 0, flags);
}

constexpr uint64_t kFsBase =
    LANDLOCK_ACCESS_FS_EXECUTE | LANDLOCK_ACCESS_FS_WRITE_FILE |
    LANDLOCK_ACCESS_FS_READ_FILE | LANDLOCK_ACCESS_FS_READ_DIR |
    LANDLOCK_ACCESS_FS_REMOVE_DIR | LANDLOCK_ACCESS_FS_REMOVE_FILE |
    LANDLOCK_ACCESS_FS_MAKE_CHAR | LANDLOCK_ACCESS_FS_MAKE_DIR |
    LANDLOCK_ACCESS_FS_MAKE_REG | LANDLOCK_ACCESS_FS_MAKE_SOCK |
    LANDLOCK_ACCESS_FS_MAKE_FIFO | LANDLOCK_ACCESS_FS_MAKE_BLOCK |
    LANDLOCK_ACCESS_FS_MAKE_SYM;

// All filesystem rights the kernel can know about up to ABI 5, except
// LANDLOCK_ACCESS_FS_RESOLVE_UNIX which must stay unhandled so that X11,
// D-Bus and libsecret keep working.
uint64_t HandledFsRights(int abi) {
  uint64_t mask = kFsBase;
  if (abi >= 2) mask |= LANDLOCK_ACCESS_FS_REFER;
  if (abi >= 3) mask |= LANDLOCK_ACCESS_FS_TRUNCATE;
  if (abi >= 5) mask |= LANDLOCK_ACCESS_FS_IOCTL_DEV;
  return mask;
}

SandboxResult g_result;

std::string DirName(const std::string& path) {
  size_t slash = path.find_last_of('/');
  if (slash == std::string::npos || slash == 0) return "/";
  return path.substr(0, slash);
}

std::string ExeDir() {
  char buf[4096];
  ssize_t len = readlink("/proc/self/exe", buf, sizeof(buf) - 1);
  if (len <= 0) return "";
  buf[len] = '\0';
  return DirName(buf);
}

std::string EnvOr(const char* name, const std::string& fallback) {
  const char* value = getenv(name);
  if (value != nullptr && value[0] != '\0') return value;
  return fallback;
}

// Parses XDG_DOCUMENTS_DIR="$HOME/Documents" style lines from
// ~/.config/user-dirs.dirs and returns the expanded paths for the keys we
// care about.
std::vector<std::string> XdgUserDirs(const std::string& home) {
  std::vector<std::string> out;
  const char* keys[] = {"XDG_DESKTOP_DIR", "XDG_DOCUMENTS_DIR",
                        "XDG_DOWNLOAD_DIR"};
  std::string file = home + "/.config/user-dirs.dirs";
  FILE* fp = fopen(file.c_str(), "r");
  if (fp != nullptr) {
    char line[2048];
    while (fgets(line, sizeof(line), fp) != nullptr) {
      for (const char* key : keys) {
        std::string prefix = std::string(key) + "=";
        if (strncmp(line, prefix.c_str(), prefix.size()) != 0) continue;
        std::string value = line + prefix.size();
        while (!value.empty() &&
               (value.back() == '\n' || value.back() == '\r' ||
                value.back() == '"' || value.back() == ' ')) {
          value.pop_back();
        }
        size_t start = value.find_first_not_of("\" ");
        if (start != std::string::npos) value = value.substr(start);
        const std::string token = "$HOME";
        if (value.compare(0, token.size(), token) == 0) {
          value = home + value.substr(token.size());
        }
        if (!value.empty() && value[0] == '/') out.push_back(value);
      }
    }
    fclose(fp);
  }
  if (out.empty()) {
    for (const char* leaf : {"Desktop", "Documents", "Downloads"}) {
      out.push_back(home + "/" + leaf);
    }
  }
  return out;
}

void Add(std::vector<SandboxRule>* rules, const std::string& path,
         uint64_t rights) {
  if (path.empty() || path[0] != '/') return;
  rules->push_back({path, rights});
}

}  // namespace

uint64_t SandboxRightsReadOnly() {
  return LANDLOCK_ACCESS_FS_READ_FILE | LANDLOCK_ACCESS_FS_READ_DIR;
}

uint64_t SandboxRightsReadExec() {
  return SandboxRightsReadOnly() | LANDLOCK_ACCESS_FS_EXECUTE;
}

uint64_t SandboxRightsReadWrite() {
  // Everything except EXECUTE: writable locations must never produce
  // executable files.
  return HandledFsRights(5) & ~((uint64_t)LANDLOCK_ACCESS_FS_EXECUTE);
}

SandboxConfig SandboxDefaultConfig() {
  SandboxConfig config;
  std::vector<SandboxRule>* rules = &config.rules;
  const uint64_t ro = SandboxRightsReadOnly();
  const uint64_t rx = SandboxRightsReadExec();
  const uint64_t rw = SandboxRightsReadWrite();

  // The application bundle: the binary, its lib/ and data/ children. Covers
  // AppImage mounts under /tmp/.mount_* because it follows /proc/self/exe.
  Add(rules, ExeDir(), rx);

  // System code and libraries.
  for (const char* path : {"/usr", "/lib", "/lib64", "/bin", "/sbin", "/opt"}) {
    Add(rules, path, rx);
  }

  // System configuration and kernel interfaces. GTK and the YubiKey lookup
  // read /sys/class/hidraw, fontconfig reads /etc/fonts.
  for (const char* path : {"/etc", "/proc", "/sys"}) {
    Add(rules, path, ro);
  }

  // /run is read-only except the user's runtime directory, which carries the
  // Wayland, D-Bus and PipeWire sockets and must be writable.
  Add(rules, "/run", ro);
  std::string runtime = EnvOr("XDG_RUNTIME_DIR", "");
  if (!runtime.empty()) Add(rules, runtime, rw);

  // Device nodes, DRI rendering and shared memory.
  Add(rules, "/dev", rw);

  Add(rules, "/tmp", rw);

  // GLib and GTK resolve configuration against the passwd entry, not the
  // HOME variable, so use the passwd home when it exists. When the two
  // differ (tests, sudo), both are covered.
  std::vector<std::string> homes;
  const std::string env_home = EnvOr("HOME", "");
  struct passwd* pw = getpwuid(getuid());
  if (pw != nullptr && pw->pw_dir != nullptr && pw->pw_dir[0] == '/') {
    homes.push_back(pw->pw_dir);
  }
  if (!env_home.empty() &&
      (homes.empty() || homes.front() != env_home)) {
    homes.push_back(env_home);
  }
  for (const std::string& home : homes) {
    // Mesa and fontconfig caches.
    Add(rules, EnvOr("XDG_CACHE_HOME", home + "/.cache"), rw);
    // The vault, settings and secure state live here.
    std::string data_home = EnvOr("XDG_DATA_HOME", home + "/.local/share");
    Add(rules, data_home + "/dev.quad4.sigilbox", rw);
    // Desktop integration files GTK reads.
    for (const char* path :
         {"/.config/gtk-3.0", "/.config/dconf", "/.config/fontconfig",
          "/.local/share/fonts", "/.local/share/icons", "/.fonts"}) {
      Add(rules, home + path, ro);
    }
    // X11 authentication cookie, read by libX11 at connect time.
    Add(rules, home + "/.Xauthority", ro);
    const char* xauthority = getenv("XAUTHORITY");
    if (xauthority != nullptr && xauthority[0] == '/') {
      Add(rules, xauthority, ro);
    }
    // Import and export targets the user picks in the file chooser.
    for (const std::string& dir : XdgUserDirs(home)) {
      Add(rules, dir, rw);
    }
  }
  const char* user = getenv("USER");
  for (const char* path : {"/media", "/mnt"}) {
    Add(rules, path, rw);
  }
  if (user != nullptr && user[0] != '\0') {
    Add(rules, std::string("/run/media/") + user, rw);
  }
  return config;
}

SandboxResult SandboxApply(const SandboxConfig& config) {
  SandboxResult result;

  if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) == 0) result.no_new_privs = true;
  if (prctl(PR_SET_DUMPABLE, 0, 0, 0, 0) == 0) result.dumpable_off = true;
  struct rlimit core_limit = {0, 0};
  if (setrlimit(RLIMIT_CORE, &core_limit) == 0) result.core_off = true;

  const char* disabled = getenv("SIGILBOX_NO_SANDBOX");
  if (disabled != nullptr && strcmp(disabled, "1") == 0) {
    result.reason = "disabled by SIGILBOX_NO_SANDBOX";
    g_result = result;
    return result;
  }
  if (access("/.flatpak-info", F_OK) == 0) {
    result.reason = "running inside Flatpak";
    g_result = result;
    return result;
  }

  int abi = LandlockCreateRuleset(nullptr, 0, LANDLOCK_CREATE_RULESET_VERSION);
  if (abi < 1) {
    result.reason = "Landlock is not available in this kernel";
    g_result = result;
    return result;
  }
  result.abi = abi;
  const uint64_t handled = HandledFsRights(abi);

  struct landlock_ruleset_attr ruleset = {};
  ruleset.handled_access_fs = handled;
  // Only the first field carries meaning here, so pass its exact size. Smaller
  // sizes are valid on every kernel and never name newer fields.
  int ruleset_fd = LandlockCreateRuleset(
      &ruleset, offsetof(struct landlock_ruleset_attr, handled_access_fs) +
                    sizeof(ruleset.handled_access_fs),
      0);
  if (ruleset_fd < 0) {
    result.reason = std::string("ruleset failed: ") + strerror(errno);
    g_result = result;
    return result;
  }

  int added = 0;
  for (const SandboxRule& rule : config.rules) {
    int path_fd = open(rule.path.c_str(), O_PATH | O_CLOEXEC);
    if (path_fd < 0) {
      // Paths that do not exist are skipped silently.
      continue;
    }
    struct stat info = {};
    uint64_t rights = rule.fs_rights & handled;
    if (fstat(path_fd, &info) == 0 && !S_ISDIR(info.st_mode)) {
      // Rules for plain files may not carry directory-only rights.
      rights &= ~((uint64_t)LANDLOCK_ACCESS_FS_READ_DIR);
    }
    struct landlock_path_beneath_attr beneath = {};
    beneath.allowed_access = rights;
    beneath.parent_fd = path_fd;
    if (LandlockAddRule(ruleset_fd, LANDLOCK_RULE_PATH_BENEATH, &beneath, 0) ==
        0) {
      added++;
    }
    close(path_fd);
  }
  if (added == 0) {
    close(ruleset_fd);
    result.reason = "no Landlock rules could be applied";
    g_result = result;
    return result;
  }

  if (LandlockRestrictSelf(ruleset_fd, 0) != 0) {
    close(ruleset_fd);
    result.reason = std::string("restrict failed: ") + strerror(errno);
    g_result = result;
    return result;
  }
  close(ruleset_fd);
  result.landlock = true;
  result.reason = "";
  g_result = result;
  return result;
}

const SandboxResult& SandboxLastResult() { return g_result; }

}  // namespace sigilbox
