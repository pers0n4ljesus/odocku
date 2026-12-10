import Foundation

extension SettingsStore {
    /// `{"format":"odocku-settings","version":1,"settings":{…}}`, pretty-printed with sorted keys. Holds the effective
    /// value of every schema key; `shortcut` and `ownPinnedApps` are nested JSON (`ownPinnedApps` omitted when never set).
    public func exportJSON() throws -> Data {
        var settings: [String: Any] = [:]
        for definition in SettingsSchema.all {
            if definition.kind == .json {
                if let object = SettingsJSONValues.exported(from: defaults, key: definition.key) {
                    settings[definition.key] = object
                }
            } else if let value = effectiveValue(of: definition) {
                settings[definition.key] = value.jsonObject
            }
        }
        let root: [String: Any] = ["format": Self.fileFormat, "version": Self.fileVersion, "settings": settings]
        return try JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys])
    }

    /// Validates every entry first, then writes the good ones. Unknown keys are ignored; wrong-typed or
    /// not-allowed values are skipped and reported. Throws only for a file that is not Odocku settings.
    public func importJSON(_ data: Data) throws -> SettingsImportReport {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              root["format"] as? String == Self.fileFormat,
              let settings = root["settings"] as? [String: Any] else { throw SettingsStoreError.notSettingsFile }
        guard let version = (root["version"] as? NSNumber)?.intValue else { throw SettingsStoreError.notSettingsFile }
        guard version == Self.fileVersion else { throw SettingsStoreError.unsupportedVersion(version) }

        var report = SettingsImportReport()
        var writes: [(key: String, object: Any)] = []
        for key in settings.keys.sorted() {
            guard let definition = SettingsSchema.definition(for: key), let object = settings[key] else {
                report.ignored.append(key)
                continue
            }
            if definition.kind == .json {
                if let stored = SettingsJSONValues.stored(from: object, key: key) {
                    writes.append((key, stored))
                } else {
                    report.skipped.append(.init(key: key, reason: .invalid))
                }
                continue
            }
            let parsed = SettingValue.parse(object, kind: definition.kind)
            if let value = parsed.value {
                writes.append((key, value.jsonObject))
            } else if let reason = parsed.reason {
                report.skipped.append(.init(key: key, reason: reason))
            }
        }
        for write in writes {
            defaults.set(write.object, forKey: write.key)
            report.applied.append(write.key)
        }
        return report
    }
}
