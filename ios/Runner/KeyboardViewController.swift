// KeyboardViewController.swift
import UIKit

class KeyboardViewController: UIInputViewController {
    private let tag = "CustomKeyboardService"
    private var keyboardView: UIView!
    private var lettersView: UIView!
    private var numbersView: UIView!
    private var symbolsView: UIView!
    private var currentKeyboardLayout = KeyboardLayout.letters
    private var isCapsLockOn = false
    private var preferences: KeyboardPreferences!
    private var templates: [TemplateModel] = []
    private var activeTemplateId: String = ""
    private var templatePopupView: UIView?
    private var isTemplatePopupShowing = false
    private var collectionView: UICollectionView?
    private var noTemplatesLabel: UILabel?
    private var autoCorrect = true
    private var quickPredictionInsert = true
    private var showNumberRow = false
    private var accentedCharacters = true
    private var longPressAccents = false

    enum KeyboardLayout: Int {
        case letters = 0
        case numbers = 1
        case symbols = 2
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        preferences = KeyboardPreferences()
        loadTemplates()
        loadActiveTemplateId()
        loadSettings()

        setupKeyboardViews()
        applyTheme()
        setupNotificationObservers()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        hideTemplatePopup()
    }

    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(refreshTheme), name: .themeChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadTemplates), name: .templatesChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(setActiveTemplate(_:)), name: .templateSelected, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadSettings), name: .settingsChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(forceRefresh), name: .forceRefresh, object: nil)
    }

    private func setupKeyboardViews() {
        // Initialize container
        let container = UIStackView()
        container.axis = .vertical
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)

        // Load layouts from .xib files
        lettersView = Bundle.main.loadNibNamed("LettersKeyboard", owner: self, options: nil)?.first as? UIView
        numbersView = Bundle.main.loadNibNamed("NumbersKeyboard", owner: self, options: nil)?.first as? UIView
        symbolsView = Bundle.main.loadNibNamed("SymbolsKeyboard", owner: self, options: nil)?.first as? UIView

        guard lettersView != nil, numbersView != nil, symbolsView != nil else {
            fatalError("Failed to load keyboard layout .xib files")
        }

        // Set up button actions using tags
        setupButtonActions(for: lettersView, letterTags: (1001...1010, 10021...10029, 10031...10037), specialTags: [
            1...10: "number",
            1011: "shift",
            1012: "backspace",
            1013: "numbers",
            1014: "tpl",
            1015: "space",
            1016: "enter"
        ])
        setupButtonActions(for: numbersView, letterTags: (2001...2010, 2011...2020, 2022...2027), specialTags: [
            2021: "symbols",
            2028: "backspace_num",
            2029: "abc",
            2030: "comma",
            2031: "space_num",
            2032: "period",
            2033: "enter_num"
        ])
        setupButtonActions(for: symbolsView, letterTags: (3001...3010, 3011...3020, 3022...3027), specialTags: [
            3021: "123",
            3028: "backspace_sym",
            3029: "abc_sym",
            3030: "less_than",
            3031: "space_sym",
            3032: "greater_than",
            3033: "enter_sym"
        ])

        // Add initial view
        keyboardView = getCurrentKeyboardView()
        container.addArrangedSubview(keyboardView)

        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.topAnchor.constraint(equalTo: view.topAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        updateKeyboardLayout()
    }

    private func setupButtonActions(for view: UIView, letterTags: (ClosedRange<Int>, ClosedRange<Int>, ClosedRange<Int>), specialTags: [ClosedRange<Int>: String]) {
        // Letter keys
        for tag in letterTags.0 { setupButton(view, tag: tag) }
        for tag in letterTags.1 { setupButton(view, tag: tag) }
        for tag in letterTags.2 { setupButton(view, tag: tag) }

        // Special keys
        for (range, _) in specialTags {
            for tag in range { setupButton(view, tag: tag, isSpecial: true) }
        }
    }

    private func setupButton(_ view: UIView, tag: Int, isSpecial: Bool = false) {
        if let button = view.viewWithTag(tag) as? UIButton {
            button.addTarget(self, action: #selector(handleButtonTap(_:)), for: .touchUpInside)
            if isSpecial && (button.titleLabel?.text?.contains("backspace") ?? false) {
                let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleBackspaceLongPress(_:)))
                button.addGestureRecognizer(longPress)
            }
        }
    }

    private func getCurrentKeyboardView() -> UIView {
        switch currentKeyboardLayout {
        case .numbers: return numbersView
        case .symbols: return symbolsView
        case .letters: return lettersView
        }
    }

    private func switchKeyboardLayout(to layout: KeyboardLayout) {
        guard currentKeyboardLayout != layout else { return }

        isCapsLockOn = false
        currentKeyboardLayout = layout

        if let stackView = keyboardView.superview as? UIStackView {
            stackView.removeArrangedSubview(keyboardView)
            keyboardView.removeFromSuperview()
            keyboardView = getCurrentKeyboardView()
            applyTheme(to: keyboardView)
            stackView.addArrangedSubview(keyboardView)
        }
        updateKeyboardLayout()
    }

    @objc private func handleButtonTap(_ sender: UIButton) {
        guard let text = sender.titleLabel?.text else { return }

        updateKeyPressStats()

        switch text {
        case "backspace", "backspace_num", "backspace_sym":
            textDocumentProxy.deleteBackward()
        case "enter", "enter_num", "enter_sym", "⛄":
            textDocumentProxy.insertText("\n")
        case " ", "space", "space_num", "space_sym":
            textDocumentProxy.insertText(" ")
        case "shift", "⇧":
            isCapsLockOn.toggle()
            updateKeyboardCase()
        case "123":
            switchKeyboardLayout(to: .numbers)
        case "#+=>":
            switchKeyboardLayout(to: .symbols)
        case "ABC", "abc", "abc_sym":
            switchKeyboardLayout(to: .letters)
        case "TPL", "tpl":
            showTemplatePopup()
        case ",":
            textDocumentProxy.insertText(",")
        case ".":
            textDocumentProxy.insertText(".")
        case "<":
            textDocumentProxy.insertText("<")
        case ">":
            textDocumentProxy.insertText(">")
        default:
            let output = (currentKeyboardLayout == .letters && !isCapsLockOn) ? text.lowercased() : text
            textDocumentProxy.insertText(output)
        }
    }

    @objc private func handleBackspaceLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            let timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
                self?.textDocumentProxy.deleteBackward()
            }
            gesture.setAssociatedObject(timer, forKey: "timer")
        } else if gesture.state == .ended || gesture.state == .cancelled {
            if let timer = gesture.associatedObject(forKey: "timer") as? Timer {
                timer.invalidate()
            }
        }
    }

    private func updateKeyboardCase() {
        let letters = ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p", "a", "s", "d", "f", "g", "h", "j", "k", "l", "z", "x", "c", "v", "b", "n", "m"]
        updateViewCase(view: lettersView, letters: letters)
    }

    private func updateViewCase(view: UIView, letters: [String]) {
        for subview in view.subviews {
            if let button = subview as? UIButton, let text = button.titleLabel?.text?.lowercased(), letters.contains(text) {
                button.setTitle(isCapsLockOn ? text.uppercased() : text.lowercased(), for: .normal)
            }
        }
    }

    private func applyTheme(to view: UIView) {
        if let image = preferences.getBackgroundImage() {
            view.backgroundColor = .clear
            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFill
            view.insertSubview(imageView, at: 0)
            imageView.frame = view.bounds
            imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        } else {
            view.backgroundColor = preferences.getBackgroundColor()
        }

        for subview in view.subviews {
            if let button = subview as? UIButton {
                let isSpecial = isSpecialTag(button.tag)
                button.backgroundColor = isSpecial ? preferences.getSpecialKeyColor() : preferences.getKeyColor()
                button.setTitleColor(isSpecial ? preferences.getSpecialKeyTextColor() : preferences.getTextColor(), for: .normal)
                button.layer.cornerRadius = 4
            }
        }
    }

    private func applyTheme() {
        applyTheme(to: lettersView)
        applyTheme(to: numbersView)
        applyTheme(to: symbolsView)
    }

    private func isSpecialTag(_ tag: Int) -> Bool {
        let specialTags = [
            1...10, 1011, 1012, 1013, 1014, 1015, 1016,
            2021, 2028, 2029, 2030, 2031, 2032, 2033,
            3021, 3028, 3029, 3030, 3031, 3032, 3033
        ].flatMap { $0 }
        return specialTags.contains(tag)
    }

    private func showTemplatePopup() {
        if isTemplatePopupShowing {
            hideTemplatePopup()
            return
        }

        let popupView = UIView()
        popupView.backgroundColor = .white
        popupView.translatesAutoresizingMaskIntoConstraints = false

        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 100, height: 60)
        layout.scrollDirection = .vertical
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView?.translatesAutoresizingMaskIntoConstraints = false
        collectionView?.backgroundColor = .white
        collectionView?.register(TemplateCollectionViewCell.self, forCellWithReuseIdentifier: "TemplateCell")
        collectionView?.dataSource = TemplateCollectionViewDataSource(templates: templates)
        collectionView?.delegate = self

        noTemplatesLabel = UILabel()
        noTemplatesLabel?.translatesAutoresizingMaskIntoConstraints = false
        noTemplatesLabel?.text = "No templates available"
        noTemplatesLabel?.isHidden = !templates.isEmpty

        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Close", for: .normal)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(hideTemplatePopup), for: .touchUpInside)

        popupView.addSubview(collectionView!)
        popupView.addSubview(noTemplatesLabel!)
        popupView.addSubview(closeButton)

        NSLayoutConstraint.activate([
            collectionView!.topAnchor.constraint(equalTo: popupView.topAnchor, constant: 8),
            collectionView!.leadingAnchor.constraint(equalTo: popupView.leadingAnchor, constant: 8),
            collectionView!.trailingAnchor.constraint(equalTo: popupView.trailingAnchor, constant: -8),
            collectionView!.heightAnchor.constraint(equalToConstant: 200),

            noTemplatesLabel!.centerXAnchor.constraint(equalTo: popupView.centerXAnchor),
            noTemplatesLabel!.centerYAnchor.constraint(equalTo: popupView.centerYAnchor),

            closeButton.topAnchor.constraint(equalTo: collectionView!.bottomAnchor, constant: 8),
            closeButton.centerXAnchor.constraint(equalTo: popupView.centerXAnchor),
            closeButton.bottomAnchor.constraint(equalTo: popupView.bottomAnchor, constant: -8)
        ])

        view.addSubview(popupView)
        NSLayoutConstraint.activate([
            popupView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            popupView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            popupView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            popupView.heightAnchor.constraint(equalToConstant: 250)
        ])

        templatePopupView = popupView
        isTemplatePopupShowing = true
        NSLog("\(tag): showTemplatePopup: Template popup shown with \(templates.count) templates")
    }

    @objc private func hideTemplatePopup() {
        templatePopupView?.removeFromSuperview()
        templatePopupView = nil
        isTemplatePopupShowing = false
        NSLog("\(tag): hideTemplatePopup: Template popup hidden")
    }

    private func insertTemplate(_ template: TemplateModel) {
        textDocumentProxy.insertText(template.description)
        updateTemplateUsageStats()
        hideTemplatePopup()
    }

