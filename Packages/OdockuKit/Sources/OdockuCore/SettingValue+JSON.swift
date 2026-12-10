import Foundation

extension SettingValue {
    /// A JSON-serialisable form.
    var jsonObject: Any {
        switch self {
        case .bool(let v): v
        case .double(let v): v
        case .int(let v): v
        case .string(let v): v
        case .stringArray(let v): v
        }
    }

    /// Validates a JSON/property-list object against `kind`. nil `reason` means the value is good.
    static func parse(_ object: Any, kind: SettingKind) -> (value: SettingValue?, reason: SettingsImportReport.Reason?) {
        switch kind {
        case .bool:
            guard let n = object as? NSNumber, n.isBoolean else { return (nil, .wrongType) }
            return (.bool(n.boolValue), nil)
        case .double:
            guard let n = object as? NSNumber, !n.isBoolean, n.doubleValue.isFinite else { return (nil, .wrongType) }
            return (.double(n.doubleValue), nil)
        case .int:
            guard let n = object as? NSNumber, !n.isBoolean else { return (nil, .wrongType) }
            let d = n.doubleValue
            guard d.isFinite, d == d.rounded(), abs(d) < 9_007_199_254_740_992 else { return (nil, .wrongType) }
            return (.int(Int(d)), nil)
        case .string(let allowed):
            guard let s = object as? String else { return (nil, .wrongType) }
            if let allowed, !allowed.contains(s) { return (nil, .notAllowed(s)) }
            return (.string(s), nil)
        case .stringArray:
            guard let a = object as? [Any], a.allSatisfy({ $0 is String }) else { return (nil, .wrongType) }
            return (.stringArray(a.compactMap { $0 as? String }), nil)
        case .json:
            return (nil, .wrongType)
        }
    }
}

extension NSNumber {
    /// NSNumber bridges Bool, Int and Double alike; only the CoreFoundation type id tells a real boolean.
    var isBoolean: Bool { CFGetTypeID(self) == CFBooleanGetTypeID() }
}
