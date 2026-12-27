import Foundation

protocol SettingsStoreProtocol: AnyObject {
    func string(forKey key: String) -> String?
    func double(forKey key: String) -> Double?
    func int(forKey key: String) -> Int?
    func bool(forKey key: String) -> Bool?
    func set(_ value: Any?, forKey key: String)
}
