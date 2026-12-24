# TidyMeter · Mac 清理助手

[English](README.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md)

[**下载最新版 Mac 应用（ZIP）**](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) · [版本说明](https://github.com/yernsun/mac-cleaner/releases/latest) · [命令行](#命令行与-json) · [常见问题](#常见问题)

**TidyMeter Mac Cleaner 是一款免费开源的 Mac 磁盘空间分析工具，能帮你找出最占空间的文件和文件夹。** 打开应用即可检查常见缓存、未挂载的 DMG 和下载目录中的重复文件。也可以单独扫描项目目录，按占用从大到小查看文件，再到 Finder 核对。

**源码公开可审查 · 无广告 · 无遥测 · 无常驻后台**

扫描在本机完成，无需注册。TidyMeter 以只读方式检查文件，不会删除或移动文件、清空废纸篓或上传结果。你可以[审查源码](Sources)、[查看构建流程](.github/workflows/build.yml)，也可以自行编译。

![TidyMeter 简体中文界面，按磁盘占用列出检查结果，并显示磁盘空闲容量和优先检查分类](docs/images/tidymeter-mac-cleaner-zh.png)

*图中使用演示数据。*

## 它在 Mac 上做了什么？

| 特性 | 可以核查的实现 |
| --- | --- |
| 开源可审查 | [构建脚本](build.sh)使用系统 SDK 编译 [Swift 源码](Sources)，不安装第三方依赖或广告 SDK。 |
| 本地分析 | [目录扫描](Sources/TreeWalk.swift)读取文件元数据。[下载检查](Sources/Downloads.swift)读取同尺寸候选文件以比对哈希，并调用系统命令 `/usr/bin/hdiutil info -plist` 识别已挂载镜像。 |
| 无广告、无遥测 | 应用没有广告、统计上报、账号系统、远程指令监听或自动更新模块。可查看[程序入口](Sources/main.swift)与 [Finder 操作](Sources/App.swift)。 |
| 不保存扫描记录 | 扫描结果和工具栏中的语言选择只保存在本次运行的内存中。[命令行](Sources/CLI.swift)默认将结果打印到终端。 |
| 无常驻后台 | 不安装登录项、特权辅助程序、启动代理或后台守护进程。按 ⌘Q 退出即可结束本次运行。 |

## 安装

支持 **macOS 13 及以上版本**，同时支持 Apple 芯片和 Intel Mac。界面默认跟随系统。扫描完成后，可在工具栏的地球菜单中切换简体中文、繁体中文、英语、日语、德语、法语、西班牙语和葡萄牙语，无需重新扫描。

### 直接下载 Mac 版

1. [下载最新稳定版 ZIP](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip)，无需注册或登录 GitHub。
2. 如需校验，请把同一版本的 [SHA256SUMS](https://github.com/yernsun/mac-cleaner/releases/latest/download/SHA256SUMS) 和 ZIP 保存到同一个文件夹，在该目录运行 `shasum -a 256 -c SHA256SUMS`。
3. 解压得到 `TidyMeter Mac Cleaner.app`，将它拖入“应用程序”文件夹。

`v1.2.0` 和默认的本地构建使用临时签名（ad hoc），未经 Apple 公证，macOS 可能会阻止首次打开。后续版本的 Developer ID 签名和公证状态可在[版本说明](https://github.com/yernsun/mac-cleaner/releases)中查看。

### 从源码构建

在装有 Xcode 和 Swift 编译器的 Mac 上运行

```bash
git clone https://github.com/yernsun/mac-cleaner.git
cd mac-cleaner
./build.sh
./test.sh "dist/TidyMeter Mac Cleaner.app"
open "dist/TidyMeter Mac Cleaner.app"
```

## 怎样定位 Mac 上的大文件和重复文件？

| 想检查什么 | 在应用里怎么做 |
| --- | --- |
| 浏览器和开发工具缓存 | 按 ⌘R 运行“快速检查”，在“可重建缓存”中查看 Chrome、npm、pip、Xcode 等项目。优先使用各应用自带的清理功能。 |
| 下载的安装包 | 打开“未挂载镜像”，检查“下载”顶层的 DMG 文件。镜像也可能保存独有资料，请先确认用途。 |
| 重复下载的文件 | 打开“重复副本”。每组会排除一份建议保留的文件，点链接可在 Finder 中查看它。 |
| 项目目录里的大文件 | 按 ⌘O 选择目录，或点“扫描主目录”。从“目录占用”逐层展开，切到“大文件”查看整个扫描范围。 |
| 虚拟磁盘、模型和备份 | 打开“谨慎核对”。这些项目可能包含唯一数据，未计入“优先检查”合计。 |

例如，要查明某个开发项目为何变大，按 ⌘O 选择项目根目录，在“目录占用”中打开占用最大的子目录。点结果右侧的放大镜，在 Finder 中核对文件。自行处理文件后，点“重新扫描”查看变化。

## 如何在 Mac 上查找重复下载的文件？

按 ⌘R 运行快速检查，打开“重复副本”。程序先找出大小相同的文件，再比较 SHA-256。每组会留出一份建议保留的文件，点蓝色链接就能在 Finder 中定位。筛选之后，“在 Finder 中选中”只会选中当前列表显示的额外副本。

![TidyMeter 深色模式下的重复文件查找器，展示虚构的重复下载、建议保留的原件和文件大小](docs/images/tidymeter-duplicate-finder-zh.png)

## 命令行与 JSON

图形应用内置命令行工具。以下示例从源码仓库根目录运行。

```bash
tidymeter="./dist/TidyMeter Mac Cleaner.app/Contents/MacOS/TidyMeter"

# 用简体中文查看快速检查结果
"$tidymeter" --quick --lang zh-Hans

# 列出文稿目录中占用最大的文件夹和文件
"$tidymeter" --scan "$HOME/Documents"

# 将下载目录的大小分析保存为 JSON
"$tidymeter" --scan "$HOME/Downloads" --json > downloads.json
```

两种扫描均支持 `--lang system|en|zh-Hans|zh-Hant|ja|de|fr|es|pt` 和 `--json`。也可以指定 `de-AT`、`fr-CA`、`es-MX` 等地区代码。`pt-BR` 和 `pt-PT` 共用巴西葡萄牙语译文。

快速检查的 JSON 在 `items` 下使用固定分组键 `cache`、`image`、`duplicate`、`review`，切换语言不会改变键名。

`--scan` 的文本输出分别列出占用最大的 25 个目录和 25 个文件。JSON 返回所有达到显示下限的项目，大小以字节为单位。报告包含完整路径，分享前请检查隐私信息。

## 常见问题

### TidyMeter 是免费的 Mac 清理工具吗？

是。应用无需注册或订阅，源码按 Apache 2.0 许可证开放。TidyMeter 帮你定位文件和评估占用，删除操作由你在 Finder 或对应应用中完成。

### 怎样核查是否有后门或隐蔽的网络活动？

可查看对应提交的[运行时代码](Sources)和[构建流程](.github/workflows/build.yml)。当前应用没有内置网络客户端，也没有下载和执行远程代码的机制。用[同一版本](https://github.com/yernsun/mac-cleaner/releases/latest)的 `SHA256SUMS` 校验可以确认下载的 ZIP 与发布的文件一致。也可以直接从审查过的源码编译。

### 卸载后会留下什么？

退出后将 `TidyMeter Mac Cleaner.app` 移到废纸篓即可。没有需要另行卸载的后台服务或扫描数据库。下载的 ZIP 及自行保存的报告可以单独处理。macOS 仍可能保留常规窗口状态、权限或诊断记录。

### TidyMeter 会查找全盘重复文件吗？

重复检查仅限“快速检查”中的“下载”顶层。工具只对大小相同、至少 1 MB 的本地普通文件比对 SHA-256，跳过 DMG、硬链接和云端占位文件。用 `--scan` 选择目录会统计大小，不会查重。

### 为什么目录总量比列表中的项目加起来大？

目录和大文件列表只显示实际占用至少 100 MB 的项目，目录总量还包括更小的文件。父目录已经包含子目录，同一棵目录树的各层不能重复相加。扫描按已分配的磁盘块计量，不跨卷，不跟随目录内的符号链接，每次遍历对同一硬链接文件只计一次。

### “优先检查”的总量都能释放吗？

实际释放量取决于保留的文件、APFS 共享块、快照和废纸篓等因素。“含可回收”是 macOS 估算的可用总量，已包含当前空闲容量。两者不能相加。详见 Apple 的[磁盘容量说明](https://support.apple.com/zh-sg/guide/disk-utility/dskutl1005/mac)和[时间机器本地快照说明](https://support.apple.com/zh-cn/102154)。

### 为什么有些目录显示“部分可读”？

权限限制、离线目录或扫描期间的文件变化都可能导致遗漏。打开“扫描说明”查看跳过的路径。终端和图形应用的访问权限可能不同。“检查废纸篓”只统计当前用户主目录中的废纸篓。

## 开发和构建

应用使用 Swift 和 SwiftUI 编写，翻译与权限说明位于 [Resources](Resources)。[自动构建流程](.github/workflows/build.yml) 在推送、面向 main 的拉取请求和手动触发时运行，打包后解压验证双架构签名并执行测试。运行 `./Tools/screenshots.sh` 可用[虚构数据](Tools/Preview.swift)和真实界面重新生成配图。

### 发布新版本

首次发布前，请先[配置 Apple 签名和公证凭据](docs/NOTARIZATION.md)。在 [Info.plist](Resources/Info.plist) 中更新版本号 `CFBundleShortVersionString`，递增构建号 `CFBundleVersion`，提交并推送改动。然后为该提交创建同版本的 `vX.Y.Z` 标签，在编辑器中填写发布说明并保存。

```bash
tag="v$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)"
git tag -a "$tag"
git push origin "refs/tags/$tag"
```

GitHub Actions 会核对版本、执行测试、使用 Developer ID 签名并提交 Apple 公证。公证通过后，工作流会将票据附加到应用，重新打包并通过 Gatekeeper 验证，随后将 ZIP 和 `SHA256SUMS` 发布到 GitHub Releases。缺少凭据或任一检查失败时停止发布。普通分支推送和拉取请求均不会发布版本。

## 许可证

本项目采用 [Apache License 2.0（Apache-2.0）](LICENSE)。
