class Post {
  final String id;
  final String userId;
  final String? content;
  final String? mediaUrl;
  final int likeCount;
  final int shareCount;
  final int commentCount;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.userId,
    this.content,
    this.mediaUrl,
    this.likeCount = 0,
    this.shareCount = 0,
    this.commentCount = 0,
    required this.createdAt,
  });

  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id'],
      userId: map['user_id'],
      content: map['content'],
      mediaUrl: map['media_url'],
      likeCount: map['like_count'] ?? 0,
      shareCount: map['share_count'] ?? 0,
      commentCount: map['comment_count'] ?? 0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'content': content,
      'media_url': mediaUrl,
      'like_count': likeCount,
      'share_count': shareCount,
      'comment_count': commentCount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
