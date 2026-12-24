import CryptoKit
import Darwin
import Foundation

struct DownloadItem {
    let path: String
    let bytes: Int64
    let keeper: String?
}

struct DownloadResults {
    var installers: [DownloadItem] = []
    var duplicates: [DownloadItem] = []
    var notes: [ReportText] = []
}

enum DownloadAudit {
    private struct Entry {
        let path: String
        let info: stat

        var bytes: Int64 { Int64(info.st_blocks) * 512 }
        var isCopy: Bool {
            let name = (path as NSString).lastPathComponent
            return name.range(of: #" \([0-9]+\)(?:\.|$)"#, options: .regularExpression) != nil
        }

        func matches(_ current: stat) -> Bool {
            current.st_dev == info.st_dev && current.st_ino == info.st_ino &&
            current.st_nlink == 1 && current.st_flags == info.st_flags &&
            current.st_size == info.st_size && current.st_blocks == info.st_blocks &&
            current.st_mtimespec.tv_sec == info.st_mtimespec.tv_sec &&
            current.st_mtimespec.tv_nsec == info.st_mtimespec.tv_nsec &&
            current.st_ctimespec.tv_sec == info.st_ctimespec.tv_sec &&
            current.st_ctimespec.tv_nsec == info.st_ctimespec.tv_nsec
        }

        var unchanged: Bool {
            var current = stat()
            return lstat(path, &current) == 0 && matches(current)
        }

        func digest(cancelled: () -> Bool) -> SHA256.Digest? {
            let fd = open(path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
            guard fd >= 0 else { return nil }
            defer { close(fd) }
            var current = stat()
            guard fstat(fd, &current) == 0, matches(current) else { return nil }
            var hash = SHA256()
            var buffer = [UInt8](repeating: 0, count: 1 << 20)
            var remaining = info.st_size
            while remaining > 0 {
                if cancelled() { return nil }
                let count = buffer.withUnsafeMutableBytes { read(fd, $0.baseAddress, $0.count) }
                guard count > 0 else { return nil }
                buffer.withUnsafeBytes { hash.update(bufferPointer: UnsafeRawBufferPointer(rebasing: $0[..<count])) }
                remaining -= Int64(count)
            }
            guard remaining == 0, fstat(fd, &current) == 0, matches(current) else { return nil }
            return hash.finalize()
        }
    }

    private static func mountedImages() -> Set<String>? {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/hdiutil")
        process.arguments = ["info", "-plist"]
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0,
                  let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
                  let images = plist["images"] as? [[String: Any]] else { return nil }
            var paths = Set<String>()
            for image in images {
                guard let path = image["image-path"] as? String else { return nil }
                paths.insert(imageKey(path))
            }
            return paths
        } catch { return nil }
    }

    private static func imageKey(_ path: String) -> String {
        URL(fileURLWithPath: path, isDirectory: false).resolvingSymlinksInPath().path.lowercased()
    }

    static func scan(directory: String, cancelled: () -> Bool, progress: (String) -> Void) -> DownloadResults {
        var result = DownloadResults()
        if cancelled() { return result }
        progress(tr("audit.downloads.checking"))
        var root = stat()
        guard lstat(directory, &root) == 0, root.st_mode & S_IFMT == S_IFDIR,
              root.st_flags & UInt32(SF_DATALESS) == 0,
              let names = try? FileManager.default.contentsOfDirectory(atPath: directory) else {
            result.notes.append(.translated("audit.downloads.unavailable"))
            return result
        }

        var images: [Entry] = []
        var bySize: [Int64: [Entry]] = [:]
        var skipped = 0
        for name in names {
            if cancelled() { return DownloadResults() }
            let path = (directory as NSString).appendingPathComponent(name)
            var info = stat()
            guard lstat(path, &info) == 0 else { skipped += 1; continue }
            guard info.st_mode & S_IFMT == S_IFREG, info.st_nlink == 1, info.st_blocks > 0,
                  info.st_dev == root.st_dev, info.st_flags & UInt32(SF_DATALESS) == 0 else { continue }
            let entry = Entry(path: path, info: info)
            if name.lowercased().hasSuffix(".dmg") {
                images.append(entry)
            } else if info.st_size >= 1_000_000 {
                bySize[info.st_size, default: []].append(entry)
            }
        }

        // Compare only same-size files. Recheck paths after hashing to catch a moved or replaced original.
        let candidates = bySize.values.filter { $0.count > 1 }.flatMap { $0 }
        var groups: [SHA256.Digest: [Entry]] = [:]
        for (i, entry) in candidates.enumerated() {
            if cancelled() { return DownloadResults() }
            progress(tr("audit.downloads.comparing", i + 1, candidates.count))
            guard let digest = entry.digest(cancelled: cancelled) else { skipped += 1; continue }
            groups[digest, default: []].append(entry)
        }
        if cancelled() { return DownloadResults() }
        for group in groups.values where group.count > 1 {
            let stable = group.filter { $0.unchanged }.sorted { a, b in
                if a.isCopy != b.isCopy { return !a.isCopy }
                let t = (a.info.st_mtimespec.tv_sec, a.info.st_mtimespec.tv_nsec)
                let u = (b.info.st_mtimespec.tv_sec, b.info.st_mtimespec.tv_nsec)
                return t == u ? a.path < b.path : t < u
            }
            skipped += group.count - stable.count
            guard let keeper = stable.first else { continue }
            for copy in stable.dropFirst() {
                result.duplicates.append(DownloadItem(path: copy.path, bytes: copy.bytes, keeper: keeper.path))
            }
        }
        if !images.isEmpty {
            progress(tr("audit.downloads.mounted"))
            if let mounted = mountedImages() {
                for image in images where !mounted.contains(imageKey(image.path)) {
                    guard image.unchanged else { skipped += 1; continue }
                    result.installers.append(DownloadItem(path: image.path, bytes: image.bytes, keeper: nil))
                }
            } else {
                result.notes.append(.translated("audit.downloads.unknownMounts"))
            }
        }
        if skipped > 0 { result.notes.append(.counted("audit.downloads.skipped", skipped)) }
        result.installers.sort { $0.bytes > $1.bytes }
        result.duplicates.sort { $0.bytes > $1.bytes }
        return cancelled() ? DownloadResults() : result
    }
}
