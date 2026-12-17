import Flutter
import UIKit

/// Hands the `tix://` links the scene is opened with to TixLinks, then lets Flutter's plugins see them too
/// (home_widget's `tixwidget://` launches arrive the same way).
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    TixLinks.shared.open(connectionOptions.urlContexts.map(\.url))
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    TixLinks.shared.open(URLContexts.map(\.url))
    super.scene(scene, openURLContexts: URLContexts)
  }
}

/// tix/links on iOS, the same contract as Android's MainActivity: the latest `tix://` link waits for Dart to
/// "take" it, and "opened" tells Dart when one arrives while it listens. Links only navigate; a pairing link
/// opens the confirmation screen (lib/src/core/platform/deep_links.dart).
final class TixLinks {
  static let shared = TixLinks()
  static let scheme = "tix"

  private var channel: FlutterMethodChannel?
  private var pending: String?
  private var listening = false

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "tix/links", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self, call.method == "take" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.listening = true
      result(self.pending)
      self.pending = nil
    }
    self.channel = channel
  }

  func open(_ urls: [URL]) {
    guard let url = urls.last(where: { $0.scheme?.lowercased() == Self.scheme }) else { return }
    pending = url.absoluteString
    if listening { channel?.invokeMethod("opened", arguments: nil) }
  }
}
