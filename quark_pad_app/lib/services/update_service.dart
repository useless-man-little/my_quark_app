import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class UpdateService {
  // 改成你自己的 version.json 地址（GitHub raw 或任意静态托管）
  static const versionUrl = 'https://你的域名或raw.githubusercontent.com/xxx/version.json';

  /// 检查更新，返回远程版本信息（有更新时）或 null
  static Future<Map<String, dynamic>?> check() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final current = int.tryParse(info.buildNumber) ?? 1;

      final res = await Dio().get(versionUrl);
      final data = res.data as Map<String, dynamic>;
      final remoteBuild = data['build'] as int? ?? 0;

      if (remoteBuild > current) return data;
    } catch (e) {
      debugPrint('检查更新失败: $e');
    }
    return null;
  }

  /// 下载 APK 并打开安装
  static Future<void> downloadAndInstall(
    String apkUrl,
    ValueChanged<double> onProgress,
  ) async {
    // Android 安装权限
    if (Platform.isAndroid) {
      final status = await Permission.requestInstallPackages.request();
      if (!status.isGranted) {
        throw Exception('需要安装权限');
      }
    }

    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/quark_pad_update.apk';

    await Dio().download(
      apkUrl,
      filePath,
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress(received / total);
      },
    );

    final result = await OpenFilex.open(filePath);
    if (result.type != ResultType.done) {
      throw Exception('无法打开安装程序: ${result.message}');
    }
  }
}
