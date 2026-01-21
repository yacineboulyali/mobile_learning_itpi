import 'user_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class Answer {
  final int id; // bigint
  final String content; // SQL: texte
  final DateTime datePublication;
  final bool isValidated; // SQL: est_validee
  final int usefulCount; // SQL: nb_likes_calc

  final int questionId;
  final String userId;
  final UserModel? author; // Loaded via join

  const Answer({
    required this.id,
    required this.content,
    required this.datePublication,
    this.isValidated = false,
    this.usefulCount = 0,
    required this.questionId,
    required this.userId,
    this.author,
  });

  String get timeAgo => timeago.format(datePublication, locale: 'fr');

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      id: json['id'] as int,
      content: json['texte'] as String,
      datePublication: DateTime.parse(json['date_publication'] as String),
      isValidated: json['est_validee'] as bool? ?? false,
      usefulCount: json['nb_likes_calc'] as int? ?? 0,
      questionId: json['question_id'] as int,
      userId: json['utilisateur_id'] as String,
      author: json['utilisateur'] != null
          ? UserModel.fromJson(json['utilisateur'])
          : null,
    );
  }
}
