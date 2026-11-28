import 'package:material_ui/material_ui.dart';
import 'package:nusa_info/screens/home_screen.dart';
import 'package:nusa_info/services/post_service.dart';

void main() {
  runApp(NusaInfoApp(postService: PostService()));
}

class NusaInfoApp extends StatelessWidget {
  const NusaInfoApp({
    super.key,
    required this.postService,
  });

  final PostService postService;

  @override
  Widget build(BuildContext context) {
    const Color primaryTeal = Color(0xFF00796B);
    const Color surfaceOffWhite = Color(0xFFF3F7F6);
    const Color cardSurface = Color(0xFFFAFDFC);
    const Color darkSlate = Color(0xFF162624);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NusaInfo - Portal Pengumuman Kampus',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryTeal,
          brightness: Brightness.light,
          surface: cardSurface,
          onSurface: darkSlate,
        ),
        scaffoldBackgroundColor: surfaceOffWhite,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryTeal,
          foregroundColor: Color(0xFFF7FBFA),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: cardSurface,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryTeal,
            foregroundColor: const Color(0xFFF7FBFA),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primaryTeal,
          foregroundColor: Color(0xFFF7FBFA),
        ),
      ),
      home: HomeScreen(postService: postService),
    );
  }
}
