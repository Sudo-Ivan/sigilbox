import CoreNFC
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, NFCTagReaderSessionDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private var hardwareResult: FlutterResult?
  private var hardwareChallenge = Data()
  private var hardwareSlot: UInt8 = 0x38
  private var hardwareSession: NFCTagReaderSession?

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "dev.quad4.sigilbox/guard",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      switch call.method {
      case "setAwake":
        let on = (call.arguments as? [String: Any])?["on"] as? Bool ?? false
        UIApplication.shared.isIdleTimerDisabled = on
        result(nil)
      case "hardwareHmac":
        self.startHardware(call: call, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    let alerts = FlutterMethodChannel(
      name: "dev.quad4.sigilbox/alerts",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    alerts.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any]
      switch call.method {
      case "request":
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { ok, _ in
          DispatchQueue.main.async { result(ok) }
        }
      case "show":
        let content = UNMutableNotificationContent()
        content.title = args?["title"] as? String ?? "Sigilbox"
        content.body = args?["body"] as? String ?? ""
        let request = UNNotificationRequest(
          identifier: "sigilbox.confirmations",
          content: content,
          trigger: nil
        )
        UNUserNotificationCenter.current().add(request) { _ in
          DispatchQueue.main.async { result(nil) }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func startHardware(call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    let encoded = args?["challenge"] as? String ?? ""
    let slot = args?["slot"] as? Int ?? 2
    guard let challenge = Data(base64Encoded: encoded), !challenge.isEmpty else {
      result(FlutterError(code: "hardware", message: "Hardware key was not read", details: nil))
      return
    }
    guard NFCTagReaderSession.readingAvailable else {
      result(FlutterError(code: "hardware", message: "NFC is not available", details: nil))
      return
    }
    hardwareResult = result
    hardwareChallenge = challenge
    hardwareSlot = slot == 1 ? 0x30 : 0x38
    let session = NFCTagReaderSession(pollingOption: .iso14443, delegate: self, queue: nil)
    session?.alertMessage = "Hold the hardware key near the top of the phone"
    hardwareSession = session
    session?.begin()
  }

  func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

  func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
    finishHardware(message: "Hardware key was not read")
  }

  func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
    guard let tag = tags.first, case let .iso7816(iso) = tag else {
      session.invalidate(errorMessage: "Hold a hardware key on the phone")
      return
    }
    session.connect(to: tag) { [weak self] error in
      guard let self = self else { return }
      if error != nil {
        session.invalidate(errorMessage: "Hardware key was not read")
        return
      }
      let aid = Data([0xA0, 0x00, 0x00, 0x05, 0x27, 0x20, 0x01])
      let select = NFCISO7816APDU(
        instructionClass: 0x00,
        instructionCode: 0xA4,
        p1Parameter: 0x04,
        p2Parameter: 0x00,
        data: aid,
        expectedResponseLength: 32
      )
      iso.sendCommand(apdu: select) { _, _, _, selectError in
        if selectError != nil {
          session.invalidate(errorMessage: "Hardware key was not read")
          return
        }
        let command = NFCISO7816APDU(
          instructionClass: 0x00,
          instructionCode: 0x01,
          p1Parameter: self.hardwareSlot,
          p2Parameter: 0x00,
          data: self.hardwareChallenge,
          expectedResponseLength: 20
        )
        iso.sendCommand(apdu: command) { data, sw1, sw2, commandError in
          if commandError != nil || sw1 != 0x90 || sw2 != 0x00 || data.count < 20 {
            session.invalidate(errorMessage: "The hardware key rejected the challenge")
            return
          }
          let mac = data.prefix(20).base64EncodedString()
          session.alertMessage = "Hardware key read"
          session.invalidate()
          self.finishHardware(value: mac)
        }
      }
    }
  }

  private func finishHardware(value: String? = nil, message: String? = nil) {
    let pending = hardwareResult
    hardwareResult = nil
    hardwareSession = nil
    if let value = value {
      pending?(value)
    } else if pending != nil {
      pending?(FlutterError(code: "hardware", message: message, details: nil))
    }
  }
}
