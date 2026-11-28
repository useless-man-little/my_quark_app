import 'package:flutter/material.dart';
import '../services/quark_api.dart';
import '../services/auth_service.dart';
import 'player_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> _files = [];
  String _currentFid = '0';
  final List<String> _path = ['根目录'];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? fid}) async {
    setState(() => _loading = true);
    try {
      final list = await QuarkApi.instance.listFiles(pdirFid: fid ?? _currentFid);
      if (mounted) {
        setState(() {
          _files = list;
          if (fid != null) _currentFid = fid;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载失败：$e')),
        );
      }
    }
  }

  void _openFolder(Map item) {
    final fid = item['fid']?.toString() ?? '0';
    final name = item['file_name']?.toString() ?? '文件夹';
    setState(() => _path.add(name));
    _load(fid: fid);
  }

  void _goBack() {
    if (_path.length > 1) {
      setState(() => _path.removeLast());
      // 简化：回根目录。完整实现需要维护 fid 栈
      _currentFid = '0';
      _load();
    }
  }

  bool _isVideo(Map item) {
    final name = (item['file_name'] ?? '').toString().toLowerCase();
    return name.endsWith('.mp4') ||
        name.endsWith('.mkv') ||
        name.endsWith('.mov') ||
        name.endsWith('.avi') ||
        name.endsWith('.ts');
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 800;

    return Scaffold(
      appBar: AppBar(
        title: Text(_path.last),
        leading: _path.length > 1
            ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: _goBack)
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _load(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.instance.logout();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const Placeholder()), // 实际应回登录
                );
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : isWide
              ? Row(
                  children: [
                    SizedBox(
                      width: 260,
                      child: _buildSidebar(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: _buildFileGrid()),
                  ],
                )
              : _buildFileGrid(),
    );
  }

  Widget _buildSidebar() {
    return ListView(
      children: [
        const ListTile(title: Text('我的文件'), leading: Icon(Icons.folder)),
        // 可扩展更多分类
      ],
    );
  }

  Widget _buildFileGrid() {
    if (_files.isEmpty) {
      return const Center(child: Text('空文件夹'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _files.length,
      itemBuilder: (context, index) {
        final item = _files[index] as Map;
        final isDir = item['file_type'] == 0 || item['dir'] == true;
        final name = item['file_name']?.toString() ?? '未命名';
        return Card(
          child: InkWell(
            onTap: () async {
              if (isDir) {
                _openFolder(item);
              } else if (_isVideo(item)) {
                final fid = item['fid']?.toString() ?? '';
                final url = await QuarkApi.instance.getDownloadUrl(fid);
                if (url != null && mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlayerPage(url: url, title: name),
                    ),
                  );
                }
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isDir
                        ? Icons.folder
                        : _isVideo(item)
                            ? Icons.play_circle_outline
                            : Icons.insert_drive_file,
                    size: 48,
                    color: isDir ? Colors.amber : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
