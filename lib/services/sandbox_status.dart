import 'sandbox_status_stub.dart'
    if (dart.library.io) 'sandbox_status_io.dart'
    as backend;

class SandboxStatus {
  const SandboxStatus({
    required this.landlock,
    required this.abi,
    required this.noNewPrivs,
    required this.dumpable,
    required this.reason,
  });

  final bool landlock;
  final int abi;
  final bool noNewPrivs;
  final bool dumpable;
  final String reason;

  String describe() {
    if (landlock) return 'on (Landlock ABI $abi)';
    if (reason.isNotEmpty) return 'off ($reason)';
    return 'off';
  }
}

Future<SandboxStatus?> readSandboxStatus() => backend.readSandboxStatus();
