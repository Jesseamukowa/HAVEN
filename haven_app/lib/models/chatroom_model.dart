// Removed Cloud Firestore dependency; dates serialized as ISO strings.

class ChatroomPost {
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorProfileImage;
  final String content;
  final DateTime createdAt;
  final List<String> likes;
  final int commentCount;
  final List<String> tags;
  final bool isAnonymous;
  final String? imageUrl;

  ChatroomPost({
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorProfileImage,
    required this.content,
    required this.createdAt,
    this.likes = const [],
    this.commentCount = 0,
    this.tags = const [],
    this.isAnonymous = false,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'authorProfileImage': authorProfileImage,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
      'commentCount': commentCount,
      'tags': tags,
      'isAnonymous': isAnonymous,
      'imageUrl': imageUrl,
    };
  }

  factory ChatroomPost.fromMap(Map<String, dynamic> map) {
    return ChatroomPost(
      postId: map['postId'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorProfileImage: map['authorProfileImage'],
      content: map['content'] ?? '',
      createdAt: map['createdAt'] is String
          ? DateTime.parse(map['createdAt'])
          : DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      likes: List<String>.from(map['likes'] ?? []),
      commentCount: map['commentCount'] ?? 0,
      tags: List<String>.from(map['tags'] ?? []),
      isAnonymous: map['isAnonymous'] ?? false,
      imageUrl: map['imageUrl'],
    );
  }

  ChatroomPost copyWith({
    String? postId,
    String? authorId,
    String? authorName,
    String? authorProfileImage,
    String? content,
    DateTime? createdAt,
    List<String>? likes,
    int? commentCount,
    List<String>? tags,
    bool? isAnonymous,
    String? imageUrl,
  }) {
    return ChatroomPost(
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorProfileImage: authorProfileImage ?? this.authorProfileImage,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      commentCount: commentCount ?? this.commentCount,
      tags: tags ?? this.tags,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

class ChatroomComment {
  final String commentId;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorProfileImage;
  final String content;
  final DateTime createdAt;
  final bool isAnonymous;

  ChatroomComment({
    required this.commentId,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorProfileImage,
    required this.content,
    required this.createdAt,
    this.isAnonymous = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'commentId': commentId,
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'authorProfileImage': authorProfileImage,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'isAnonymous': isAnonymous,
    };
  }

  factory ChatroomComment.fromMap(Map<String, dynamic> map) {
    return ChatroomComment(
      commentId: map['commentId'] ?? '',
      postId: map['postId'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorProfileImage: map['authorProfileImage'],
      content: map['content'] ?? '',
      createdAt: map['createdAt'] is String
          ? DateTime.parse(map['createdAt'])
          : DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isAnonymous: map['isAnonymous'] ?? false,
    );
  }
}
