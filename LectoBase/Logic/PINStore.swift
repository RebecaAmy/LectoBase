import Foundation
import CryptoKit
import Security
import SwiftData

enum PINError: Error { case invalidFormat }

enum PINRules {
    static let length = 4

    /// Exactly four ASCII digits.
    static func isValidFormat(_ pin: String) -> Bool {
        pin.count == length && pin.allSatisfy { $0.isASCII && $0.isNumber }
    }

    /// Stored form: 16 random salt bytes followed by SHA256(salt + pin).
    static func makeRecord(for pin: String) throws -> Data {
        guard isValidFormat(pin) else { throw PINError.invalidFormat }
        var salt = Data(count: 16)
        let status = salt.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 16, $0.baseAddress!) }
        if status != errSecSuccess { salt = Data((0..<16).map { _ in UInt8.random(in: 0...255) }) }
        return salt + hash(pin, salt: salt)
    }

    static func matches(_ pin: String, record: Data) -> Bool {
        guard isValidFormat(pin), record.count == 48 else { return false }
        let salt = record.prefix(16)
        return Data(record.suffix(32)) == hash(pin, salt: Data(salt))
    }

    private static func hash(_ pin: String, salt: Data) -> Data {
        Data(SHA256.hash(data: salt + Data(pin.utf8)))
    }
}

protocol PINStore: AnyObject {
    var hasPIN: Bool { get }
    func setPIN(_ pin: String) throws
    func verify(_ pin: String) -> Bool
    func clear()
}

/// Keeps the salted PIN hash in the Keychain, on this device only.
final class KeychainPINStore: PINStore {
    private let service: String
    private let account = "admin-pin"

    init(service: String = "com.lectobase.app.pin") {
        self.service = service
    }

    private var baseQuery: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    private func readRecord() -> Data? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return result as? Data
    }

    var hasPIN: Bool { readRecord() != nil }

    /// Updates the existing item in place (never delete-then-add), so a failed
    /// write leaves the old PIN working.
    func setPIN(_ pin: String) throws {
        let record = try PINRules.makeRecord(for: pin)
        var status = SecItemUpdate(baseQuery as CFDictionary, [kSecValueData as String: record] as CFDictionary)
        if status == errSecItemNotFound {
            var item = baseQuery
            item[kSecValueData as String] = record
            item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            status = SecItemAdd(item as CFDictionary, nil)
        }
        guard status == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }

    func verify(_ pin: String) -> Bool {
        guard let record = readRecord() else { return false }
        return PINRules.matches(pin, record: record)
    }

    func clear() {
        SecItemDelete(baseQuery as CFDictionary)
    }
}

/// For tests and previews.
final class InMemoryPINStore: PINStore {
    private(set) var storedData: Data?

    init() {}

    var hasPIN: Bool { storedData != nil }
    func setPIN(_ pin: String) throws { storedData = try PINRules.makeRecord(for: pin) }
    func verify(_ pin: String) -> Bool { storedData.map { PINRules.matches(pin, record: $0) } ?? false }
    func clear() { storedData = nil }
}

enum LaunchPreparation {
    /// iOS keeps Keychain items after the app is deleted. A fresh database means a
    /// reinstall, so any old PIN is cleared and the therapist creates a new one.
    @MainActor
    static func run(context: ModelContext, pinStore: PINStore) throws {
        if !AppSettings.exists(in: context) {
            pinStore.clear()
        }
        try Seeder.seedIfNeeded(context)
    }
}
