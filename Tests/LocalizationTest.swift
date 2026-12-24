import Foundation

@main enum LocalizationTest {
    static func main() throws {
        precondition(Language.resolve(["en-GB"]) == .english)
        precondition(Language.resolve(["zh-Hans-CN"]) == .simplified)
        precondition(Language.resolve(["zh-Hant-TW"]) == .traditional)
        precondition(Language.resolve(["ja-JP"]) == .japanese)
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
        print("Localization tests passed for \(Language.supported.count) languages")
    }
}
