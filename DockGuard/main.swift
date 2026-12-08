import Foundation

// DockGuard: on-demand launchd helper (MachServices). Restores the native Dock if Odocku dies.
let runtime = DockGuardRuntime()
runtime.start()
dispatchMain()
