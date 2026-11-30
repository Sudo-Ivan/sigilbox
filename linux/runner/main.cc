#include "my_application.h"

#include "sandbox.h"

int main(int argc, char** argv) {
  // Sandbox before any toolkit code or untrusted input is parsed.
  sigilbox::SandboxApply(sigilbox::SandboxDefaultConfig());
  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
