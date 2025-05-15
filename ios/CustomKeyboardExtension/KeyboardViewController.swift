import UIKit
import Flutter

class KeyboardViewController: UIInputViewController {
    private var keyboardView: UIView!
    private var currentLayout: Int = 0 // 0: Letters, 1: Numbers, 2: Symbols
    private var isCapsLockOn: Bool = false
    private var templates: [TemplateModel] = []
    private var activeTemplateId: String = ""
    private var preferences: KeyboardPreferences?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboard()
        loadPreferences()
        loadTemplates()
        setupMethodChannel()
    }

    private func setupKeyboard() {
        keyboardView = UIView(frame: view.bounds)
        keyboardView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        view.addSubview(keyboardView)

        // Load initial layout (e.g., letters)
        switchToLayout(layout: 0)
    }

    private func loadPreferences() {
        preferences = KeyboardPreferences(sharedContainer: FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.example.custom_keyboard")!)
        applyTheme()
    }

    private func loadTemplates() {
        // Load templates from shared preferences or a file
        if let prefs = preferences {
            templates = prefs.loadTemplates()
            activeTemplateId = prefs.getActiveTemplateId()
        }
    }

    private func setupMethodChannel() {
        let controller = self
        let channel = FlutterMethodChannel(name: "com.example.custom_keyboard/keyboard",
                                          binaryMessenger: (UIApplication.shared.delegate as? AppDelegate)?.flutterEngine?.binaryMessenger ?? .init())
        channel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "updateKeyboardTheme":
                if let args = call.arguments as? [String: Any] {
                    self.updateTheme(args)
                    result(nil)
                }
            case "updateKeyboardTemplates":
                if let args = call.arguments as? [String: Any],
                   let templateData = args["templates"] as? [[String: Any]] {
                    self.updateTemplates(templateData)
                    result(nil)
                }
            case "setActiveTemplate":
                if let args = call.arguments as? [String: Any],
                   let templateId = args["templateId"] as? String {
                    self.setActiveTemplate(templateId)
                    result(nil)
                }
            case "setKeyboardBackgroundImage":
                if let args = call.arguments as? [String: Any] {
                    self.setKeyboardBackgroundImage(args)
                    result(nil)
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    private func updateTheme(_ themeData: [String: Any]) {
        if let prefs = preferences {
            prefs.saveTheme(themeData: themeData)
            applyTheme()
        }
    }

    private func updateTemplates(_ templateData: [[String: Any]]) {
        templates = templateData.map { TemplateModel(from: $0) }
        if let prefs = preferences {
            prefs.saveTemplates(templates)
        }
        // Update UI if needed
    }

    private func setActiveTemplate(_ templateId: String) {
        activeTemplateId = templateId
        if let prefs = preferences {
            prefs.setActiveTemplateId(templateId)
        }
    }

    private func applyTheme() {
        if let prefs = preferences {
            keyboardView.backgroundColor = UIColor(rgb: prefs.getBackgroundColor())
            // Apply to keys (implement key styling logic here)
        }
    }
    private func setKeyboardBackgroundImage(_ arguments: [String: Any]) {
        guard let base64Image = arguments["imageData"] as? String,
              let data = Data(base64Encoded: base64Image),
              let image = UIImage(data: data) else {
            return
        }
        // Save the image using preferences or file system
        preferences?.saveBackgroundImage(image)
        applyTheme()
    }
    private func switchToLayout(layout: Int) {
        currentLayout = layout
        // Implement layout switching (e.g., update keyboardView with new buttons)
        setupKeyButtons()
    }

    private func setupKeyButtons() {
        keyboardView.subviews.forEach { $0.removeFromSuperview() }
        let buttonSize = view.bounds.width / 10
        let layouts: [[String]] = [
            ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"], // Letters
            ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"], // Numbers
            ["!", "@", "#", "$", "%", "^", "&", "*", "(", ")"]  // Symbols
        ]
        let currentLayoutKeys = layouts[currentLayout]

        for (index, key) in currentLayoutKeys.enumerated() {
            let button = UIButton(frame: CGRect(x: CGFloat(index) * buttonSize, y: 0, width: buttonSize, height: buttonSize))
            button.setTitle(key, for: .normal)
            button.addTarget(self, action: #selector(keyPressed), for: .touchUpInside)
            if key == "backspace" { // Add long press for backspace
                button.addTarget(self, action: #selector(longPressBackspace), for: .touchDown)
                button.addTarget(self, action: #selector(stopBackspace), for: [.touchUpInside, .touchUpOutside])
            }
            keyboardView.addSubview(button)
        }
    }

    @objc private func keyPressed(_ sender: UIButton) {
        if let text = sender.titleLabel?.text {
            let proxy = textDocumentProxy
            proxy.insertText(text)
        }
    }

    @objc private func longPressBackspace(_ sender: UIButton) {
        let timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            self?.textDocumentProxy.deleteBackward()
        }
        RunLoop.current.add(timer, forMode: .common)
        objc_setAssociatedObject(sender, &AssociatedKeys.timerKey, timer, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    @objc private func stopBackspace(_ sender: UIButton) {
        if let timer = objc_getAssociatedObject(sender, &AssociatedKeys.timerKey) as? Timer {
            timer.invalidate()
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        // Handle text changes if needed
    }
}

// Extension for UIColor with RGB initialization
extension UIColor {
    convenience init(rgb: Int) {
        self.init(red: CGFloat((rgb & 0xFF0000) >> 16) / 255.0,
                  green: CGFloat((rgb & 0x00FF00) >> 8) / 255.0,
                  blue: CGFloat(rgb & 0x0000FF) / 255.0,
                  alpha: 1.0)
    }
}

// TemplateModel for Swift
struct TemplateModel {
    let id: String
    let name: String
    let description: String
    let createdAt: String

    init(from dict: [String: Any]) {
        self.id = dict["id"] as? String ?? ""
        self.name = dict["name"] as? String ?? ""
        self.description = dict["description"] as? String ?? ""
        self.createdAt = dict["created_at"] as? String ?? ""
    }
}

// Associated object keys for timer
private struct AssociatedKeys {
    static var timerKey = "timerKey"
}
