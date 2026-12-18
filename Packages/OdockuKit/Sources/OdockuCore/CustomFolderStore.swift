import Foundation

/// Persists custom pinned folders in `UserDefaults` as JSON `Data` and provides pure list-editing helpers.
public enum CustomFolderStore {
    public static func load(from defaults: UserDefaults = .standard) -> [CustomFolder] {
        guard let data = defaults.data(forKey: SettingsKey.customFolders),
            let decoded = try? JSONDecoder().decode([CustomFolder].self, from: data)
        else { return [] }
        return sanitized(decoded)
    }

    public static func save(_ folders: [CustomFolder], to defaults: UserDefaults = .standard) {
        let clean = sanitized(folders)
        guard let data = try? JSONEncoder().encode(clean) else { return }
        defaults.set(data, forKey: SettingsKey.customFolders)
    }

    /// Deduplicates by standardized path and id, normalizes fields, and caps at `CustomFolder.maxCount`.
    public static func sanitized(_ folders: [CustomFolder]) -> [CustomFolder] {
        var seenPaths = Set<String>()
        var seenIDs = Set<UUID>()
        var result: [CustomFolder] = []
        for folder in folders {
            guard result.count < CustomFolder.maxCount else { break }
            let cleanPath = folder.standardizedPath
            guard !cleanPath.isEmpty, seenPaths.insert(cleanPath).inserted, seenIDs.insert(folder.id).inserted else {
                continue
            }
            result.append(
                CustomFolder(
                    id: folder.id, path: cleanPath, name: folder.name, symbolName: folder.symbolName, tint: folder.tint)
            )
        }
        return result
    }

    /// Appends `folder` if below `CustomFolder.maxCount` and not a duplicate standardized path or id.
    public static func adding(_ folder: CustomFolder, to list: [CustomFolder]) -> [CustomFolder] {
        let clean = sanitized(list)
        guard clean.count < CustomFolder.maxCount else { return clean }
        let targetPath = folder.standardizedPath
        guard !targetPath.isEmpty,
            !clean.contains(where: { $0.standardizedPath == targetPath || $0.id == folder.id })
        else { return clean }
        return clean + [
            CustomFolder(
                id: folder.id, path: targetPath, name: folder.name, symbolName: folder.symbolName, tint: folder.tint)
        ]
    }

    public static func removing(id: UUID, from list: [CustomFolder]) -> [CustomFolder] {
        list.filter { $0.id != id }
    }

    /// Replaces the folder with matching `id` in place unless its standardized path collides with another entry.
    public static func updating(_ folder: CustomFolder, in list: [CustomFolder]) -> [CustomFolder] {
        guard let index = list.firstIndex(where: { $0.id == folder.id }) else { return list }
        let targetPath = folder.standardizedPath
        let collides = list.enumerated().contains { $0.offset != index && $0.element.standardizedPath == targetPath }
        guard !collides else { return list }
        var copy = list
        copy[index] = CustomFolder(
            id: folder.id, path: targetPath, name: folder.name, symbolName: folder.symbolName, tint: folder.tint)
        return copy
    }

    /// Moves the folder with `id` by `direction` (`-1` up, `+1` down), clamping safely within bounds.
    public static func moving(id: UUID, direction: Int, in list: [CustomFolder]) -> [CustomFolder] {
        guard direction != 0, let index = list.firstIndex(where: { $0.id == id }) else { return list }
        let destination = min(max(index + direction, 0), list.count - 1)
        guard destination != index else { return list }
        var copy = list
        let item = copy.remove(at: index)
        copy.insert(item, at: destination)
        return copy
    }
}
