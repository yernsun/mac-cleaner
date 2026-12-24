import Darwin

struct TreeEntry {
    let path: String
    let bytes: Int64
    let isDirectory: Bool
    let modified: Int64
    let incomplete: Bool
}

enum TreeWalk {
    private struct Directory {
        var bytes: Int64
        let modified: Int64
        var incomplete = false
    }

    /// Emit directory totals postorder. Only the open ancestors and multiply
    /// linked inodes need to stay in memory, even for a multi-million-file tree.
    static func scan(root: String, cancelled: () -> Bool, progress: (String) -> Void,
                     issue: (String) -> Void, visit: (TreeEntry) -> Void) {
        guard !cancelled() else { return }
        guard !root.isEmpty, !root.utf8.contains(0), let path = strdup(root) else {
            issue(root)
            return
        }
        defer { free(path) }
        let options = FTS_PHYSICAL | FTS_NOCHDIR | FTS_XDEV
        guard let tree = fts_open([path, nil], options, nil) else {
            issue(root)
            return
        }
        defer { fts_close(tree) }

        var ancestors: [Directory] = []
        var linked = Set<ino_t>()
        var volume: dev_t?
        var count = 0
        while true {
            if count % 128 == 0 && cancelled() { return }
            errno = 0
            guard let node = fts_read(tree) else {
                if errno != 0 { issue(root) }
                return
            }
            let item = node.pointee
            let kind = Int32(item.fts_info)
            let depth = Int(item.fts_level)
            if count % 10_000 == 0 { progress(String(cString: item.fts_path)) }
            count += 1

            // stat is not valid for FTS_NS. A read error can also replace
            // the normal postorder event for an already-open directory.
            let failed = kind == FTS_DNR || kind == FTS_ERR || kind == FTS_NS || kind == FTS_DC
            if failed {
                issue(String(cString: item.fts_path))
                if !ancestors.isEmpty { ancestors[ancestors.count - 1].incomplete = true }
            }
            if kind == FTS_DP || failed {
                guard ancestors.count == depth + 1 else { continue }
                let folder = ancestors.removeLast()
                visit(TreeEntry(path: String(cString: item.fts_path), bytes: folder.bytes,
                                isDirectory: true, modified: folder.modified, incomplete: folder.incomplete))
                if depth > 0 {
                    ancestors[depth - 1].bytes += folder.bytes
                    if folder.incomplete { ancestors[depth - 1].incomplete = true }
                }
                continue
            }

            let info = item.fts_statp.pointee
            if volume == nil { volume = info.st_dev }
            guard volume == info.st_dev else { continue } // FTS_XDEV skips mount contents
            let bytes = Int64(info.st_blocks) * 512
            let modified = Int64(info.st_mtimespec.tv_sec)
            if kind == FTS_D {
                let offline = info.st_flags & UInt32(SF_DATALESS) != 0
                ancestors.append(Directory(bytes: bytes, modified: modified, incomplete: offline))
                if offline {
                    fts_set(tree, node, FTS_SKIP)
                    issue(String(cString: item.fts_path))
                }
                continue
            }

            if info.st_nlink > 1 && !linked.insert(info.st_ino).inserted { continue }
            if depth > 0 { ancestors[depth - 1].bytes += bytes }
            if kind == FTS_F && bytes >= 100_000_000 {
                visit(TreeEntry(path: String(cString: item.fts_path), bytes: bytes,
                                isDirectory: false, modified: modified, incomplete: false))
            }
        }
    }
}
