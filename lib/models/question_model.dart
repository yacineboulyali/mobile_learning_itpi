import 'user_model.dart';
import 'subject_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class Question {
  final int id;
  final String? title; // SQL: titre
  final String description; // SQL: description_texte
  final DateTime datePublication;
  final bool isResolved; // SQL: est_resolue
  final int answersCount; // SQL: nb_reponses_calc
  final int likesCount; // Count of likes from reaction table
  final bool isLikedByCurrentUser; // Whether current user liked this

  // Relations
  final String userId;
  final int matiereId;
  final UserModel? author; // Loaded via join
  final Subject? subject; // Loaded via join

  const Question({
    required this.id,
    this.title,
    required this.description,
    required this.datePublication,
    this.isResolved = false,
    this.answersCount = 0,
    this.likesCount = 0,
    this.isLikedByCurrentUser = false,
    required this.userId,
    required this.matiereId,
    this.author,
    this.subject,
  });

  // Helper getters for UI compatibility
  String get timeAgo => timeago.format(datePublication, locale: 'fr');
  String get subjectName => subject?.name ?? 'Matière inconnue';
  int get views => 0; // Not in DB yet
  int get likes => likesCount; // Use the actual count
  bool get isLiked => isLikedByCurrentUser; // Use the actual status

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int,
      title: json['titre'] as String?,
      description: json['description_texte'] as String,
      datePublication: DateTime.parse(json['date_publication'] as String),
      isResolved: json['est_resolue'] as bool? ?? false,
      answersCount: json['nb_reponses_calc'] as int? ?? 0,
      likesCount: json['likes_count'] as int? ?? 0,
      isLikedByCurrentUser: json['is_liked_by_current_user'] as bool? ?? false,
      userId: json['utilisateur_id'] as String,
      matiereId: json['matiere_id'] as int,
      author: json['utilisateur'] != null
          ? UserModel.fromJson(json['utilisateur'])
          : null,
      subject: json['matiere'] != null
          ? Subject.fromJson(json['matiere'])
          : null,
    );
  }

  // Creating a copyWith for optimistic updates if needed
  Question copyWith({
    String? title,
    String? description,
    bool? isResolved,
    int? answersCount,
    int? likesCount,
    bool? isLikedByCurrentUser,
  }) {
    return Question(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      datePublication: datePublication,
      isResolved: isResolved ?? this.isResolved,
      answersCount: answersCount ?? this.answersCount,
      likesCount: likesCount ?? this.likesCount,
      isLikedByCurrentUser: isLikedByCurrentUser ?? this.isLikedByCurrentUser,
      userId: userId,
      matiereId: matiereId,
      author: author,
      subject: subject,
    );
  }
}
