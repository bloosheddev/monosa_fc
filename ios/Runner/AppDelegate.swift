import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

// Symmetric landscape safe areas alone cannot tell us which edge has the camera.
@objc(MonosaViewController)
class MonosaViewController: FlutterViewController, FlutterStreamHandler {
  private var alertPlayer: AVAudioPlayer?
  private var alertChannel: FlutterMethodChannel?
  private var send: FlutterEventSink?
  private var channel: FlutterEventChannel?

  override func viewDidLoad() {
    super.viewDidLoad()
    alertChannel = FlutterMethodChannel(name: "monosa/alert", binaryMessenger: binaryMessenger)
    alertChannel?.setMethodCallHandler { [weak self] call, result in
      guard let self = self, call.method == "play",
            let wave = call.arguments as? FlutterStandardTypedData else {
        result(FlutterMethodNotImplemented)
        return
      }
      do {
        if self.alertPlayer == nil {
          try AVAudioSession.sharedInstance().setCategory(.ambient)
          self.alertPlayer = try AVAudioPlayer(data: wave.data)
        }
        self.alertPlayer?.currentTime = 0
        self.alertPlayer?.play()
        result(nil)
      } catch {
        result(FlutterError(code: "audio", message: error.localizedDescription, details: nil))
      }
    }
    channel = FlutterEventChannel(name: "monosa/cameraOnLeft", binaryMessenger: binaryMessenger)
    channel?.setStreamHandler(self)
  }

  private func reportSide() {
    let scene = view.window?.windowScene
    send?(UIDevice.current.userInterfaceIdiom == .phone &&
          scene?.interfaceOrientation == .landscapeRight)
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    reportSide()
  }

  override func viewWillTransition(to size: CGSize,
      with coordinator: UIViewControllerTransitionCoordinator) {
    super.viewWillTransition(to: size, with: coordinator)
    send?(false)
    coordinator.animate(alongsideTransition: nil) { [weak self] _ in self?.reportSide() }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    send = events
    reportSide()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    send = nil
    return nil
  }
}
