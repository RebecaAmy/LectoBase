import XCTest
import SwiftData
@testable import LectoBase

@MainActor
final class PINStoreTests: XCTestCase {
    func testRejectsNonFourDigits() {
        let store = InMemoryPINStore()
        for bad in ["123", "12345", "12a4", "١٢٣٤", "", " 1234"] {
            XCTAssertThrowsError(try store.setPIN(bad), bad)
            XCTAssertFalse(PINRules.isValidFormat(bad), bad)
        }
        XCTAssertFalse(store.hasPIN)
    }

    func testVerify() throws {
        let store = InMemoryPINStore()
        try store.setPIN("4821")
        XCTAssertTrue(store.hasPIN)
        XCTAssertTrue(store.verify("4821"))
        XCTAssertFalse(store.verify("4822"))
    }

    func testHashNotPlain() throws {
        let store = InMemoryPINStore()
        try store.setPIN("4821")
        let stored = try XCTUnwrap(store.storedData)
        XCTAssertNil(stored.range(of: Data("4821".utf8)))
    }

    func testKeychainRoundTrip() throws {
        let store = KeychainPINStore(service: "com.lectobase.app.pin.tests")
        store.clear()
        XCTAssertFalse(store.hasPIN)
        try store.setPIN("0007")
        XCTAssertTrue(store.verify("0007"))
        XCTAssertFalse(store.verify("7000"))
        try store.setPIN("1234")
        XCTAssertTrue(store.verify("1234"))
        store.clear()
        XCTAssertFalse(store.hasPIN)
    }

    func testFreshDatabaseClearsOldPIN() throws {
        let store = InMemoryPINStore()
        try store.setPIN("4821")
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        try LaunchPreparation.run(context: context, pinStore: store)
        XCTAssertFalse(store.hasPIN)
        XCTAssertGreaterThan(try context.fetchCount(FetchDescriptor<Word>()), 0, "starter words seeded")
    }

    func testExistingDatabaseKeepsPIN() throws {
        let store = InMemoryPINStore()
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        try LaunchPreparation.run(context: context, pinStore: store)
        try store.setPIN("4821")
        try LaunchPreparation.run(context: context, pinStore: store)
        XCTAssertTrue(store.verify("4821"))
    }

    /// Changing the PIN must update the Keychain item in place, never delete it
    /// first: if the write then failed, there would be no PIN at all.
    func testKeychainChangeUpdatesInPlace() throws {
        let service = "com.lectobase.app.pin.tests.update"
        let store = KeychainPINStore(service: service)
        store.clear()
        try store.setPIN("1111")
        let created = try XCTUnwrap(creationDate(service: service))
        Thread.sleep(forTimeInterval: 1.2)
        try store.setPIN("2222")
        XCTAssertEqual(creationDate(service: service), created, "item was deleted and re-added")
        XCTAssertTrue(store.verify("2222"))
        store.clear()
    }

    private func creationDate(service: String) -> Date? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: service,
                                    kSecReturnAttributes as String: true,
                                    kSecMatchLimit as String: kSecMatchLimitOne]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return (result as? [String: Any])?[kSecAttrCreationDate as String] as? Date
    }
}
