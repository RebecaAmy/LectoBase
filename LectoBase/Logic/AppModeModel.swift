import Foundation
import Observation

enum AppMode: Hashable {
    case paciente, admin
}

/// Which mode the home screen is in, and the PIN gate in front of Admin.
@Observable
@MainActor
final class AppModeModel {
    private(set) var mode: AppMode = .paciente
    private(set) var needsPINSetup: Bool
    @ObservationIgnored let pinStore: PINStore

    init(pinStore: PINStore) {
        self.pinStore = pinStore
        needsPINSetup = !pinStore.hasPIN
    }

    func createPIN(_ pin: String) throws {
        try pinStore.setPIN(pin)
        needsPINSetup = false
        mode = .paciente
    }

    /// Enters Admin only with the correct PIN.
    @discardableResult
    func requestAdmin(pin: String) -> Bool {
        guard pinStore.verify(pin) else { return false }
        mode = .admin
        return true
    }

    func isCurrentPIN(_ pin: String) -> Bool {
        pinStore.verify(pin)
    }

    /// Replaces the PIN. An invalid new PIN throws and leaves the old one in place.
    func changePIN(to newPIN: String) throws {
        try pinStore.setPIN(newPIN)
    }

    func switchToPaciente() {
        mode = .paciente
    }

    /// Leaving the app always locks Admin again.
    func appMovedToBackground() {
        mode = .paciente
    }
}
