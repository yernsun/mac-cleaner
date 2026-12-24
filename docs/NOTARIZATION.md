# Developer ID signing and Apple notarization

[简体中文](#中文配置指南) · [Workflow](../.github/workflows/build.yml) · [Signing script](../Tools/notarize.sh)

TidyMeter is distributed outside the Mac App Store as a Universal 2 app in a ZIP. **The existing v1.2.0 download and default local builds use ad hoc signing and have no Apple notarization ticket.** Use a new version and a new tag for the first notarized release.

## One-time setup for maintainers

1. Use an active [Apple Developer Program membership](https://developer.apple.com/programs/enroll/). The Account Holder should accept any outstanding agreements. The public signing certificate identifies the developer or organization. Check the displayed name before distributing the app.
2. Have the Account Holder create a [Developer ID Application certificate](https://developer.apple.com/help/account/certificates/create-developer-id-certificates/). In Keychain Access on the Mac that created the certificate request, install the certificate, then open **My Certificates**. Expand the identity to confirm its private key is present. Export that identity as a password-protected `.p12`. A standalone `.cer` lacks the private key. Record the 10-character Team ID from [Membership details](https://developer.apple.com/account/).
3. Set up [App Store Connect API access](https://developer.apple.com/help/app-store-connect/get-started/app-store-connect-api/) for the same team. The Account Holder requests access if necessary. The Account Holder or an Admin creates a dedicated **team key** under **Users and Access → Integrations → App Store Connect API → Team Keys**. Use the least privilege that allows notarization. Record the Key ID and Issuer ID and securely save the `.p8` file when Apple offers it for download. This workflow uses team-key authentication with an issuer.
4. Review the [GitHub environment](https://github.com/yernsun/mac-cleaner/settings/environments) named `apple-notarization`. The setup helper expects exactly one deployment rule, a **tag** pattern of `v*.*.*`. Keep tag creation and updates restricted to trusted maintainers. A tag filter alone does not control who may push matching tags. Review changes to the workflow and signing script before tagging.
5. Keep both files outside the repository. Sign in to [GitHub CLI](https://cli.github.com/) as a repository administrator. From the repository root on your Mac, run the [setup helper](../Tools/configure-apple.sh) with the actual paths.

```bash
./Tools/configure-apple.sh yernsun/mac-cleaner /path/to/DeveloperID.p12 /path/to/AuthKey.p8
```

The helper prompts for the Team ID, Key ID, Issuer ID and export password. It sets the following **environment secrets** using standard input to [gh secret set](https://cli.github.com/manual/gh_secret_set). Running it again replaces these six values. Never send keys or passwords in chat, issues, commits or screenshots. Base64 is an encoding, so protect encoded values just like the original files.

| Environment secret | Value |
| --- | --- |
| `APPLE_CERTIFICATE_P12_BASE64` | Base64 of the Developer ID Application identity with its private key |
| `APPLE_CERTIFICATE_PASSWORD` | Export password for that identity |
| `APPLE_TEAM_ID` | Developer team expected in the signing certificate |
| `APPLE_API_KEY_P8_BASE64` | Base64 of the App Store Connect team key |
| `APPLE_API_KEY_ID` | Key ID of that team key |
| `APPLE_API_ISSUER_ID` | Issuer ID from App Store Connect |

## Release and verification

Follow the [version and tag instructions](../README.md#publishing-a-release). The stable tag `vX.Y.Z` must match the app's `CFBundleShortVersionString`. Older tags retain their original workflow. Branch pushes, pull requests and manual builds do not access Apple credentials.

1. The read-only build job tests the ad hoc ZIP. Its artifact is for testing only.
2. The tag job verifies that ZIP, imports the identity into a temporary keychain and signs the app with Hardened Runtime and a secure timestamp. A separate step sends a ZIP of the signed app to [Apple’s notary service](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow) using `notarytool`. Only an explicit `Accepted` result allows publication.
3. The job staples the ticket to the app, recreates the ZIP, extracts it and verifies both architectures, code signature, ticket and Gatekeeper assessment. Only the release job can write to GitHub Releases. It checks the final ZIP digest and publishes the ZIP and `SHA256SUMS` together.

If credentials are missing or Apple declines a submission, the workflow stops. The prior public release remains available. After a credential correction, rerun the failed jobs for the original tag. For a code fix, use a new commit and version. If the 60-minute wait expires, Apple may still be processing the submission. Look up its ID from the submission step and use the same team key locally.

```bash
xcrun notarytool info "$SUBMISSION_ID" --key "$P8_PATH" --key-id "$KEY_ID" --issuer "$ISSUER_ID"
xcrun notarytool log "$SUBMISSION_ID" --key "$P8_PATH" --key-id "$KEY_ID" --issuer "$ISSUER_ID"
```

After downloading a notarized release and extracting it, run these commands from the folder containing the app.

```bash
app="TidyMeter Mac Cleaner.app"
codesign --verify --strict --all-architectures "$app"
xcrun stapler validate "$app"
spctl --assess --type execute --verbose=4 "$app"
```

## 中文配置指南

`v1.2.0` 仍使用临时签名，尚未公证。完成下列配置后，请为首次公证版使用新版本号和新标签。

1. 加入 [Apple Developer Program](https://developer.apple.com/programs/enroll/)，确认协议已生效。请先核对开发者或组织名称，公开分发的签名证书包含开发者身份信息。
2. 由账户持有人创建 [Developer ID Application 证书](https://developer.apple.com/help/account/certificates/create-developer-id-certificates/)。在生成证书请求的 Mac 上安装证书，在“钥匙串访问 → 我的证书”中展开该证书，确认存在对应私钥，导出包含私钥的加密 `.p12` 并设置导出密码。单独的 `.cer` 不能用于签名。从 Apple 开发者账户中记录 Team ID。
3. 在同一团队的 [App Store Connect](https://developer.apple.com/help/app-store-connect/get-started/app-store-connect-api/) 中，由账户持有人按需开通 API 访问权限，再由账户持有人或管理员通过“用户和访问 → 集成 → App Store Connect API → 团队密钥”创建专用密钥。记录 Key ID、Issuer ID，下载并妥善保存只能下载一次的 `.p8`。这套流程使用团队密钥。
4. [GitHub 环境](https://github.com/yernsun/mac-cleaner/settings/environments) `apple-notarization` 只允许匹配 `v*.*.*` 的标签。请限制可推送这些标签的人员，打标签前审查工作流和签名脚本。将两个文件保存在仓库外，使用有管理权限的账号登录 GitHub CLI。在仓库根目录执行以下命令，把路径换成自己的文件位置。

```bash
./Tools/configure-apple.sh yernsun/mac-cleaner /证书目录/DeveloperID.p12 /密钥目录/AuthKey.p8
```

按提示输入 Team ID、Key ID、Issuer ID 和导出密码。助手会写入上表列出的六项环境密钥，再次运行会替换原值。不要把证书私钥、密码或 Base64 内容发到聊天、工单或仓库中。

按[发布新版本](../README.zh-CN.md#发布新版本)更新版本后推送标签。工作流先测试，再使用 Developer ID 签名并提交公证。Apple 明确返回 `Accepted` 后，工作流才会把票据附加到应用，重新打包并验证最终 ZIP。公开下载的校验值对应附加票据后的 ZIP。

若凭据有误，修正后可在原标签的 Actions 页面重跑失败任务。等待超过 60 分钟时，Apple 可能仍在处理，可使用上方命令查询提交 ID 和日志。代码修改需要重新发布新版本。普通分支、拉取请求和手动构建均不使用 Apple 凭据。
