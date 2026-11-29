import 'alerts_stub.dart' if (dart.library.io) 'alerts_io.dart' as impl;

Future<bool> requestAlerts() => impl.requestAlerts();

Future<void> showAlert({required String title, required String body}) {
  return impl.showAlert(title: title, body: body);
}
