import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    private let channel = "com.example.custom_keyboard/keyboard"
    private let eventChannel = "com.example.custom_keyboard/keyboard_events"
    private var eventSink: FlutterEventSink?
    private let preferences = KeyboardPreferences()
    let flutterEngine = FlutterEngine(name: "my_flutter_engine") // Add FlutterEngine property

    override func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Run the Flutter engine
        flutterEngine.run()
        GeneratedPluginRegistrant.register(with: flutterEngine)

        // Initialize the window and set the rootViewController
        let flutterViewController = FlutterViewController(engine: flutterEngine, nibName: nil, bundle: nil)
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = flutterViewController
        window?.makeKeyAndVisible()

        // Now safely cast the rootViewController
        guard let controller = window?.rootViewController as? FlutterViewController else {
            fatalError("rootViewController is not a FlutterViewController")
        }

        // Set up the method channel
        let methodChannel = FlutterMethodChannel(name: channel, binaryMessenger: controller.binaryMessenger)
        methodChannel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return }
            switch call.method {
            case "openKeyboardSettings":
                self.openKeyboardSettings()
                result(nil)
            case "openOverlaySettings":
                result(FlutterMethodNotImplemented) // Not applicable on iOS
            case "sendSettingsChangedBroadcast":
                NotificationCenter.default.post(name: .settingsChanged, object: nil)
                result(true)
            case "saveTheme":
                self.saveTheme(call: call, result: result)
            case "setActiveTheme":
                self.setActiveTheme(call: call, result: result)
            case "getActiveTheme":
                result(self.preferences.getActiveTheme())
            case "isKeyboardEnabled":
                result(self.isKeyboardEnabled())
            case "forceKeyboardRefresh":
                NotificationCenter.default.post(name: .forceRefresh, object: nil)
                result(true)
            case "openInputMethodSettings":
                self.openKeyboardSettings()
                result(nil)
            case "setKeyboardBackgroundImage":
                self.setKeyboardBackgroundImage(arguments: call.arguments)
                result(nil)
            case "clearKeyboardBackgroundImage":
                self.preferences.setUseBackgroundImage(false)
                NotificationCenter.default.post(name: .themeChanged, object: nil)
                result(nil)
            case "updateKeyboardTemplates":
                self.updateKeyboardTemplates(arguments: call.arguments, result: result)
            case "setActiveTemplate":
                self.setActiveTemplate(call: call, result: result)
            case "getKeyboardStats":
                result(self.getKeyboardStats())
            case "updateKeyboardSettings":
                self.updateKeyboardSettings(call: call, result: result)
            case "sendTemplateBroadcast":
                self.sendTemplateBroadcast(call: call, result: result)
            case "hasBackgroundImage":
                result(self.preferences.hasBackgroundImage())
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        let eventChannel = FlutterEventChannel(name: eventChannel, binaryMessenger: controller.binaryMessenger)
        eventChannel.setStreamHandler(self)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func openKeyboardSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    private func isKeyboardEnabled() -> Bool {
        let keyboardBundleID = "com.example.custom_keyboard.KeyboardExtension"
        let enabledKeyboards = UserDefaults.standard.array(forKey: "AppleKeyboards") as? [String] ?? []
        return enabledKeyboards.contains { $0.contains(keyboardBundleID) }
    }

    private func saveTheme(call: FlutterMethodCall, result: FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let themeName = args["name"] as? String,
              let backgroundColor = UIColor(hex: args["backgroundColor"] as? String ?? ""),
              let keyColor = UIColor(hex: args["keyColor"] as? String ?? ""),
              let textColor = UIColor(hex: args["textColor"] as? String ?? ""),
              let specialKeyColor = UIColor(hex: args["specialKeyColor"] as? String ?? ""),
              let specialKeyTextColor = UIColor(hex: args["specialKeyTextColor"] as? String ?? "") else {
            result(FlutterError(code: "ERROR", message: "Invalid arguments", details: nil))
            return
        }

        preferences.saveTheme(themeName: themeName, backgroundColor: backgroundColor, keyColor: keyColor, textColor: textColor, specialKeyColor: specialKeyColor, specialKeyTextColor: specialKeyTextColor)
        preferences.setActiveTheme(themeName: themeName)
        NotificationCenter.default.post(name: .themeChanged, object: nil)
        result(true)
    }

    private func setActiveTheme(call: FlutterMethodCall, result: FlutterResult) {
        guard let themeName = call.arguments as? String else {
            result(FlutterError(code: "ERROR", message: "Invalid arguments", details: nil))
            return
        }
        preferences.setActiveTheme(themeName: themeName)
        NotificationCenter.default.post(name: .themeChanged, object: nil)
        result(true)
    }

    private func setKeyboardBackgroundImage(arguments: Any?) {
        guard let args = arguments as? [String: Any],
              let base64Image = args["imageData"] as? String,
              let data = Data(base64Encoded: base64Image),
              let image = UIImage(data: data) else { return }

        preferences.saveBackgroundImage(image: image)
        NotificationCenter.default.post(name: .themeChanged, object: nil)
    }

    private func updateKeyboardTemplates(arguments: Any?, result: FlutterResult) {
        guard let args = arguments as? [String: Any],
              let templatesData = args["templates"] as? [[String: Any]] else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }

        let templates = templatesData.map { dict in
            TemplateModel(
                id: dict["id"] as! String,
                name: dict["name"] as! String,
                description: dict["description"] as! String,
                createdAt: dict["created_at"] as! String
            )
        }
        if let data = try? JSONEncoder().encode(templates) {
            UserDefaults(suiteName: "group.com.example.custom_keyboard")?.set(data, forKey: "templates")
            NotificationCenter.default.post(name: .templatesChanged, object: nil)
            result(true)
        } else {
            result(FlutterError(code: "JSON_ERROR", message: "Error encoding templates", details: nil))
        }
    }

    private func setActiveTemplate(call: FlutterMethodCall, result: FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let templateId = args["templateId"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENT", message: "Template ID missing", details: nil))
            return
        }

        UserDefaults(suiteName: "group.com.example.custom_keyboard")?.set(templateId, forKey: "activeTemplate")
        NotificationCenter.default.post(name: .templateSelected, object: nil, userInfo: ["templateId": templateId])
        result(true)
    }

    private func getKeyboardStats() -> [String: Any] {
        guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard") else { return [:] }
        return [
            "totalKeyPresses": defaults.integer(forKey: "totalKeyPresses"),
            "totalTemplatesUsed": defaults.integer(forKey: "totalTemplatesUsed"),
            "lastUsed": defaults.double(forKey: "lastUsed")
        ]
    }

    private func updateKeyboardSettings(call: FlutterMethodCall, result: FlutterResult) {
        guard let settings = call.arguments as? [String: Any],
              let data = try? JSONSerialization.data(withJSONObject: settings) else {
            result(FlutterError(code: "ERROR", message: "Invalid settings", details: nil))
            return
        }

        UserDefaults(suiteName: "group.com.example.custom_keyboard")?.set(data, forKey: "keyboardSettings")

        if let backgroundColorHex = settings["backgroundColor"] as? String,
           let keyColorHex = settings["keyColor"] as? String,
           let textColorHex = settings["textColor"] as? String,
           let specialKeyColorHex = settings["specialKeyColor"] as? String,
           let specialKeyTextColorHex = settings["specialKeyTextColor"] as? String {
            let themeName = preferences.getActiveTheme()
            preferences.saveTheme(
                themeName: themeName,
                backgroundColor: UIColor(hex: backgroundColorHex) ?? .lightGray,
                keyColor: UIColor(hex: keyColorHex) ?? .white,
                textColor: UIColor(hex: textColorHex) ?? .black,
                specialKeyColor: UIColor(hex: specialKeyColorHex) ?? .gray,
                specialKeyTextColor: UIColor(hex: specialKeyTextColorHex) ?? .black
            )
        }

        NotificationCenter.default.post(name: .settingsChanged, object: nil)
        result(true)
    }

    override func applicationDidBecomeActive(_ application: UIApplication) {
        super.applicationDidBecomeActive(application)
        eventSink?(isKeyboardEnabled())
    }

    private func sendTemplateBroadcast(call: FlutterMethodCall, result: FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let templateId = args["templateId"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENT", message: "Template ID missing", details: nil))
            return
        }

        NotificationCenter.default.post(name: .templateSelected, object: nil, userInfo: ["templateId": templateId])
        result(true)
    }
}

extension AppDelegate: FlutterStreamHandler {
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        eventSink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}

extension Notification.Name {
    static let themeChanged = Notification.Name("com.example.custom_keyboard.theme")
    static let templatesChanged = Notification.Name("com.example.custom_keyboard.Templates")
    static let templateSelected = Notification.Name("com.example.custom_keyboard.SelectedTemplate")
    static let settingsChanged = Notification.Name("com.example.custom_keyboard.settings")
    static let forceRefresh = Notification.Name("com.example.custom_keyboard.force")
}