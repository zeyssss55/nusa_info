import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusa_info/models/post.dart';

/// Service HTTP terpusat untuk komunikasi dengan JSONPlaceholder API.
class PostService {
  PostService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  final http.Client _client;

  /// Mengambil daftar pengumuman melalui GET /posts.
  Future<List<Post>> fetchPosts() async {
    // 1. Buat alamat
    final Uri url = Uri.parse('$_baseUrl/posts');

    // 2. Kirim request
    final http.Response response = await _client
        .get(url, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    // 3. Cek status code
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat pengumuman (Kode status: ${response.statusCode}).',
      );
    }

    // 4. Ubah JSON menjadi objek
    final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil daftar komentar untuk pengumuman tertentu melalui GET /posts/{id}/comments.
  Future<List<PostComment>> fetchComments(int postId) async {
    // 1. Buat alamat
    final Uri url = Uri.parse('$_baseUrl/posts/$postId/comments');

    // 2. Kirim request
    final http.Response response = await _client
        .get(url, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    // 3. Cek status code
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat komentar (Kode status: ${response.statusCode}).',
      );
    }

    // 4. Ubah JSON menjadi objek
    final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => PostComment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Mengirim pengumuman baru melalui POST /posts menggunakan jsonEncode().
  Future<Post> createPost({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    // 1. Buat alamat
    final Uri url = Uri.parse('$_baseUrl/posts');

    final Post payload = Post(
      id: 0,
      userId: userId,
      title: title,
      body: body,
    );

    // 2. Kirim request
    final http.Response response = await _client
        .post(
          url,
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Accept': 'application/json',
          },
          body: jsonEncode(payload.toJson()),
        )
        .timeout(const Duration(seconds: 12));

    // 3. Cek status code
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(
        'Gagal mengirim pengumuman (Kode status: ${response.statusCode}).',
      );
    }

    // 4. Ubah JSON menjadi objek
    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;
    return Post.fromJson(decoded);
  }
}
