import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusa_info/main.dart';
import 'package:nusa_info/services/post_service.dart';

void main() {
  testWidgets(
      'NusaInfo: memuat daftar pengumuman, membuka detail komentar, dan membuat pengumuman baru',
      (WidgetTester tester) async {
    final MockClient mockClient = MockClient((http.Request request) async {
      if (request.method == 'GET' && request.url.path == '/posts') {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'userId': 1,
              'title': 'Jadwal Pengisian KRS Semester Ganjil',
              'body': 'Pengisian KRS dibuka mulai Senin pukul 08:00 WIB.',
            },
          ]),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path == '/posts/1/comments') {
        return http.Response(
          jsonEncode([
            {
              'id': 10,
              'postId': 1,
              'name': 'Ratu Fawwaz',
              'email': 'ratu.fawwaz@nusaputra.ac.id',
              'body': 'Terima kasih atas informasinya, sangat membantu!',
            },
          ]),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path == '/posts') {
        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'id': 101,
            'userId': body['userId'],
            'title': body['title'],
            'body': body['body'],
          }),
          201,
        );
      }
      return http.Response('Not Found', 404);
    });

    await tester.pumpWidget(
      NusaInfoApp(postService: PostService(client: mockClient)),
    );
    await tester.pumpAndSettle();

    // 1. Cek Home Screen menampilkan data dari GET /posts
    expect(find.text('NusaInfo'), findsOneWidget);
    expect(find.text('Jadwal Pengisian KRS Semester Ganjil'), findsOneWidget);

    // 2. Buka Detail Screen & cek komentar dari GET /posts/1/comments
    await tester.tap(find.byKey(const Key('post_card_1_0')));
    await tester.pumpAndSettle();
    expect(find.text('Detail Pengumuman'), findsOneWidget);
    expect(find.text('Ratu Fawwaz'), findsOneWidget);

    // Kembali ke Home Screen
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 3. Buka Add Post Screen, isi form, kirim POST /posts -> cek SnackBar di Home Screen
    await tester.tap(find.byKey(const Key('fab_add_post')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('post_title_field')),
      'Pengumuman Seminar AI Kampus',
    );
    await tester.enterText(
      find.byKey(const Key('post_body_field')),
      'Seminar AI dilaksanakan di Auditorium Lt. 3 hari Sabtu.',
    );
    await tester.tap(find.byKey(const Key('submit_post_button')));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Pengumuman Seminar AI Kampus'), findsOneWidget);
  });

  testWidgets('NusaInfo: menampilkan pesan error dan tombol Coba Lagi saat gagal',
      (WidgetTester tester) async {
    final MockClient offlineClient = MockClient((_) async {
      return http.Response('Server Error', 503);
    });

    await tester.pumpWidget(
      NusaInfoApp(postService: PostService(client: offlineClient)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Koneksi Internet Bermasalah'), findsOneWidget);
    expect(find.byKey(const Key('retry_button')), findsOneWidget);
  });
}
