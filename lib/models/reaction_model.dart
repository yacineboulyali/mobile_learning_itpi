import 'user_model.dart';

class Reaction {
  final String id;
  final String userId;
  final String? questionId;
  final String? answerId;
  final String? commentId;
  final String type; // e.g. "LIKE"
  final DateTime createdAt;

  // Optional: Author details if needed for display (e.g. "Liked by ...")
  final UserModel? user;

  const Reaction({
    required this.id,
    required this.userId,
    this.questionId,
    this.answerId,
    this.commentId,
    required this.type,
    required this.createdAt,
    this.user,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) {
    return Reaction(
      id: json['id'].toString(),
      userId: json['utilisateur_id'] as String,
      questionId: json['question_id']?.toString(),
      answerId: json['reponse_id']?.toString(),
      commentId: json['commentaire_id']?.toString(),
      type: json['type'] as String? ?? 'LIKE',
      createdAt: DateTime.parse(json['created_at'] as String),
      user: json['utilisateur'] != null
          ? UserModel.fromJson(json['utilisateur'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'utilisateur_id': userId,
      'question_id': questionId,
      'reponse_id': answerId,
      'commentaire_id': commentId,
      'type': type,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
