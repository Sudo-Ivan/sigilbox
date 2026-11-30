// Apps whose export files the importer reads, used by the import dialog and
// the README so both stay in sync.
import 'package:sigilbox/l10n/l10n.dart';

List<String> supportedImportApps(AppLocalizations l10n) => [
  l10n.importFmtSigilbox,
  l10n.importFmtAegis,
  l10n.importFmtAndotp,
  l10n.importFmtTwofas,
  l10n.importFmtStratum,
  l10n.importFmtProton,
  l10n.importFmtBitwarden,
  l10n.importFmtFreeotp,
  l10n.importFmtRaivo,
  l10n.importFmtGoogle,
  l10n.importFmtSteam,
  l10n.importFmtOtpauth,
  l10n.importFmtQr,
];
