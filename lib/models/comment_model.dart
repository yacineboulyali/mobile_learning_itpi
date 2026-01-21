import 'user_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class Comment {
  final String id;
  final String content;
  final String userId;
  final String? questionId;
  final String? answerId;
  final DateTime datePublication;

  final UserModel? author;

  const Comment({
    required this.id,
    required this.content,
    required this.userId,
    this.questionId,
    this.answerId,
    required this.datePublication,
    this.author,
  });

  String get timeAgo {
    timeago.setLocaleMessages('fr', timeago.FrMessages());
    return timeago.format(datePublication, locale: 'fr');
  }

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'].toString(),
      content: json['contenu'] as String,
      userId: json['utilisateur_id'] as String,
      questionId: json['question_id']?.toString(),
      answerId: json['reponse_id']?.toString(),
      datePublication: DateTime.parse(json['date_publication'] as String),
      author: json['utilisateur'] != null
          ? UserModel.fromJson(json['utilisateur'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contenu': content,
      'utilisateur_id': userId,
      'question_id': questionId,
      'reponse_id': answerId,
      'date_publication': datePublication.toIso8601String(),
    };
  }
}
