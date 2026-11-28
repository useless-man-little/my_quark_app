import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';
import 'services/update_service.dart';
import 'widgets/update_dialog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const QuarkPadApp());
}

class QuarkPadApp extends StatelessWidget {
  const QuarkPadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '夸克网盘 Pad',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2B6CB0)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2B6CB0),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const RootPage(),
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool _checking = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // 先检查登录
    final ok = await AuthService.instance.hasValidCookie();
    if (mounted) {
      setState(() {
        _loggedIn = ok;
        _checking = false;
      });
    }

    // 再静默检查更新
    final update = await UpdateService.check();
    if (update != null && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => UpdateDialog(info: update),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _loggedIn
        ? const HomePage()
        : LoginPage(onLoggedIn: () => setState(() => _loggedIn = true));
  }
}
