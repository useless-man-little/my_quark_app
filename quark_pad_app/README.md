# 夸克网盘 Pad 客户端

个人自用 Android Pad 客户端，支持登录、浏览文件、播放视频，并带完整在线升级功能。

## 本地打包 APK

```bash
cd quark_pad_app
flutter pub get
flutter build apk --release
```

生成路径：`build/app/outputs/flutter-apk/app-release.apk`

在 `android/app/src/main/AndroidManifest.xml` 中确保有：

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />
```

## 在线升级配置

1. 修改 `lib/services/update_service.dart` 里的 `versionUrl` 为你自己的地址。

2. 在该地址放置 `version.json`，示例：

```json
{
  "version": "1.1.0",
  "build": 2,
  "apk_url": "https://你的地址/app-release.apk",
  "changelog": "优化播放体验，修复登录问题"
}
```

3. 应用启动时会自动检查。有新版本会弹出对话框，显示更新说明和下载进度，下载完成后自动打开安装界面。

> 注意：Android 不允许静默安装，用户仍需手动确认安装。

## 功能说明

- WebView 登录夸克并提取 Cookie
- Pad 横屏双栏文件浏览
- 视频直链播放
- 启动时自动检查更新 + 带进度下载安装
cd /workspaces/my_quark_app/quark_pad_app
flutter build apk --release