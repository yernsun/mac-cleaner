# TidyMeter · Mac 清理助手

[English](README.md) · [简体中文](README.zh-CN.md) · **繁體中文** · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md)

[下載最新穩定版（ZIP）](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) · [版本說明](https://github.com/yernsun/mac-cleaner/releases/latest) · [命令列](#命令列與-json) · [常見問題](#常見問題)

**TidyMeter Mac Cleaner 是一款免費開源的 Mac 磁碟空間分析工具，能幫你找出最佔空間的檔案和資料夾。** 開啟 App 即可檢查常用快取、未掛載的 DMG 和「下載項目」中的重複檔案。你也可以單獨掃描專案資料夾，依磁碟用量從大到小查看結果，再到 Finder 確認檔案用途。

**原始碼公開 · 無廣告 · 無遙測 · 無常駐背景服務**

掃描在你的 Mac 上執行，無須註冊。TidyMeter 以唯讀方式檢查檔案，不會刪除或移動檔案、清空垃圾桶或上傳結果。你可以[檢閱原始碼](Sources)、[查看建置流程](.github/workflows/build.yml)，也可以自行編譯。

![TidyMeter 繁體中文介面，依磁碟用量列出檢查結果，並顯示可用空間和優先檢查項目](docs/images/tidymeter-mac-cleaner-zh-Hant.png)

*截圖使用虛構的範例資料。圖中的用量無法用來預測實際可釋出的空間。*

## TidyMeter 在 Mac 上做了什麼？

| 功能 | 可以自行查證的細節 |
| --- | --- |
| 原始碼公開 | [建置指令稿](build.sh)使用 macOS SDK 編譯 [Swift 原始碼](Sources)，不會安裝第三方套件或廣告 SDK。 |
| 本機分析 | [資料夾掃描工具](Sources/TreeWalk.swift)讀取檔案系統的中繼資料。[下載項目檢查工具](Sources/Downloads.swift)讀取大小相同的候選檔案以比對雜湊值，並執行系統指令 `/usr/bin/hdiutil info -plist` 辨識已掛載的映像檔。 |
| 無廣告、無遙測 | App 不含廣告、使用情形追蹤、帳號系統、遠端指令接收或自動更新功能。可查看[程式進入點](Sources/main.swift)和 [Finder 操作](Sources/App.swift)。 |
| 不儲存掃描紀錄 | 掃描結果和工具列中的語言選擇只會保存在本次執行的記憶體中。[命令列工具](Sources/CLI.swift)預設將結果輸出到終端機。 |
| 無常駐背景服務 | 不會安裝登入項目、具有特殊權限的輔助程式、啟動代理程式或背景常駐程式。按 ⌘Q 即可結束 App。 |

## 安裝

支援 **macOS 13 Ventura 或以上版本**，同一個 Universal 2 版本適用於配備 Apple 晶片或 Intel 處理器的 Mac。介面預設跟隨系統語言。掃描完成後，可從工具列的地球圖示切換繁體中文、簡體中文、英文、日文、德文、法文、西班牙文和葡萄牙文，無須重新掃描。

### 下載 Mac 版

1. [直接下載最新穩定版 TidyMeter（ZIP）](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip)，無須登入 GitHub。
2. 若要驗證壓縮檔，請從[同一版本的發行頁面](https://github.com/yernsun/mac-cleaner/releases/latest)下載 [SHA256SUMS](https://github.com/yernsun/mac-cleaner/releases/latest/download/SHA256SUMS)，將兩個檔案放在同一個資料夾，並在該資料夾中執行 `shasum -a 256 -c SHA256SUMS`。
3. 解壓縮後，將 `TidyMeter Mac Cleaner.app` 拖入「應用程式」檔案夾。

`v1.2.0` 和使用預設設定在本機建置的版本均採用臨時簽章（ad hoc），未經 Apple 公證。macOS 可能會阻止你開啟下載的 App。維護者完成 Apple 憑證設定後，後續發行版本會使用 Developer ID 憑證簽署，並送交 Apple 公證。下載前請查看[該版本的發行說明](https://github.com/yernsun/mac-cleaner/releases)，確認是否已通過公證。你也可以在自己的 Mac 上從原始碼建置。

### 從原始碼建置

在已安裝 Xcode 和 Swift 編譯器的 Mac 上執行下列指令。

```bash
git clone https://github.com/yernsun/mac-cleaner.git
cd mac-cleaner
./build.sh
./test.sh "dist/TidyMeter Mac Cleaner.app"
open "dist/TidyMeter Mac Cleaner.app"
```

## 如何找出 Mac 上的大型檔案和重複檔案？

| 想檢查的項目 | 在 App 中的操作方式 |
| --- | --- |
| 瀏覽器和開發工具快取 | 按 ⌘R 執行「快速檢查」，在「可重建快取」中查看 Chrome、npm、pip、Xcode 等項目。優先使用各 App 內建的清理功能。 |
| 下載的安裝程式 | 開啟「未掛載映像檔」，檢查「下載項目」最上層的 DMG 檔案。映像檔可能存有其他地方沒有的資料，請先確認用途。 |
| 重複下載的檔案 | 開啟「重複檔案」。每組會排除一份建議保留的檔案，按一下連結即可在 Finder 中查看。 |
| 專案資料夾中的大型檔案 | 按 ⌘O 選擇資料夾，或按一下「掃描個人專屬檔案夾」。從「資料夾用量」逐層查看，切換至「大型檔案」即可查看整個掃描範圍。 |
| 虛擬磁碟、模型和備份 | 開啟「仔細檢查」。這些項目可能包含僅存於本機的資料，不計入「優先檢查」的總量。 |

例如，想找出某個專案在建置後變大的原因，可以按 ⌘O 選擇專案根目錄，在「資料夾用量」中開啟最佔空間的子資料夾。按一下結果右側的放大鏡，在 Finder 中核對檔案。自行封存或移除檔案後，按一下「重新掃描」即可查看用量變化。

## 如何在 Mac 上找出重複下載的檔案？

按 ⌘R 執行快速檢查，再開啟「重複檔案」。TidyMeter 會先找出大小相同的檔案，再比對 SHA-256 雜湊值。每組會留出一份建議保留的檔案，按一下藍色連結即可在 Finder 中定位。套用篩選條件後，「在 Finder 中選取」只會選取目前清單顯示的多餘副本。

![深色模式下的 TidyMeter 重複檔案清單，顯示範例下載項目、建議保留的檔案和檔案大小](docs/images/tidymeter-duplicate-finder-zh-Hant.png)

## 命令列與 JSON

App 內建命令列工具。在本機建置後，從原始碼儲存庫的根目錄執行以下範例。

```bash
tidymeter="./dist/TidyMeter Mac Cleaner.app/Contents/MacOS/TidyMeter"

# 以繁體中文查看快速檢查結果
"$tidymeter" --quick --lang zh-Hant

# 列出「文件」中最佔空間的資料夾和檔案
"$tidymeter" --scan "$HOME/Documents"

# 將「下載項目」的用量分析儲存為 JSON
"$tidymeter" --scan "$HOME/Downloads" --json > downloads.json
```

兩種掃描都支援 `--lang system|en|zh-Hans|zh-Hant|ja|de|fr|es|pt` 和 `--json`。快速檢查的 JSON 在 `items` 下使用固定的分組鍵名 `cache`、`image`、`duplicate`、`review`。切換語言不會改變鍵名。

`--scan` 的文字輸出依用量排序，資料夾和檔案各列出前 25 項。JSON 會傳回所有達到顯示門檻的項目，大小以位元組為單位。報告可能包含完整路徑與檔名，分享前請先檢查是否含有私人資訊。

## 常見問題

### TidyMeter 是免費的 Mac 清理工具嗎？

是。使用 App 無須註冊或訂閱，原始碼依 Apache 2.0 授權條款公開。TidyMeter 幫你找出檔案並評估用量，是否刪除由你在 Finder 或相關 App 中決定。

### 如何檢查是否有後門或隱藏的網路活動？

請檢閱對應版本的[程式碼](Sources)與[建置流程](.github/workflows/build.yml)。目前的 App 未內建網路用戶端，也沒有下載及執行遠端程式碼的機制。若要確認 ZIP 是否完整，請使用 [GitHub Releases](https://github.com/yernsun/mac-cleaner/releases/latest) 上同一版本的 `SHA256SUMS` 檔案，執行 `shasum -a 256 -c SHA256SUMS`。這項檢查只會驗證該 ZIP 的雜湊值。你也可以直接從檢閱過的原始碼編譯。

### 移除 App 後會留下什麼？

結束 App 後，將 `TidyMeter Mac Cleaner.app` 移到垃圾桶即可。沒有需要另外移除的背景服務或掃描資料庫。下載的 ZIP 和自行儲存的報告可另行處理。macOS 仍可能保留一般的視窗狀態、權限或診斷紀錄。

### TidyMeter 會搜尋整顆磁碟上的重複檔案嗎？

重複檔案檢查僅限於「快速檢查」中的「下載項目」最上層。工具只會對大小相同且至少 1 MB 的本機一般檔案比對 SHA-256，略過 DMG、硬連結和僅存於雲端的檔案。使用 `--scan` 選擇資料夾只會統計大小，不會比對重複檔案。

### 為什麼資料夾總用量比清單中的項目加起來還大？

資料夾和大型檔案清單只顯示實際佔用至少 100 MB 的項目，總用量也包含較小的檔案。上層資料夾已包含子資料夾，因此請勿跨層加總。掃描按磁碟實際配置的區塊計算，不跨越卷宗，也不跟隨資料夾中的符號連結。同一次掃描中，硬連結指向的同一份檔案只會計算一次。

### 「優先檢查」的總量都能釋出嗎？

實際釋出的空間取決於保留的檔案、APFS 共享區塊、快照和垃圾桶等因素。「含可清除空間」是 macOS 預估的可用總量，已包含目前的可用空間，兩者不能相加。詳見 Apple 的[磁碟容量說明](https://support.apple.com/zh-tw/guide/disk-utility/dskutl1005/mac)和[時光機本機快照說明](https://support.apple.com/zh-tw/102154)。

### 為什麼部分資料夾顯示「部分可讀」？

權限限制、離線資料夾或掃描期間的檔案變更都可能造成遺漏。開啟「掃描說明」即可查看略過的路徑。終端機和圖形介面的存取權限可能不同。「檢查垃圾桶」只統計目前使用者個人專屬檔案夾中的垃圾桶。

## 開發與建置

TidyMeter 使用 Swift 和 SwiftUI 開發，翻譯與權限說明位於 [Resources](Resources)。[自動建置流程](.github/workflows/build.yml)會在推送程式碼、提出合併至 `main` 的 Pull Request 或手動觸發時執行。封裝後會解壓縮、驗證兩種架構的簽章並執行測試。推送與 `Resources/Info.plist` 版本號相符的 `vX.Y.Z` 標籤時，系統會自動建置、測試並發佈至 GitHub Releases。維護者必須先[設定 Apple 簽署與公證憑證](docs/NOTARIZATION.md)，再推送標籤。若簽署或公證失敗，系統會停止發佈該標籤對應的版本。

執行 `./Tools/screenshots.sh` 即可使用[虛構的範例資料](Tools/Preview.swift)和實際介面重新產生截圖。

## 授權條款

本專案採用 [Apache License 2.0（Apache-2.0）](LICENSE)。
