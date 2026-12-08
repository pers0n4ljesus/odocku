import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Shortcut field with Rest / Recording / Conflict states (`wire-05` "Shortcut recorder — states").
struct ShortcutRecorder: View {
    private enum Phase: Equatable {
        case rest, recording
        case conflict(String)
    }

    @State private var phase: Phase = .rest
    @State private var monitor: Any?
    /// Combo shown in the Conflict state (the rejected one).
    @State private var rejected: KeyCombo?

    private var coordinator: AppCoordinator { .shared }

    var body: some View {
        VStack(alignment: .trailing, spacing: GlassTokens.Recorder.captionSpacing) {
            HStack(spacing: GlassTokens.Recorder.clearButtonSpacing) {
                Button(action: startRecording) { pillLabel }
                    .buttonStyle(.plain)
                    .padding(.horizontal, GlassTokens.Recorder.horizontalPadding)
                    .frame(minWidth: GlassTokens.Recorder.minWidth, minHeight: GlassTokens.Recorder.height)
                    .background(GlassTokens.Recorder.restFill, in: .capsule)
                    .overlay(border)
                if coordinator.shortcut != nil, phase == .rest {
                    Button(action: clear) { Image(systemName: "xmark.circle.fill") }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                        .help("Clear shortcut")
                }
            }
            if case .conflict(let message) = phase {
                Text(message).font(.caption).foregroundStyle(GlassTokens.Color.danger)
            }
        }
        .onDisappear { stopRecording(resume: true) }
    }

    @ViewBuilder private var pillLabel: some View {
        switch phase {
        case .recording:
            Text("Type shortcut…").foregroundStyle(.secondary)
        case .conflict:
            Text(rejected?.displayString ?? "").foregroundStyle(GlassTokens.Color.danger)
        case .rest:
            if let combo = coordinator.shortcut {
                Text(combo.displayString)
            } else {
                Text("Record shortcut").foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var border: some View {
        switch phase {
        case .recording:
            Capsule().strokeBorder(Color.accentColor, lineWidth: GlassTokens.Recorder.borderWidth)
        case .conflict:
            Capsule().strokeBorder(GlassTokens.Color.danger, lineWidth: GlassTokens.Recorder.borderWidth)
        case .rest:
            EmptyView()
        }
    }

    private func startRecording() {
        guard phase != .recording else { return }
        phase = .recording
        rejected = nil
        coordinator.suspendShortcut()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            MainActor.assumeIsolated { handle(event) } ? nil : event
        }
    }

    /// Returns true when the event was consumed.
    private func handle(_ event: NSEvent) -> Bool {
        guard phase == .recording else { return false }
        if event.keyCode == 53 {  // Esc
            stopRecording(resume: true)
            phase = .rest
            return true
        }
        let combo = KeyCombo(keyCode: UInt32(event.keyCode), modifiers: Self.modifiers(from: event.modifierFlags))
        stopRecording(resume: false)
        switch coordinator.setShortcut(combo) {
        case .ok:
            phase = .rest
        case .invalid:
            NSSound.beep()
            startRecording()
        case .conflict(let message):
            rejected = combo
            coordinator.resumeShortcut()
            phase = .conflict(message)
        }
        return true
    }

    private func clear() {
        _ = coordinator.setShortcut(nil)
        phase = .rest
    }

    private func stopRecording(resume: Bool) {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        if resume, phase == .recording { coordinator.resumeShortcut() }
    }

    private static func modifiers(from flags: NSEvent.ModifierFlags) -> KeyCombo.Modifiers {
        var m: KeyCombo.Modifiers = []
        if flags.contains(.command) { m.insert(.command) }
        if flags.contains(.option) { m.insert(.option) }
        if flags.contains(.control) { m.insert(.control) }
        if flags.contains(.shift) { m.insert(.shift) }
        return m
    }
}
