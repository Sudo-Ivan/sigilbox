#ifndef SIGILBOX_SANDBOX_H_
#define SIGILBOX_SANDBOX_H_

#include <cstdint>
#include <string>
#include <vector>

namespace sigilbox {

// One path in the allow list. fs_rights is a mask of LANDLOCK_ACCESS_FS_*
// bits; rights the running kernel does not know are dropped when applied.
struct SandboxRule {
  std::string path;
  uint64_t fs_rights;
};

struct SandboxConfig {
  std::vector<SandboxRule> rules;
};

struct SandboxResult {
  bool no_new_privs = false;
  bool dumpable_off = false;
  bool core_off = false;
  bool landlock = false;
  int abi = 0;
  std::string reason;
};

// Right masks for the three kinds of rules. The masks may name rights newer
// than the detected ABI; SandboxApply intersects them with the handled mask.
uint64_t SandboxRightsReadOnly();
uint64_t SandboxRightsReadExec();
uint64_t SandboxRightsReadWrite();

// Builds the standard allow list for the real app from the environment
// (HOME, XDG variables, /proc/self/exe). Paths that do not exist are kept in
// the list; SandboxApply skips them silently.
SandboxConfig SandboxDefaultConfig();

// Applies prctl/seccomp-adjacent hardening always, then restricts the process
// with Landlock on a best-effort basis. Never aborts the process: failures
// degrade to a narrower sandbox and are reported in the result.
SandboxResult SandboxApply(const SandboxConfig& config);

// The result of the most recent SandboxApply call in this process.
const SandboxResult& SandboxLastResult();

}  // namespace sigilbox

#endif  // SIGILBOX_SANDBOX_H_
