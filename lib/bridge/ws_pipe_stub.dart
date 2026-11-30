import 'package:sigilbox/sync/sync_channel.dart';

Future<SyncPipe> connectWebSocket(
  String url, {
  Duration timeout = const Duration(seconds: 8),
}) {
  throw UnsupportedError('websockets unavailable');
}
