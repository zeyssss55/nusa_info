import 'package:material_ui/material_ui.dart';
import 'package:nusa_info/models/post.dart';
import 'package:nusa_info/screens/add_post_screen.dart';
import 'package:nusa_info/screens/detail_screen.dart';
import 'package:nusa_info/services/post_service.dart';

/// Halaman utama NusaInfo: daftar pengumuman dari GET /posts dengan
/// FutureBuilder, ListView.builder, RefreshIndicator, skeleton loading, dan error handling.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.postService,
  });

  final PostService postService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Post>> _postsFuture;
  final List<Post> _createdPosts = [];

  @override
  void initState() {
    super.initState();
    // Panggil Future di initState(), bukan di dalam build()
    _postsFuture = widget.postService.fetchPosts();
  }

  Future<void> _refreshPosts() async {
    final Future<List<Post>> refreshed = widget.postService.fetchPosts();
    setState(() {
      _postsFuture = refreshed;
    });
    await refreshed;
  }

  void _retryFetch() {
    setState(() {
      _postsFuture = widget.postService.fetchPosts();
    });
  }

  Future<void> _openAddPost() async {
    final Post? newPost = await Navigator.of(context).push<Post>(
      MaterialPageRoute<Post>(
        builder: (_) => AddPostScreen(postService: widget.postService),
      ),
    );

    if (newPost != null && mounted) {
      setState(() {
        _createdPosts.insert(0, newPost);
      });
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pengumuman "${newPost.title}" berhasil dibuat (ID #${newPost.id})!',
          ),
          backgroundColor: const Color(0xFF00796B),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildSkeletonList(ColorScheme colorScheme) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 12,
                width: 90,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 15,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 12,
                width: 240,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(ColorScheme colorScheme, TextTheme textTheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE11D48).withValues(alpha: 0.12),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 44,
                    color: Color(0xFFE11D48),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Koneksi Internet Bermasalah',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Gagal mengambil daftar pengumuman dari server. Pastikan internet Anda aktif lalu tekan tombol di bawah.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  key: const Key('retry_button'),
                  onPressed: _retryFetch,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NusaInfo',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Portal Pengumuman & Informasi Kampus',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('refresh_appbar_button'),
            tooltip: 'Muat Ulang Pengumuman',
            onPressed: _retryFetch,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('fab_add_post'),
        onPressed: _openAddPost,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Buat Pengumuman',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: FutureBuilder<List<Post>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildSkeletonList(colorScheme);
          }

          if (snapshot.hasError) {
            return _buildErrorState(colorScheme, textTheme);
          }

          final List<Post> remotePosts = snapshot.data ?? [];
          final List<Post> allPosts = [..._createdPosts, ...remotePosts];

          if (allPosts.isEmpty) {
            return const Center(
              child: Text('Belum ada pengumuman yang tersedia.'),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshPosts,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
              itemCount: allPosts.length,
              itemBuilder: (context, index) {
                final Post post = allPosts[index];
                final bool isNewLocal = index < _createdPosts.length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: Key('post_card_${post.id}_$index'),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DetailScreen(
                              post: post,
                              postService: widget.postService,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (isNewLocal
                                            ? const Color(0xFFD97706)
                                            : colorScheme.primary)
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isNewLocal
                                        ? 'BARU • #${post.id}'
                                        : 'INFO #${post.id}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: isNewLocal
                                          ? const Color(0xFFB45309)
                                          : colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              post.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              post.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
