import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/services/vault_file_prefs.dart'
    if (dart.library.io) 'package:sigilbox/services/vault_file_io.dart'
    as backend;

export 'package:sigilbox/services/vault_backend.dart';

VaultFile openVaultFile() => backend.createVaultFile();
