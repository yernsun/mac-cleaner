import SwiftUI

struct LanguagePicker: View {
    @ObservedObject var model: ScanModel

    var body: some View {
        Menu {
            Picker(tr("language.title"), selection: Binding(
                get: { model.language }, set: model.changeLanguage
            )) {
                ForEach(Language.allCases, id: \.self) { language in
                    Text(language.label).tag(language)
                }
            }.pickerStyle(.inline)
        } label: {
            Label(model.language.effective.label, systemImage: "globe")
        }
        .fixedSize()
        .disabled(model.busy)
        .help(tr("language.title"))
        .accessibilityLabel(tr("language.title"))
    }
}
