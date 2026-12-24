import SwiftUI
import AppKit

struct SpaceView: View {
    @ObservedObject var model: ScanModel

    private var page: Page { model.page }
    private let surface = Color(nsColor: .controlBackgroundColor)
    var body: some View {
        HStack(spacing: 0) {
            sidebar.frame(width: 234).background(.thinMaterial)
            Divider()
            VStack(spacing: 0) {
                toolbar
                Divider()
                VStack(alignment: .leading, spacing: 10) {
                    title
                    if page == .notes { notes }
                    else if page.explorer && (model.folder == nil || model.failed) {
                        empty("folder", model.failed ? tr("view.folder.unreadable") : tr("view.folder.select"),
                              model.failed ? tr("view.folder.unreadableHelp") : tr("view.folder.help"))
                    } else if !page.explorer && model.quick == nil {
                        empty("internaldrive", model.busy ? tr("view.quick.busy") : tr("view.quick.empty"),
                              tr("view.quick.help"))
                    } else { results(model.rows) }
                }
                .padding(.horizontal, 26).padding(.top, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                Divider()
                status
            }.background(surface)
        }
        .onAppear { if model.quick == nil { model.start() } }
        .alert(tr("view.alert.missing"), isPresented: Binding(get: { model.notice != nil }, set: { _ in model.notice = nil })) {
            Button(tr("view.alert.ok")) { model.notice = nil }
        } message: { Text(model.notice ?? "") }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable().frame(width: 39, height: 39)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: "TidyMeter").font(.title2.weight(.semibold))
                    Text(tr("view.subtitle")).font(.callout).foregroundStyle(.secondary)
                }.accessibilityElement(children: .ignore).accessibilityLabel(tr("view.name"))
            }.padding(.top, 24).padding(.bottom, 16)
            VStack(alignment: .leading, spacing: 0) { disk }.padding(.horizontal, 7).padding(.bottom, 15)
            Divider()
            sectionTitle(tr("view.section.priority"), model.quick.map { volumeSize($0.priority) })
            ForEach([Group.cache, .image, .duplicate], id: \.self) { group in
                nav(.group(group), model.quick.map { volumeSize($0[group].bytes) })
            }
            sectionTitle(tr("view.section.others"))
            nav(.group(.review), model.quick.map { "\($0[.review].count)" })
            sectionTitle(tr("view.section.folders"))
            nav(.folders)
            nav(.files)
            Button { model.start(folderPath: home + "/.Trash") } label: {
                Label(tr("view.trash.action"), systemImage: "trash")
                    .foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 10).frame(height: 32).contentShape(Rectangle())
            }.buttonStyle(.plain).disabled(model.busy).help(tr("view.trash.help"))
            Spacer(minLength: 12)
            Divider().padding(.bottom, 8)
            nav(.notes, model.issues.isEmpty ? nil : "\(model.issues.count)")
        }.padding(.horizontal, 12).padding(.bottom, 13)
    }

    @ViewBuilder private var disk: some View {
        let selected = page.explorer && model.folder != nil
        if let disk = selected ? model.scannedDisk : model.disk {
            HStack(spacing: 12) {
                ZStack {
                    Circle().stroke(.secondary.opacity(0.14), lineWidth: 6)
                    Circle().trim(from: 0, to: min(1, max(0, disk.fraction)))
                        .stroke(AngularGradient(colors: [.teal, .blue, .indigo], center: .center),
                                style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(disk.fraction, format: .percent.precision(.fractionLength(0))).font(.system(size: 14, weight: .semibold, design: .rounded))
                }.frame(width: 53, height: 53).accessibilityElement(children: .ignore)
                    .accessibilityLabel(tr("view.disk.usage"))
                    .accessibilityValue(Text(disk.fraction, format: .percent.precision(.fractionLength(0))))
                VStack(alignment: .leading, spacing: 3) {
                    Text(selected ? tr("view.disk.selected") : tr("view.disk.home")).font(.caption).foregroundStyle(.secondary)
                    Text(volumeSize(disk.free)).font(.system(size: 18, weight: .semibold, design: .rounded)).minimumScaleFactor(0.7)
                    Text(tr("view.disk.total", volumeSize(disk.total))).font(.caption).foregroundStyle(.secondary)
                }.lineLimit(1).minimumScaleFactor(0.8)
            }
            if let available = disk.available {
                Text(tr("view.disk.available", volumeSize(available))).font(.caption).foregroundStyle(.secondary)
                    .lineLimit(1).minimumScaleFactor(0.8).padding(.top, 10).help(tr("view.disk.help"))
            }
        }
    }

    private func sectionTitle(_ text: String, _ subtitle: String? = nil) -> some View {
        HStack {
            Text(text)
            Spacer()
            if let subtitle { Text(subtitle).monospacedDigit().fixedSize() }
        }.lineLimit(1).minimumScaleFactor(0.8)
            .foregroundStyle(.secondary).font(.caption.weight(.medium)).padding(.horizontal, 9)
            .padding(.top, 18).padding(.bottom, 5)
    }

    private func nav(_ dest: Page, _ amount: String? = nil) -> some View {
        Button { model.page = dest } label: {
            HStack(spacing: 8) {
                Image(systemName: dest.icon).font(.system(size: 14, weight: .medium))
                    .foregroundStyle(page == dest ? Color.white : dest.color).frame(width: 18)
                Text(dest.title).fontWeight(page == dest ? .medium : .regular).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                if let amount {
                    Text(amount).font(.system(size: 11)).monospacedDigit().fixedSize()
                        .foregroundStyle(page == dest ? Color.white.opacity(0.9) : .secondary)
                }
            }.lineLimit(1).padding(.horizontal, 9).frame(height: 35)
                .foregroundStyle(page == dest ? Color.white : .primary)
                .background(page == dest ? Color.blue : .clear, in: RoundedRectangle(cornerRadius: 8))
                .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private var toolbar: some View {
        HStack(spacing: 10) {
            ViewThatFits(in: .horizontal) {
                Label(tr("view.readOnly"), systemImage: "lock").fixedSize()
                Label(tr("view.readOnly"), systemImage: "lock").labelStyle(.iconOnly)
            }.font(.callout).foregroundStyle(.secondary).help(tr("view.readOnly"))
            LanguagePicker(model: model)
            Spacer(minLength: 0)
            Button { model.start() } label: { Label(tr("view.scan.quick"), systemImage: "arrow.clockwise") }
                .keyboardShortcut("r", modifiers: .command).fixedSize()
            Button(tr("view.scan.home")) { model.start(folderPath: home) }.fixedSize()
            Button { model.chooseFolder() } label: { Label(tr("view.scan.choose"), systemImage: "folder.badge.plus") }
                .keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).fixedSize()
        }.disabled(model.busy).lineLimit(1).padding(.horizontal, 16).frame(height: 58)
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(page.title).font(.system(size: 24, weight: .bold))
                Spacer()
                if case .group(let group) = page, let quick = model.quick {
                    Text(volumeSize(quick[group].bytes)).font(.system(size: 23, weight: .semibold, design: .rounded))
                        .foregroundStyle(page.color)
                } else if page.explorer, let bytes = model.folderSize {
                    Text(tr("view.scan.visible", volumeSize(bytes))).font(.headline).foregroundStyle(.secondary)
                }
            }
            Text(page.detail).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.padding(.vertical, 7)
    }

    private var status: some View {
        HStack(spacing: 8) {
            if model.busy {
                ProgressView().controlSize(.small)
                Button(tr("view.scan.stop")) { model.stop() }.controlSize(.small)
            } else {
                Image(systemName: "checkmark.circle").foregroundStyle(.teal)
            }
            Text(model.status).lineLimit(1).truncationMode(.middle)
            Spacer(minLength: 8)
            if !model.issues.isEmpty || model.quick?.notes.isEmpty == false {
                Button(tr("view.scan.skipped")) { model.page = .notes }.buttonStyle(.link)
            } else {
                Text(tr("view.scan.caveat")).lineLimit(1)
            }
        }.font(.caption).foregroundStyle(.secondary).padding(.horizontal, 22).frame(height: 37)
    }

    @ViewBuilder private var pathBar: some View {
        if let folder = model.folder, page.explorer {
            let path = page == .files ? folder.root : model.current
            HStack {
                if page == .folders {
                    Button { model.current = (path as NSString).deletingLastPathComponent; model.query = "" } label: {
                        Image(systemName: "chevron.left")
                    }.disabled(path == folder.root).help(tr("view.path.up")).accessibilityLabel(tr("view.path.up"))
                    Button(tr("view.path.root")) { model.current = folder.root; model.query = "" }.disabled(path == folder.root)
                }
                Button { model.reveal([path]) } label: {
                    Label(compactPath(path), systemImage: "folder.fill").lineLimit(1).truncationMode(.middle)
                }.buttonStyle(.link).help(path)
                Spacer()
                Button { model.start(folderPath: folder.root) } label: { Label(tr("view.path.rescan"), systemImage: "arrow.clockwise") }
                    .disabled(model.busy)
            }.controlSize(.small)
        }
    }

    @ViewBuilder private func results(_ items: [Item]) -> some View {
        pathBar
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(tr("view.filter.placeholder"), text: $model.query).textFieldStyle(.plain)
                if !model.query.isEmpty {
                    Button { model.query = "" } label: { Image(systemName: "xmark.circle.fill") }.buttonStyle(.plain)
                        .accessibilityLabel(tr("view.filter.clear"))
                }
            }.padding(.horizontal, 9).padding(.vertical, 6).frame(maxWidth: 260)
                .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 7))
            Text(tr("view.items.count", items.count)).font(.callout).foregroundStyle(.secondary)
            Spacer()
            if page == .group(.image) || page == .group(.duplicate) {
                Button(tr("view.items.select", items.count)) { model.reveal(items.map(\.path)) }.disabled(items.isEmpty)
            }
            Label(tr("view.items.size"), systemImage: "arrow.down").font(.caption).foregroundStyle(.secondary)
        }
        Divider()
        if items.isEmpty {
            empty("magnifyingglass", model.query.isEmpty ? tr("view.items.empty") : tr("view.items.noMatch"),
                  page == .folders ? tr("view.items.foldersHelp") : tr("view.items.filterHelp"))
        } else {
            let largest = max(items.first?.bytes ?? 1, 1)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(items) { item in
                        row(item, scale: largest)
                        Divider()
                    }
                }.padding(.trailing, 8)
            }.id(page.title + model.current + model.query)
        }
    }

    private func row(_ item: Item, scale: Int64) -> some View {
        let folder = page == .folders && model.folder?.folders.contains(where: { $0.path == item.path }) == true
        let icon = page == .folders ? (folder ? "folder.fill" : "doc") : page.icon
        return HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 17, weight: .medium)).foregroundStyle(page.color)
                .frame(width: 36, height: 36).background(page.color.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    if folder {
                        Button { model.current = item.path; model.query = "" } label: {
                            HStack(spacing: 4) { Text(item.title); Image(systemName: "chevron.right").font(.caption2) }
                        }.buttonStyle(.link)
                    } else { Text(item.title) }
                    if item.incomplete { Text(tr("view.items.partial")).foregroundStyle(.orange).font(.caption) }
                }.lineLimit(1).truncationMode(.middle).font(.body.weight(.semibold)).help(item.path)
                if !item.hint.isEmpty {
                    if let keeper = item.keeper {
                        Button(item.hint) { model.reveal([keeper]) }.buttonStyle(.link).help(keeper)
                            .lineLimit(1).truncationMode(.middle).font(.callout)
                    } else {
                        Text(item.hint).foregroundStyle(.secondary).font(.callout).fixedSize(horizontal: false, vertical: true)
                    }
                }
                if page != .group(.duplicate) && page != .group(.image) && page != .folders {
                    Text(compactPath(item.path)).font(.caption).foregroundStyle(.secondary)
                        .lineLimit(1).truncationMode(.middle)
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 7) {
                Text(volumeSize(item.bytes)).monospacedDigit().fontWeight(.medium)
                GeometryReader { geo in
                    Capsule().fill(.secondary.opacity(0.12)).overlay(alignment: .leading) {
                        Capsule().fill(page.color.opacity(0.78)).frame(width: max(2, geo.size.width * CGFloat(item.bytes) / CGFloat(scale)))
                    }
                }.frame(height: 4)
            }.frame(width: 95)
            Button { model.reveal([item.path]) } label: {
                Image(systemName: "magnifyingglass").frame(width: 19, height: 19)
            }.buttonStyle(.borderless).help(tr("view.items.reveal")).accessibilityLabel(tr("view.items.revealNamed", item.title))
        }.padding(.vertical, 14).contentShape(Rectangle())
            .contextMenu {
                Button(tr("view.items.reveal")) { model.reveal([item.path]) }
                Button(tr("view.items.copy")) { model.copyPath(item.path) }
                if let keeper = item.keeper { Button(tr("view.items.keeper")) { model.reveal([keeper]) } }
            }
    }

    private func empty(_ icon: String, _ title: String, _ text: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon).font(.largeTitle).foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(text).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var notes: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                Text(tr("view.notes.scope")).font(.headline)
                Text(tr("view.notes.quick"))
                Text(tr("view.notes.folders"))
                Text(tr("view.notes.size"))
                Divider()
                Text(tr("view.notes.skipped")).font(.headline)
                ForEach(model.quick?.notes ?? [], id: \.self) { Text($0.wrappedValue).foregroundStyle(.orange) }
                Text(tr("view.notes.limitations"))
                if model.quick == nil && model.folder == nil { Text(tr("view.notes.empty")) }
                else if model.issues.isEmpty { Text(tr("view.notes.noSkipped")).foregroundStyle(.secondary) }
                LazyVStack(alignment: .leading, spacing: 7) {
                    ForEach(Array(model.issues.enumerated()), id: \.offset) { _, path in
                        Text(compactPath(path)).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading).padding(.trailing, 12).padding(.bottom, 22)
        }
    }
}
