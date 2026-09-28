import Flutter
import UIKit
import AuthenticationServices

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NexlingoOAuthBrowser") {
      OAuthBrowserBridge.shared.register(messenger: registrar.messenger())
    }
  }
}

final class OAuthBrowserBridge: NSObject, ASWebAuthenticationPresentationContextProviding {
  static let shared = OAuthBrowserBridge()
  private let pendingKey = "nexlingo.oauth.browser.pending"
  private var session: ASWebAuthenticationSession?
  private var result: FlutterResult?
  private var pendingCallback: String?
  private var channel: FlutterMethodChannel?
  private var generation = 0

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "app.nexlingo/oauth_browser", binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, reply in
      guard let self = self else { return }
      switch call.method {
      case "hasPendingCallback": reply(self.pendingCallback != nil)
      case "takePendingCallback":
        let callback = self.pendingCallback
        self.pendingCallback = nil
        reply(callback)
      case "open": self.open(call.arguments as? String, reply: reply)
      default: reply(FlutterMethodNotImplemented)
      }
    }
  }

  private func open(_ value: String?, reply: @escaping FlutterResult) {
    guard result == nil, let value = value, let url = URL(string: value),
          url.scheme == "https", url.host != nil else {
      reply(FlutterError(code: "UNAVAILABLE", message: "Authentication cannot start.", details: nil))
      return
    }
    result = reply
    generation += 1
    let attempt = generation
    UserDefaults.standard.set(true, forKey: pendingKey)
    let auth = ASWebAuthenticationSession(url: url, callbackURLScheme: "englishapp") { [weak self] url, error in
      DispatchQueue.main.async {
        guard let self = self, self.generation == attempt else { return }
        if let url = url, self.receive(url) { return }
        let reply = self.result
        self.result = nil
        self.session = nil
        UserDefaults.standard.removeObject(forKey: self.pendingKey)
        if (error as? ASWebAuthenticationSessionError)?.code == .canceledLogin {
          reply?(nil)
        } else {
          reply?(FlutterError(code: "UNAVAILABLE", message: "Authentication could not finish.", details: nil))
        }
      }
    }
    auth.presentationContextProvider = self
    session = auth
    if !auth.start() {
      result = nil
      session = nil
      UserDefaults.standard.removeObject(forKey: pendingKey)
      reply(FlutterError(code: "UNAVAILABLE", message: "Authentication cannot start.", details: nil))
    }
  }

  @discardableResult
  func receive(_ url: URL) -> Bool {
    guard url.scheme == "englishapp", url.host == "oauth2", url.path == "/redirect" else { return false }
    guard UserDefaults.standard.bool(forKey: pendingKey) else { return true }
    UserDefaults.standard.removeObject(forKey: pendingKey)
    generation += 1
    let reply = result
    result = nil
    let auth = session
    session = nil
    if let reply = reply { reply(url.absoluteString) } else {
      pendingCallback = url.absoluteString
      channel?.invokeMethod("callbackAvailable", arguments: nil)
    }
    auth?.cancel()
    return true
  }

  func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
    return UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }.first { $0.isKeyWindow } ?? ASPresentationAnchor()
  }
}
