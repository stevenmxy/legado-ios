# 将个人版安装到 iPhone Duo 和 iPad

两台设备使用同一个 `Legado` 工程、同一个 Apple 开发团队和同一个 Bundle ID。工程已启用自动签名。个人版默认使用 `com.stevenmxy.legado`，是否可注册由 Apple 在首次签名时确认。

## 在 Mac 上打开

建议使用 [Xcode 27.2 或更新的兼容版本](https://developer.apple.com/xcode/system-requirements/)，首次运行时按提示安装 iOS 支持组件。折痕检测需要用 iOS 27.1 或更高版本的 SDK 编译，并在 iOS 27.1 或更高版本的 Duo 上运行。构建脚本会用到 Python 3。

在终端运行以下命令。已有本仓库的本地副本时，在该目录下更新后只运行最后一行。

```sh
git clone https://github.com/stevenmxy/legado-ios.git
cd legado-ios
sh scripts/prepare-mac.sh
```

脚本检查 SDK 和工程文件，随后打开 Xcode。也可以直接双击 `Legado.xcodeproj`。第一次打开需要联网，等待 Swift Package Manager 完成依赖和二进制框架下载。若失败，在 Xcode 的 File → Packages 中重新解析软件包。

## 用开发者账号安装

1. 在 Xcode → Settings → Apple Accounts 登录自己的 Apple 账户。
2. 选中蓝色工程图标 → TARGETS → **Legado** → Signing & Capabilities。保留 Automatically manage signing，选择自己的 Team。确认 Bundle Identifier 是个人版标识。
3. 连接并解锁 iPhone Duo，按提示信任 Mac。开始配对后，在手机的「设置 → 隐私与安全性 → 开发者模式」中打开开关，重启并确认。
4. 在 Xcode 顶部选中 **Legado** 方案和这台 iPhone，按 **⌘R**。首次运行若提示注册设备，按 Xcode 指引完成。
5. 在 iPad 上重复配对和开发者模式步骤，切换运行目标后再次按 **⌘R**。两台设备都不需要单独导出 IPA。

[Apple 真机运行说明](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) · [开发者模式](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)

## 只在本机保存签名设置

用 Xcode 选择 Team 时，Xcode 可能会修改工程文件。若要保持工作区干净，可在首次打开前用下列命令代替普通启动命令，将示例值换成自己的 10 位 Team ID。Apple 账户仍要在 Xcode 登录。

```sh
sh scripts/prepare-mac.sh --team ABCDE12345
```

脚本只会新建根目录的 `Signing.local.xcconfig`，已有文件不会被覆盖。该文件已被 Git 忽略。也可直接编辑它，按需要设置以下项目。

| 项目 | 用途 |
| --- | --- |
| `DEVELOPMENT_TEAM = ABCDE12345` | 使用自己的 Team ID |
| `LEGADO_BUNDLE_ID = com.example.myreader` | 仅在首次注册时默认标识不可用的情况下，换成自己唯一的标识 |

如果已在 Xcode 里直接改了 Target 的 Team 或 Bundle ID，Target 的设置优先。更新时保持原来的 Team 和标识，先备份书库，再覆盖安装。仓库是公开的，提交前检查差异，勿上传个人签名文件、私钥、书源、阅读备份或登录凭据。

## 两台设备的首次检查

- 在安卓「阅读」导出少量常用书源 JSON，在「我的 → 书源管理 → 从文件导入」导入。也可以在「我的 → 其他设置 → 导入阅读备份」恢复安卓 ZIP。先确认能搜书、打开目录和正文。复杂脚本或登录规则可能需要调整。
- 选择一本有权下载的文字书，加入书架。在「我的 → 整书离线 → 选择要下载的书」先试 10 章，再选全书。下载完成后，在「我的 → 文件管理 → 缓存正文」选书，预览并核对正文数量，补齐缺章后生成 EPUB 或 TXT，点「存储到文件」。
- 两台设备分别在阅读页的「外观 → 文字与字体」导入自己的字体。使用翻页模式，在「外观 → 阅读布局」选择自动。检查 Duo 合起、展开、横向半折后能否接着读同一段，再测试 iPad 横屏、竖屏和缩窄窗口。滚动阅读保持单页。
- 需要同步时，在「我的 → 其他设置 → 自动备份 → 存储位置」里，两台设备选取 iCloud Drive 下同一个私人文件夹。先在第一台备份，再在第二台预览和恢复。打开同一本在线文字书确认进度同步。自定义字体和离线缓存需分别准备。

默认签名无需开通专属 iCloud 容器。可选容器名预设为 `iCloud.com.stevenmxy.legado`，尚未在 Apple 端注册。只有希望自动使用专属目录且开发团队具备权限时，才按[开发说明](DEVELOPMENT.md#icloud-drive-自动目录)和 [Apple 文档](https://developer.apple.com/documentation/xcode/configuring-icloud-services)配置。

## 可选的构建检查

在 Mac 的仓库目录执行 `sh scripts/prepare-mac.sh --check`，可在连接设备前编译一份未签名的 Release 版本，检查产物中的 Bundle ID 和设备系列。输出位于 `DerivedData/PersonalCheck`。该检查不会注册设备、签名或安装。真机签名仍需在 Xcode 验证。
