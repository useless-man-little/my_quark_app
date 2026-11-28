import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onLoggedIn;
  const LoginPage({super.key, required this.onLoggedIn});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _tryExtractCookie(),
          onUrlChange: (_) => _tryExtractCookie(),
        ),
      )
      ..loadRequest(Uri.parse('https://pan.quark.cn'));
  }

  Future<void> _tryExtractCookie() async {
    try {
      final cookie = await _controller.runJavaScriptReturningResult(
        'document.cookie',
      );
      final str = cookie.toString().replaceAll('"', '');
      if (str.contains('__pus') && str.length > 20) {
        await AuthService.instance.saveCookie(str);
        if (mounted) widget.onLoggedIn();
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('登录夸克网盘')),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