private func loadTemplates() {
    guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard"),
          let templatesData = defaults.data(forKey: "templates"),
          let jsonArray = try? JSONDecoder().decode([TemplateModel].self, from: templatesData) else {
        NSLog("\(tag): loadTemplates: Error loading templates")
        return
    }
    templates = jsonArray
    // Log a sample date for debugging
    if let firstTemplate = templates.first {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .medium
        formatter.timeZone = TimeZone(identifier: "Asia/Dhaka") // Set to +06
        NSLog("\(tag): loadTemplates: First template created at: \(formatter.string(from: firstTemplate.createdAt))")
    }
    NSLog("\(tag): loadTemplates: Loaded \(templates.count) templates")
}

    private func loadActiveTemplateId() {
        guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard") else { return }
        activeTemplateId = defaults.string(forKey: "activeTemplate") ?? ""
        NSLog("\(tag): loadActiveTemplateId: Active template ID: \(activeTemplateId)")
    }

    private func saveActiveTemplateId() {
        guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard") else { return }
        defaults.set(activeTemplateId, forKey: "activeTemplate")
        defaults.synchronize()
        NSLog("\(tag): saveActiveTemplateId: Saved active template ID: \(activeTemplateId)")
    }

    private func updateKeyPressStats() {
        guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard") else { return }
        let totalKeyPresses = defaults.integer(forKey: "totalKeyPresses") + 1
        defaults.set(totalKeyPresses, forKey: "totalKeyPresses")
        defaults.set(Date().timeIntervalSince1970, forKey: "lastUsed")
        defaults.synchronize()
    }

    private func updateTemplateUsageStats() {
        guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard") else { return }
        let totalTemplatesUsed = defaults.integer(forKey: "totalTemplatesUsed") + 1
        defaults.set(totalTemplatesUsed, forKey: "totalTemplatesUsed")
        defaults.synchronize()
    }

    private func loadSettings() {
        guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard"),
              let settingsData = defaults.data(forKey: "keyboardSettings"),
              let json = try? JSONSerialization.jsonObject(with: settingsData) as? [String: Any] else {
            return
        }
        autoCorrect = json["autoCorrect"] as? Bool ?? true
        quickPredictionInsert = json["quickPredictionInsert"] as? Bool ?? true
        showNumberRow = json["showNumberRow"] as? Bool ?? false
        accentedCharacters = json["accentedCharacters"] as? Bool ?? true
        longPressAccents = json["longPressAccents"] as? Bool ?? false
        updateKeyboardLayout()
    }

    private func updateKeyboardLayout() {
        // Show/hide number row
        if let numberRow = lettersView.viewWithTag(1000) as? UIStackView {
            numberRow.isHidden = !showNumberRow
        }
        updateKeyboardCase()
    }

    @objc private func refreshTheme() {
        preferences = KeyboardPreferences()
        applyTheme()
    }

    @objc private func reloadTemplates() {
        loadTemplates()
        if isTemplatePopupShowing {
            collectionView?.reloadData()
            noTemplatesLabel?.isHidden = !templates.isEmpty
            collectionView?.isHidden = templates.isEmpty
        }
    }

    @objc private func setActiveTemplate(_ notification: Notification) {
        if let templateId = notification.userInfo?["templateId"] as? String {
            activeTemplateId = templateId
            saveActiveTemplateId()
        }
    }

    @objc private func reloadSettings() {
        loadSettings()
        updateKeyboardLayout()
    }

    @objc private func forceRefresh() {
        preferences = KeyboardPreferences()
        loadTemplates()
        loadActiveTemplateId()
        loadSettings()
        applyTheme()
        updateKeyboardLayout()
    }
}

extension KeyboardViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        insertTemplate(templates[indexPath.item])
    }
}

extension UIGestureRecognizer {
    private struct AssociatedKeys {
        static var timer = "timer"
    }

    func setAssociatedObject(_ object: Any?, forKey key: String) {
        objc_setAssociatedObject(self, NSString(string: key), object, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    func associatedObject(forKey key: String) -> Any? {
        return objc_getAssociatedObject(self, NSString(string: key))
    }
}