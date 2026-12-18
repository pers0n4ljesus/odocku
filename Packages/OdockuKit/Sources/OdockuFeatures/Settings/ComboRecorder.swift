import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Generic shortcut recorder pill with a Reset button when customized away from `defaultCombo`.
struct ComboRecorder: View {
    let combo: KeyCombo
    let defaultCombo: KeyCombo
    let onChange: (KeyCombo?) -> Void

    @State private var isRecording = false
    @State private var monitor: Any?
    @State private var window: NSWindow?

    private var coordinator: AppCoordinator { .shared }

    var body: some View {
        HStack(spacing: GlassTokens.Recorder.clearButtonSpacing) {
            Button(action: startRecording) {
                if isRecording {
                    Text("Type shortcut…").foregroundStyle(.secondary)
                } else {
                    Text(combo.displayString)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, GlassTokens.Recorder.horizontalPadding)
            .frame(minWidth: GlassTokens.Recorder.minWidth, minHeight: GlassTokens.Recorder.height)
            .background(GlassTokens.Recorder.restFill, in: .capsule)
            .overlay {
                if isRecording {
                    Capsule().strokeBorder(Color.accentColor, lineWidth: GlassTokens.Recorder.borderWidth)
                }
            }

            if combo != defaultCombo, !isRecording {
                Button("Reset") { onChange(nil) }
                    .buttonStyle(.borderless)
                    .controlSize(.small)
                    .foregroundStyle(.secondary)
                    .help("Reset to \(defaultCombo.displayString)")
            }
        }
        .onDisappear { cancelRecording() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            cancelRecording()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { note in
            if let window, note.object as? NSWindow === window { cancelRecording() }
        }
    }

    private func startRecording() {
        guard !isRecording else { return }
        isRecording = true
        NSApp.activate()
        window = NSApp.keyWindow
        coordinator.suspendShortcut()
        let window = self.window
        let captures = { @MainActor in window.map { NSApp.keyWindow === $0 } ?? true }
        if coordinator.keyCapture.start(shouldCapture: captures, { handle($0) }) { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let captured = KeyCombo(
                keyCode: UInt32(event.keyCode), modifiers: Self.modifiers(from: event.modifierFlags))
            let consumed = MainActor.assumeIsolated {
                guard isRecording else { return false }
                handle(captured)
                return true
            }
            return consumed ? nil : event
        }
    }

    private func cancelRecording() {
        guard isRecording else { return }
        stopRecording()
        isRecording = false
    }

    private func handle(_ captured: KeyCombo) {
        guard isRecording else { return }
        if captured.keyCode == 53 {  // Esc
            cancelRecording()
            return
        }
        guard captured.isValid else {
            NSSound.beep()
            return
        }
        stopRecording()
        isRecording = false
        onChange(captured)
    }

    private func stopRecording() {
        coordinator.keyCapture.stop()
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        window = nil
        coordinator.resumeShortcut()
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
