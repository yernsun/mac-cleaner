import Foundation

enum Language: String, CaseIterable {
    case system, english = "en", simplified = "zh-Hans", traditional = "zh-Hant", japanese = "ja"
    case german = "de", french = "fr", spanish = "es", portuguese = "pt"

    static let supported = allCases.filter { $0 != .system }
    static let options = allCases.map(\.rawValue).joined(separator: "|")
    static let systemLanguage = resolve(Locale.preferredLanguages)

    static func argument(_ value: String) -> Language? {
        let tag = value.replacingOccurrences(of: "_", with: "-")
        if let exact = allCases.first(where: { $0.rawValue.caseInsensitiveCompare(tag) == .orderedSame }) {
            return exact
        }
        // Accept regional tags, but don't let an unsupported language silently resolve to English.
        guard let region = tag.lastIndex(of: "-"),
              tag[tag.index(after: region)...].wholeMatch(of: #/[a-zA-Z]{2}|[0-9]{3}/#) != nil
        else { return nil }
        let base = String(tag[..<region])
        if base.lowercased() == "zh" { return resolve([tag]) }
        return supported.first { $0.rawValue.caseInsensitiveCompare(base) == .orderedSame }
    }

    static func resolve(_ preferences: [String]) -> Language {
        let names = supported.map(\.rawValue)
        let best = Bundle.preferredLocalizations(from: names, forPreferences: preferences).first
        return best.flatMap(Language.init(rawValue:)) ?? .english
    }

    var effective: Language { self == .system ? Self.systemLanguage : self }
    var label: String {
        switch self {
        case .system: return tr("language.system")
        case .english: return "English"
        case .simplified: return "简体中文"
        case .traditional: return "繁體中文"
        case .japanese: return "日本語"
        case .german: return "Deutsch"
        case .french: return "Français"
        case .spanish: return "Español"
        case .portuguese: return "Português"
        }
    }
}

enum Localization {
    // The CLI sets this once. The UI allows changes between scans only.
    static var language = Language.system
    private static let bundles: [Language: Bundle] = {
        var result = [Language: Bundle]()
        guard let root = Bundle.main.resourceURL else { return result }
        for language in Language.supported {
            result[language] = Bundle(url: root.appendingPathComponent(language.rawValue + ".lproj"))
        }
        return result
    }()

    static func string(_ key: String, language: Language) -> String {
        let table: String
        switch key.split(separator: ".").first {
        case "audit": table = "Audit"
        case "view": table = "View"
        default: table = "Localizable"
        }
        let value = bundles[language.effective]?.localizedString(forKey: key, value: nil, table: table)
        if let value, value != key { return value }
        return bundles[.english]?.localizedString(forKey: key, value: nil, table: table) ?? key
    }
}

func tr(_ key: String, _ arguments: CVarArg...) -> String {
    let template = Localization.string(key, language: Localization.language)
    guard !arguments.isEmpty else { return template }
    return String(format: template, locale: Locale(identifier: Localization.language.effective.rawValue), arguments: arguments)
}

// Keep translation keys in memory so changing language never triggers a new
// scan. JSON consumers still receive ordinary strings in the requested language.
@propertyWrapper
enum ReportText: Hashable, Codable {
    case literal(String)
    case translated(String)
    case named(String, String)
    case counted(String, Int)

    var wrappedValue: String {
        switch self {
        case .literal(let text): return text
        case .translated(let key): return tr(key)
        case .named(let key, let name): return tr(key, name)
        case .counted(let key, let count): return tr(key, count)
        }
    }

    init(from decoder: Decoder) throws {
        self = .literal(try decoder.singleValueContainer().decode(String.self))
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue)
    }
}
