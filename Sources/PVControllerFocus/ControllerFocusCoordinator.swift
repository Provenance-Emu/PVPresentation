// Copyright 2026 DolphiniOS Project
// SPDX-License-Identifier: GPL-2.0-or-later

import Combine
import Foundation
import SwiftUI
import os

/// The topmost visible surface owns app navigation. A sheet can cover its
/// presenter without causing onDisappear, so retain earlier owners in order.
@MainActor
public final class ControllerFocusCoordinator: ObservableObject {
    public static let shared = ControllerFocusCoordinator()

    /// The currently-active scope (top of the stack), published so views can
    /// react — e.g. hide a focus ring when they are no longer the owner.
    @Published public private(set) var activeScope: UUID?

    private var stack: [UUID] = []

    // GameController callbacks may read the owner on a background queue.
    private nonisolated static let mirror = OSAllocatedUnfairLock<UUID?>(initialState: nil)

    public nonisolated static func isActiveScope(_ id: UUID) -> Bool {
        mirror.withLock { $0 == id }
    }

    private init() {}

    /// Make `id` the active owner. Idempotent: re-pushing an id already in the
    /// stack moves it to the top, which handles out-of-order appear/disappear.
    public func push(_ id: UUID) {
        stack.removeAll { $0 == id }
        stack.append(id)
        publishOwner()
    }

    /// Remove `id` wherever it sits, not just from the top, so a disappear that
    /// arrives after a newer surface already pushed still cleans up.
    public func pop(_ id: UUID) {
        stack.removeAll { $0 == id }
        publishOwner()
    }

    private func publishOwner() {
        let owner = stack.last
        Self.mirror.withLock { $0 = owner }
        activeScope = owner
    }

    /// True when `id` is the topmost (owning) scope.
    public func isActive(_ id: UUID) -> Bool {
        stack.last == id
    }
}

// MARK: - View integration

public struct ControllerScopeClaim: ViewModifier {
    /// Stable per-modifier-instance id when no explicit one is supplied.
    @State private var generated = UUID()
    private let explicit: UUID?

    public init(explicit: UUID? = nil) {
        self.explicit = explicit
    }

    private var id: UUID { explicit ?? generated }

    public func body(content: Content) -> some View {
        content
            .onAppear { ControllerFocusCoordinator.shared.push(id) }
            .onDisappear { ControllerFocusCoordinator.shared.pop(id) }
    }
}
