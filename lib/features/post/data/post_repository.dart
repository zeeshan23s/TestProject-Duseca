import 'package:dream_catcher/features/post/data/model/post.dart';
import 'package:dream_catcher/features/post/data/model/post_comment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PostRepository {
  final SupabaseClient supabase = Supabase.instance.client;

  // Create post
  Future<Post> createPost({
    required String userId,
    String? content,
    String? mediaUrl,
  }) async {
    final res = await supabase
        .from('posts')
        .insert({'user_id': userId, 'content': content, 'media_url': mediaUrl})
        .select()
        .single();

    return Post.fromMap(res);
  }

  // Like a post
  Future<void> likePost({
    required String postId,
    required String userId,
  }) async {
    await supabase.from('post_likes').insert({
      'post_id': postId,
      'user_id': userId,
    });

    await supabase.rpc('increment_post_like_count', params: {'p_id': postId});
  }

  // Share a post (just increment count)
  Future<void> sharePost({required String postId}) async {
    await supabase.rpc('increment_post_share_count', params: {'p_id': postId});
  }

  // Comment on post
  Future<void> commentPost({
    required String postId,
    required String userId,
    required String content,
  }) async {
    await supabase.from('post_comments').insert({
      'post_id': postId,
      'user_id': userId,
      'content': content,
    });

    await supabase.rpc(
      'increment_post_comment_count',
      params: {'p_id': postId},
    );
  }

  // Fetch comments for a post
  Future<List<PostComment>> fetchCommentsForPost(
    String postId, {
    int limit = 20,
    int page = 0,
  }) async {
    final start = page * limit;
    final end = start + limit - 1;

    final res = await supabase
        .from('post_comments')
        .select()
        .eq('post_id', postId)
        .order(
          'created_at',
          ascending: true,
        ) // oldest first, or false for newest first
        .range(start, end);

    return (res as List)
        .map((e) => PostComment.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Post>> fetchPosts({int limit = 10, int page = 0}) async {
    final start = page * limit;
    final end = start + limit - 1;

    final postsData = await supabase
        .from('posts')
        .select()
        .order('created_at', ascending: false)
        .range(start, end); // fetch specific range

    return (postsData as List)
        .map((e) => Post.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Post>> fetchTrendingPosts({int limit = 10, int page = 0}) async {
    final start = page * limit;
    final end = start + limit - 1;

    final res = await supabase
        .from('posts')
        .select()
        .range(start, end); // fetch specific range

    final posts = (res as List)
        .map((e) => Post.fromMap(e as Map<String, dynamic>))
        .toList();

    // Sort by weighted interactions: likes*2 + shares*3 + comments*1
    posts.sort((a, b) {
      final aScore = (a.likeCount * 2) + (a.shareCount * 3) + (a.commentCount);
      final bScore = (b.likeCount * 2) + (b.shareCount * 3) + (b.commentCount);
      return bScore.compareTo(aScore); // descending
    });

    return posts.take(limit).toList();
  }
}
