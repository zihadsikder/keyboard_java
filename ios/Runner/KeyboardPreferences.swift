// KeyboardPreferences.swift
import Foundation
import UIKit

class KeyboardPreferences {
    private let defaults: UserDefaults
    private let tag = "KeyboardPreferences"

    // Keys
    private let backgroundColorKey = "backgroundColor"
    private let keyColorKey = "keyColor"
    private let textColorKey = "textColor"
    private let specialKeyColorKey = "specialKeyColor"
    private let specialKeyTextColorKey = "specialKeyTextColor"
    private let backgroundImageKey = "backgroundImage"
    private let useBackgroundImageKey = "useBackgroundImage"
    private let activeThemeKey = "activeTheme"

    // Default colors
    private let defaultBackgroundColor = UIColor.lightGray
    private let defaultKeyColor = UIColor.white
    private let defaultTextColor = UIColor.black
    private let defaultSpecialKeyColor = UIColor.gray
    private let defaultSpecialKeyTextColor = UIColor.black

    // Keyboard height ratio
    private let keyboardHeightRatio: CGFloat = 0.25

    init() {
      guard let defaults = UserDefaults(suiteName: "group.com.example.custom_keyboard") else {
          fatalError("Failed to initialize UserDefaults with App Group")
      }
        self.defaults = defaults
        NSLog("\(tag): Initialized with UserDefaults")
    }

    func saveTheme(themeName: String, backgroundColor: UIColor, keyColor: UIColor, textColor: UIColor, specialKeyColor: UIColor, specialKeyTextColor: UIColor) {
        NSLog("\(tag): Saving theme: \(themeName)")

        let themePrefix = "theme_\(themeName)_"
        defaults.set(backgroundColor.toHex(), forKey: themePrefix + backgroundColorKey)
        defaults.set(keyColor.toHex(), forKey: themePrefix + keyColorKey)
        defaults.set(textColor.toHex(), forKey: themePrefix + textColorKey)
        defaults.set(specialKeyColor.toHex(), forKey: themePrefix + specialKeyColorKey)
        defaults.set(specialKeyTextColor.toHex(), forKey: themePrefix + specialKeyTextColorKey)

        // Save as active theme
        defaults.set(themeName, forKey: activeThemeKey)

        // Save active colors
        defaults.set(backgroundColor.toHex(), forKey: backgroundColorKey)
        defaults.set(keyColor.toHex(), forKey: keyColorKey)
        defaults.set(textColor.toHex(), forKey: textColorKey)
        defaults.set(specialKeyColor.toHex(), forKey: specialKeyColorKey)
        defaults.set(specialKeyTextColor.toHex(), forKey: specialKeyTextColorKey)

        defaults.synchronize()
        NSLog("\(tag): Theme saved successfully: \(themeName)")
    }

    func saveBackgroundImage(image: UIImage?) {
        guard let image = image else {
            setUseBackgroundImage(false)
            return
        }

        // Get screen dimensions
        let screenWidth = UIScreen.main.bounds.width
        let keyboardHeight = screenWidth * keyboardHeightRatio

        NSLog("\(tag): Screen dimensions: \(screenWidth)x\(UIScreen.main.bounds.height)")
        NSLog("\(tag): Keyboard dimensions: \(screenWidth)x\(keyboardHeight)")

        // Crop and scale image
        guard let processedImage = cropAndScaleImage(image: image, targetWidth: screenWidth, targetHeight: keyboardHeight),
              let jpegData = processedImage.jpegData(compressionQuality: 0.85) else {
            setUseBackgroundImage(false)
            return
        }

        let encodedImage = jpegData.base64EncodedString()
        defaults.set(encodedImage, forKey: backgroundImageKey)
        setUseBackgroundImage(true)
        defaults.synchronize()
        NSLog("\(tag): Background image saved")
    }

