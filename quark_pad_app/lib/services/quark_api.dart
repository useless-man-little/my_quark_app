import 'package:dio/dio.dart';
import 'auth_service.dart';

class QuarkApi {
  QuarkApi._();
  static final instance = QuarkApi._();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://drive-pc.quark.cn',
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36',
      'Referer': 'https://pan.quark.cn/',
      'Origin': 'https://pan.quark.cn',
    },
  ));

  Future<Map<String, String>> _headers() async {
    final cookie = await AuthService.instance.getCookie() ?? '';
    return {'Cookie': cookie};
  }

  /// 获取文件列表（根目录 pdirFid = "0"）
  Future<List<dynamic>> listFiles({String pdirFid = '0', int page = 1, int size = 50}) async {
    final res = await _dio.get(
      '/1/clouddrive/file/sort',
      queryParameters: {
        'pr': 'ucpro',
        'fr': 'pc',
        'pdir_fid': pdirFid,
        '_page': page,
        '_size': size,
        '_fetch_total': 1,
        '_fetch_sub_dirs': 0,
        '_sort': 'file_type:asc,updated_at:desc',
      },
      options: Options(headers: await _headers()),
    );
    final data = res.data;
    if (data is Map && data['data'] is Map) {
      return (data['data']['list'] as List?) ?? [];
    }
    return [];
  }

  /// 获取下载/播放直链
  Future<String?> getDownloadUrl(String fid) async {
    final res = await _dio.post(
      '/1/clouddrive/file/download',
      queryParameters: {'pr': 'ucpro', 'fr': 'pc'},
      data: {'fids': [fid]},
      options: Options(headers: await _headers()),
    );
    final data = res.data;
    if (data is Map && data['data'] is List && (data['data'] as List).isNotEmpty) {
      return data['data'][0]['download_url'] as String?;
    }
    return null;
  }
}
