import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dream_catcher/features/post/data/post_repository.dart';
import 'package:dream_catcher/features/post/data/model/post.dart';
import 'package:dream_catcher/features/post/data/model/post_comment.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  // Load env variables
  await dotenv.load(fileName: ".env");

  // Initialize Supabase
  setUpAll(() async {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL'] ?? '',
      anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    );
  });

  final postRepo = PostRepository();
  String? testPostId;
  const testUserId = 'YOUR_TEST_USER_ID'; // Put a valid Supabase user ID here

  group('PostRepository Tests', () {
    test('Create a Post', () async {
      final post = await postRepo.createPost(
        userId: testUserId,
        content: 'This is a test post',
        mediaUrl: null,
      );

      expect(post, isA<Post>());
      expect(post.content, 'This is a test post');
      testPostId = post.id; // Save for later tests
    });

    test('Like a Post', () async {
      expect(testPostId, isNotNull);
      await postRepo.likePost(postId: testPostId!, userId: testUserId);
    });

    test('Share a Post', () async {
      expect(testPostId, isNotNull);
      await postRepo.sharePost(postId: testPostId!);
    });

    test('Comment on a Post', () async {
      expect(testPostId, isNotNull);
      await postRepo.commentPost(
        postId: testPostId!,
        userId: testUserId,
        content: 'This is a test comment',
      );
    });

    test('Fetch Comments for a Post', () async {
      expect(testPostId, isNotNull);
      final comments = await postRepo.fetchCommentsForPost(testPostId!);
      expect(comments, isA<List<PostComment>>());
      expect(comments.first.content, 'This is a test comment');
    });

    test('Fetch Posts', () async {
      final posts = await postRepo.fetchPosts(limit: 5);
      expect(posts, isA<List<Post>>());
      expect(posts.isNotEmpty, true);
    });

    test('Fetch Trending Posts', () async {
      final trendingPosts = await postRepo.fetchTrendingPosts(limit: 5);
      expect(trendingPosts, isA<List<Post>>());
      expect(trendingPosts.isNotEmpty, true);
    });
  });
}
