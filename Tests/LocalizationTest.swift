import Foundation

@main enum LocalizationTest {
    static func main() throws {
        precondition(Language.resolve(["en-GB"]) == .english)
        precondition(Language.resolve(["zh-Hans-CN"]) == .simplified)
        precondition(Language.resolve(["zh-Hant-TW"]) == .traditional)
        precondition(Language.resolve(["ja-JP"]) == .japanese)
        let variants: [(String, Language)] = [
            ("de-DE", .german), ("fr-CA", .french), ("es-MX", .spanish),
            ("pt-BR", .portuguese), ("pt-PT", .portuguese)
        ]
        for (tag, expected) in variants {
            precondition(Language.resolve([tag]) == expected, "System locale \(tag)")
            precondition(Language.argument(tag) == expected, "CLI locale \(tag)")
            Localization.language = expected
            let label = expected == .french ? "1,50 Go" : "1,50 GB"
            precondition(volumeSize(1_500_000_000) == label, "Invalid size for \(tag)")
        }
        precondition(Language.argument("pt_BR") == .portuguese)
        precondition(Language.argument("zh-Hant") == .traditional)
        precondition(Language.argument("zh-Hant-TW") == .traditional)
        precondition(Language.argument("es-419") == .spanish)
        precondition(Language.argument("zh-Latn-CN") == nil)
        precondition(Language.argument("xx-YY") == nil && Language.argument("de-invalid") == nil)
        precondition(Language.argument("system") == .system)
        let root = Bundle.main.resourceURL!
        let pattern = try Regex(#"%(?:ld|@|%|.)?"#)
        func formats(_ text: String) -> [String] {
            text.matches(of: pattern).map { String(text[$0.range]) }
        }
        func read(_ table: String, _ language: Language) throws -> [String: String] {
            let file = root.appendingPathComponent("\(language.rawValue).lproj/\(table).strings")
            let data = try Data(contentsOf: file)
            guard let entries = try PropertyListSerialization.propertyList(from: data, format: nil)
                as? [String: String], !entries.isEmpty else { fatalError("Invalid strings file: \(file.path)") }
            return entries
        }

        // Compare raw files first so a fallback translation cannot hide missing keys.
        var known = Set<String>()
        for table in ["Localizable", "View", "Audit", "InfoPlist"] {
            let reference = try read(table, .english)
            if table != "InfoPlist" { known.formUnion(reference.keys) }
            for language in Language.supported {
                Localization.language = language
                let strings = try read(table, language)
                let difference = Set(strings.keys).symmetricDifference(reference.keys)
                let name = "\(language.rawValue)/\(table)"
                precondition(difference.isEmpty, "\(name) mismatched keys: \(difference)")
                for (key, text) in strings {
                    precondition(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                                 "\(name) empty translation: \(key)")
                    let tokens = formats(text)
                    precondition(tokens == formats(reference[key]!) && tokens.allSatisfy { ["%@", "%ld", "%%"].contains($0) },
                                 "\(name) incompatible placeholders: \(key)")
                    if table != "InfoPlist" {
                        precondition(tr(key) == text, "\(name) failed lookup: \(key)")
                    }
                }
            }
        }

        let lookup = try Regex(#"(?:\btr|\.translated|\.named|\.counted)\("[\w.]+""#)
        for file in try FileManager.default.contentsOfDirectory(atPath: "Sources") where file.hasSuffix(".swift") {
            let source = try String(contentsOfFile: "Sources/" + file, encoding: .utf8)
            for match in source.matches(of: lookup) {
                let key = String(source[match.range].split(separator: #"""#)[1])
                precondition(known.contains(key), "Missing translation for \(key) in \(file)")
            }
        }
        try checkGuides()
        print("Localization tests passed for \(Language.supported.count) languages")
    }

    static func checkGuides() throws {
        let names: [Language: String] = [.english: "README.md", .simplified: "README.zh-CN.md",
                                         .traditional: "README.zh-TW.md"]
        func guide(_ language: Language) -> String {
            names[language] ?? "README.\(language.rawValue).md"
        }
        for language in Language.supported {
            let file = guide(language)
            let text = try String(contentsOfFile: file, encoding: .utf8)
            precondition(text.contains("--lang " + Language.options), "Outdated CLI options in \(file)")
            let download = "https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip"
            precondition(text.contains("](\(download))"), "Missing public download in \(file)")
            precondition(text.contains("](docs/NOTARIZATION.md)"), "Missing Apple signing guide in \(file)")
            for other in Language.supported where other != language {
                precondition(text.contains("](\(guide(other)))"), "\(file) missing link to \(guide(other))")
            }
            let suffix = language == .simplified ? "zh" : language.rawValue
            for feature in ["mac-cleaner", "duplicate-finder"] {
                let image = "docs/images/tidymeter-\(feature)-\(suffix).png"
                precondition(text.contains("](\(image))") && FileManager.default.fileExists(atPath: image),
                             "Missing screenshot for \(file): \(image)")
            }
        }
    }
}
