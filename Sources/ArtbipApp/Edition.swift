import AppKit
import ArtbipCore
import SwiftUI

/// What this build of artbip offers. Every build in this repository uses the
/// class as it is: every work rotates, every rotation choice is open, every
/// bundled note shows in full, and nothing is ever locked.
///
/// A build made outside this repository may compile these sources with the
/// `ARTBIP_EDITION` condition and supply its own subclass from a
/// `makeEdition()` function. The hooks below are the only places such a build
/// changes the app; with the defaults they do nothing.
@MainActor
class Edition: ObservableObject {
    static func make() -> Edition {
        #if ARTBIP_EDITION
        return makeEdition()
        #else
        return Edition()
        #endif
    }

    /// How much of a work's own notes this build shows.
    enum NoteAccess {
        /// Everything bundled for the work.
        case full
        /// Its opening paragraph, then `noteFooter(for:)`.
        case preview
    }

    /// Called once the controller has loaded its files.
    func start(_ controller: RotationController) {}

    /// A work this build shows in the gallery but does not rotate or set as
    /// the wallpaper.
    func isLocked(_ work: ManifestWork) -> Bool { false }

    /// The works rotation draws from.
    func rotationManifest(_ manifest: Manifest) -> Manifest { manifest }

    /// Rotation more often than once a day.
    var allowsFrequentRotation: Bool { true }

    /// Rotation from favourites or a collection rather than every work.
    var allowsChosenSources: Bool { true }

    func noteAccess(_ workID: String) -> NoteAccess { .full }

    /// Shown under a work's opening paragraph when its access is `.preview`.
    func noteFooter(for work: ManifestWork) -> AnyView? { nil }

    /// A Settings section of the build's own, shown above Support.
    func settingsSection() -> AnyView? { nil }

    /// The contents of the window `OpenWindowAction.unlock()` opens. Nothing
    /// in this repository opens it.
    func unlockView() -> AnyView {
        AnyView(EmptyView())
    }

    static let unlockWindowID = "unlock"
}

extension OpenWindowAction {
    /// Opens the window that explains how to open what a build locks.
    @MainActor func unlock() {
        callAsFunction(id: Edition.unlockWindowID)
        NSApp.activate(ignoringOtherApps: true)
    }
}
