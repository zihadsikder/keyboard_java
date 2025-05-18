import Foundation

class KeyboardPreferences {
    private let userDefaults: UserDefaults
    private let groupIdentifier: String

    init(sharedContainer: URL) {
        self.groupIdentifier = "group.com.example.custom_keyboard"
        self.userDefaults = UserDefaults(suiteName: groupIdentifier) ?? UserDefaults.standard
    }

    func saveTheme(themeData: [String: Any]) {
        if let themeName = themeData["name"] as? String,
           let backgroundColor = themeData["backgroundColor"] as? Int,
           let keyColor = themeData["keyColor"] as? Int,
           let textColor = themeData["textColor"] as? Int,
           let specialKeyColor = themeData["specialKeyColor"] as? Int,
           let specialKeyTextColor = themeData["specialKeyTextColor"] as? Int {
            let themePrefix = "theme_\(themeName)_"
            userDefaults.set(backgroundColor, forKey: themePrefix + "backgroundColor")
            userDefaults.set(keyColor, forKey: themePrefix + "keyColor")
            userDefaults.set(textColor, forKey: themePrefix + "textColor")
            userDefaults.set(specialKeyColor, forKey: themePrefix + "specialKeyColor")
            userDefaults.set(specialKeyTextColor, forKey: themePrefix + "specialKeyTextColor")
            userDefaults.set(themeName, forKey: "activeTheme")
            userDefaults.synchronize()
        }
    }

    func saveTemplates(_ templates: [TemplateModel]) {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(templates) {
            userDefaults.set(encoded, forKey: "templates")
            userDefaults.synchronize()
        }
    }

    func loadTemplates() -> [TemplateModel] {
        if let data = userDefaults.data(forKey: "templates"),
           let templates = try? JSONDecoder().decode([TemplateModel].self, from: data) {
            return templates
        }
        return []
    }

    func getActiveTemplateId() -> String {
        return userDefaults.string(forKey: "activeTemplate") ?? ""
    }

    func setActiveTemplateId(_ templateId: String) {
        userDefaults.set(templateId, forKey: "activeTemplate")
        userDefaults.synchronize()
    }

    func getBackgroundColor() -> Int {
        return userDefaults.integer(forKey: "backgroundColor")
    }
    // Implement other getters similarly
}