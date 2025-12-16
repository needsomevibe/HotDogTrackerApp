// Shared/SharedDefaults.swift
import Foundation

public enum SharedDefaults {
    public static let suiteName = "group.com.needsomevibe.hotdogtracker"
    public static let iconsKey = "iconsToFill"
    public static let totalKey = "totalIcons"

    static var store: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }

    @discardableResult
    public static func saveIconsToFill(_ value: Int) -> Int {
        store?.set(value, forKey: iconsKey)
        return value
    }

    public static func loadIconsToFill() -> Int {
        store?.integer(forKey: iconsKey) ?? 0
    }

    @discardableResult
    public static func saveTotalIcons(_ value: Int) -> Int {
        store?.set(value, forKey: totalKey)
        return value
    }

    public static func loadTotalIcons() -> Int {
        if let v = store?.object(forKey: totalKey) as? Int {
            return v
        }
        return 30
    }
}