    func cropAndScaleImage(image: UIImage, targetWidth: CGFloat, targetHeight: CGFloat) -> UIImage? {
        let targetSize = CGSize(width: targetWidth, height: targetHeight)
        let aspectWidth = targetSize.width / image.size.width
        let aspectHeight = targetSize.height / image.size.height
        let aspectRatio = max(aspectWidth, aspectHeight)

        let scaledWidth = image.size.width * aspectRatio
        let scaledHeight = image.size.height * aspectRatio
        let scaledImageRect = CGRect(
            x: (targetSize.width - scaledWidth) / 2.0,
            y: 0,
            width: scaledWidth,
            height: scaledHeight
        )

        UIGraphicsBeginImageContextWithOptions(targetSize, false, 0)
        image.draw(in: scaledImageRect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage
    }

    func setUseBackgroundImage(_ use: Bool) {
        defaults.set(use, forKey: useBackgroundImageKey)
        defaults.synchronize()
        NSLog("\(tag): setUseBackgroundImage: Set to: \(use)")
    }

    func hasBackgroundImage() -> Bool {
        return defaults.bool(forKey: useBackgroundImageKey) && defaults.string(forKey: backgroundImageKey) != nil
    }

    func setActiveTheme(themeName: String) {
        NSLog("\(tag): setActiveTheme: Setting active theme: \(themeName)")

        let themePrefix = "theme_\(themeName)_"
        guard defaults.string(forKey: themePrefix + backgroundColorKey) != nil else {
            NSLog("\(tag): setActiveTheme: Theme does not exist: \(themeName)")
            return
        }

        defaults.set(themeName, forKey: activeThemeKey)
        defaults.set(defaults.string(forKey: themePrefix + backgroundColorKey), forKey: backgroundColorKey)
        defaults.set(defaults.string(forKey: themePrefix + keyColorKey), forKey: keyColorKey)
        defaults.set(defaults.string(forKey: themePrefix + textColorKey), forKey: textColorKey)
        defaults.set(defaults.string(forKey: themePrefix + specialKeyColorKey), forKey: specialKeyColorKey)
        defaults.set(defaults.string(forKey: themePrefix + specialKeyTextColorKey), forKey: specialKeyTextColorKey)

        defaults.synchronize()
        NSLog("\(tag): setActiveTheme: Active theme set to: \(themeName)")
    }

    func getActiveTheme() -> String {
        return defaults.string(forKey: activeThemeKey) ?? "Default"
    }

    func getBackgroundImage() -> UIImage? {
        guard hasBackgroundImage(), let encodedImage = defaults.string(forKey: backgroundImageKey),
              let data = Data(base64Encoded: encodedImage),
              let image = UIImage(data: data) else {
            NSLog("\(tag): getBackgroundImage: No background image available")
            return nil
        }
        NSLog("\(tag): getBackgroundImage: Decoded image size: \(image.size.width)x\(image.size.height)")
        return image
    }

    func getBackgroundColor() -> UIColor {
        guard let hex = defaults.string(forKey: backgroundColorKey),
              let color = UIColor(hex: hex) else {
            return defaultBackgroundColor
        }
        return color
    }

    func getKeyColor() -> UIColor {
        guard let hex = defaults.string(forKey: keyColorKey),
              let color = UIColor(hex: hex) else {
            return defaultKeyColor
        }
        return color
    }

    func getTextColor() -> UIColor {
        guard let hex = defaults.string(forKey: textColorKey),
              let color = UIColor(hex: hex) else {
            return defaultTextColor
        }
        return color
    }

    func getSpecialKeyColor() -> UIColor {
        guard let hex = defaults.string(forKey: specialKeyColorKey),
              let color = UIColor(hex: hex) else {
            return defaultSpecialKeyColor
        }
        return color
    }

    func getSpecialKeyTextColor() -> UIColor {
        guard let hex = defaults.string(forKey: specialKeyTextColorKey),
              let color = UIColor(hex: hex) else {
            return defaultSpecialKeyTextColor
        }
        return color
    }
}

extension UIColor {
    func toHex() -> String {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }

    convenience init?(hex: String) {
        let r, g, b: CGFloat
        let hexString = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: hexString)
        var hexNumber: UInt64 = 0
        guard scanner.scanHexInt64(&hexNumber) else { return nil }
        r = CGFloat((hexNumber & 0xff0000) >> 16) / 255
        g = CGFloat((hexNumber & 0x00ff00) >> 8) / 255
        b = CGFloat(hexNumber & 0x0000ff) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}