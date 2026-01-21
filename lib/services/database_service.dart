import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/question_model.dart';
import '../models/answer_model.dart';
import '../models/comment_model.dart';
// ignore: unused_import
import '../models/subject_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  final SupabaseClient _supabase = Supabase.instance.client;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  /// Helper method to enrich questions with likes data
  Future<List<Question>> _enrichQuestionsWithLikes(
    List<Map<String, dynamic>> questionsData,
    String? currentUserId,
  ) async {
    if (questionsData.isEmpty) return [];

    try {
      // Get all question IDs
      final questionIds = questionsData.map((q) => q['id'] as int).toList();

      // Fetch all reactions for these questions
      final reactions = await _supabase
          .from('reaction')
          .select('question_id, utilisateur_id, type')
          .inFilter('question_id', questionIds)
          .eq('type', 'LIKE');

      // Count likes per question and check if current user liked
      final likesMap = <int, int>{};
      final userLikesMap = <int, bool>{};

      for (var reaction in reactions) {
        final questionId = reaction['question_id'] as int;
        final userId = reaction['utilisateur_id'] as String;

        // Count likes
        likesMap[questionId] = (likesMap[questionId] ?? 0) + 1;

        // Check if current user liked
        if (currentUserId != null && userId == currentUserId) {
          userLikesMap[questionId] = true;
        }
      }

      // Enrich questions data
      final enrichedQuestions = <Question>[];
      for (var questionData in questionsData) {
        final questionId = questionData['id'] as int;
        questionData['likes_count'] = likesMap[questionId] ?? 0;
        questionData['is_liked_by_current_user'] =
            userLikesMap[questionId] ?? false;
        enrichedQuestions.add(Question.fromJson(questionData));
      }

      return enrichedQuestions;
    } catch (e) {
      debugPrint('Error enriching questions with likes: $e');
      // Return questions without likes data
      return questionsData.map((json) => Question.fromJson(json)).toList();
    }
  }

  /// Fetches questions with their authors and subjects
  Future<List<Question>> getQuestions([String? currentUserId]) async {
    try {
      final response = await _supabase
          .from('question')
          .select('*, utilisateur:utilisateur_id(*), matiere:matiere_id(*)')
          .order('date_publication', ascending: false);

      final data = response as List<dynamic>;
      final questionsData = data.map((e) => e as Map<String, dynamic>).toList();

      // Enrich with likes data
      return await _enrichQuestionsWithLikes(questionsData, currentUserId);
    } catch (e) {
      debugPrint('Error fetching questions: $e');
      return [];
    }
  }

  /// Fetches all subjects from the database
  Future<List<Subject>> getSubjects() async {
    try {
      final response = await _supabase
          .from('matiere')
          .select('*')
          .order('nom_matiere', ascending: true);

      final data = response as List<dynamic>;
      return data.map((json) => Subject.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching subjects: $e');
      return [];
    }
  }

  /// Searches questions
  Future<List<Question>> searchQuestions(
    String query, {
    String? subject,
    String? currentUserId,
  }) async {
    try {
      var queryBuilder = _supabase
          .from('question')
          .select('*, utilisateur:utilisateur_id(*), matiere:matiere_id(*)')
          .ilike('titre', '%$query%'); // Case insensitive search on title

      final response = await queryBuilder;
      final data = response as List<dynamic>;
      final questionsData = data.map((e) => e as Map<String, dynamic>).toList();

      // Enrich with likes data
      var questions = await _enrichQuestionsWithLikes(
        questionsData,
        currentUserId,
      );

      if (subject != null &&
          subject != "Tous" &&
          subject != "Tous les sujets") {
        questions = questions
            .where(
              (q) => q.subject?.name == subject || q.subject?.code == subject,
            )
            .toList();
      }

      return questions;
    } catch (e) {
      debugPrint('Error searching questions: $e');
      return [];
    }
  }

  /// Adds a new question
  Future<bool> addQuestion(
    String title,
    String description,
    String? codeMatiere,
    String userId,
  ) async {
    debugPrint('=== Starting addQuestion ===');
    debugPrint('Title: $title');
    debugPrint('Description: $description');
    debugPrint('CodeMatiere: $codeMatiere');
    debugPrint('UserId: $userId');

    int? matiereId;

    // Try to find matiere by name or code
    if (codeMatiere != null && codeMatiere.isNotEmpty) {
      try {
        // First, try to find by exact name match
        var matiereRes = await _supabase
            .from('matiere')
            .select('id')
            .eq('nom_matiere', codeMatiere)
            .maybeSingle();

        // If not found, try by code
        matiereRes ??= await _supabase
            .from('matiere')
            .select('id')
            .eq('code_matiere', codeMatiere)
            .maybeSingle();

        // If still not found, try case-insensitive search
        matiereRes ??= await _supabase
            .from('matiere')
            .select('id')
            .ilike('nom_matiere', codeMatiere)
            .limit(1)
            .maybeSingle();

        if (matiereRes != null) {
          matiereId = matiereRes['id'] as int;
          debugPrint('Found matiere with id: $matiereId for: $codeMatiere');
        } else {
          debugPrint('Matiere not found for: $codeMatiere, using default');
        }
      } catch (e) {
        debugPrint('Error finding matiere: $e');
      }
    }

    // Use default matiere if not found
    matiereId ??= 1;

    debugPrint('Inserting question with matiere_id: $matiereId');

    // This will throw an exception if it fails, which will be caught in the UI
    await _supabase.from('question').insert({
      'titre': title,
      'description_texte': description,
      'utilisateur_id': userId,
      'matiere_id': matiereId,
    });

    debugPrint('Question inserted successfully');
    return true;
  }

  Future<List<Answer>> getAnswers(int questionId) async {
    try {
      final response = await _supabase
          .from('reponse')
          .select('*, utilisateur:utilisateur_id(*)')
          .eq('question_id', questionId)
          .order('date_publication', ascending: true);

      final data = response as List<dynamic>;
      return data.map((json) => Answer.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching answers: $e');
      return [];
    }
  }

  Future<bool> addAnswer(String content, int questionId, String userId) async {
    try {
      if (content.trim().isEmpty) {
        debugPrint('Error: Answer content is empty');
        return false;
      }

      await _supabase.from('reponse').insert({
        'texte': content.trim(),
        'question_id': questionId,
        'utilisateur_id': userId,
        // date_publication uses DEFAULT NOW() in database
        // est_validee uses DEFAULT FALSE in database
      });
      return true;
    } catch (e) {
      debugPrint('Error adding answer: $e');
      return false;
    }
  }

  // --- Reactions ---

  Future<bool> toggleQuestionLike(int questionId, String userId) async {
    try {
      // Check if reaction exists
      final existing = await _supabase
          .from('reaction')
          .select()
          .eq('utilisateur_id', userId)
          .eq('question_id', questionId)
          .eq('type', 'LIKE')
          .maybeSingle();

      if (existing != null) {
        // Unlike
        await _supabase.from('reaction').delete().eq('id', existing['id']);
      } else {
        // Like
        await _supabase.from('reaction').insert({
          'utilisateur_id': userId,
          'question_id': questionId,
          'type': 'LIKE',
        });
      }
      return true;
    } catch (e) {
      debugPrint('Error toggling like: $e');
      return false;
    }
  }

  /// Mark answer as correct/validated (only for professors and question author)
  Future<bool> markAnswerAsCorrect(
    int answerId,
    int questionId,
    String userId,
    bool isValidated,
  ) async {
    try {
      // Verify user is the question author or a professor
      final question = await _supabase
          .from('question')
          .select('utilisateur_id')
          .eq('id', questionId)
          .single();

      final userProfile = await _supabase
          .from('utilisateur')
          .select('role')
          .eq('id', userId)
          .single();

      final isQuestionAuthor = question['utilisateur_id'] == userId;
      final isProfessor =
          userProfile['role'] == 'ENSEIGNANT' || userProfile['role'] == 'PROF';

      if (!isQuestionAuthor && !isProfessor) {
        debugPrint('User not authorized to mark answer as correct');
        return false;
      }

      // If marking as validated, unvalidate all other answers for this question
      if (isValidated) {
        await _supabase
            .from('reponse')
            .update({'est_validee': false})
            .eq('question_id', questionId)
            .neq('id', answerId);
      }

      // Update the answer
      await _supabase
          .from('reponse')
          .update({'est_validee': isValidated})
          .eq('id', answerId);

      debugPrint(
        'Answer $answerId marked as ${isValidated ? "correct" : "incorrect"}',
      );
      return true;
    } catch (e) {
      debugPrint('Error marking answer as correct: $e');
      return false;
    }
  }

  // Future method to get reaction counts if not joined in question

  // --- Comments ---

  Future<List<Comment>> getComments(String parentType, int parentId) async {
    // parentType: 'question' or 'reponse'
    try {
      String column = parentType == 'question' ? 'question_id' : 'reponse_id';

      final response = await _supabase
          .from('commentaire')
          .select('*, utilisateur:utilisateur_id(*)')
          .eq(column, parentId)
          .order('date_publication', ascending: true);

      final data = response as List<dynamic>;
      return data.map((json) => Comment.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching comments: $e');
      return [];
    }
  }

  Future<bool> addComment(
    String content,
    String parentType,
    int parentId,
    String userId,
  ) async {
    try {
      Map<String, dynamic> data = {
        'contenu': content,
        'utilisateur_id': userId,
      };
      if (parentType == 'question') {
        data['question_id'] = parentId;
      } else {
        data['reponse_id'] = parentId;
      }

      await _supabase.from('commentaire').insert(data);
      return true;
    } catch (e) {
      debugPrint('Error adding comment: $e');
      return false;
    }
  }

  // --- User Statistics ---

  /// Get the number of questions posted by a user
  Future<int> getUserQuestionCount(String userId) async {
    try {
      final response = await _supabase
          .from('question')
          .select('id')
          .eq('utilisateur_id', userId);

      final data = response as List<dynamic>;
      return data.length;
    } catch (e) {
      debugPrint('Error getting user question count: $e');
      return 0;
    }
  }

  /// Get the number of answers posted by a user
  Future<int> getUserAnswerCount(String userId) async {
    try {
      final response = await _supabase
          .from('reponse')
          .select('id')
          .eq('utilisateur_id', userId);

      final data = response as List<dynamic>;
      return data.length;
    } catch (e) {
      debugPrint('Error getting user answer count: $e');
      return 0;
    }
  }

  // --- Delete Operations ---

  /// Delete a question
  Future<bool> deleteQuestion(int questionId, String userId) async {
    try {
      // First verify the user owns this question
      final question = await _supabase
          .from('question')
          .select('utilisateur_id')
          .eq('id', questionId)
          .single();

      if (question['utilisateur_id'] != userId) {
        debugPrint('User does not own this question');
        return false;
      }

      // Delete the question (cascade will handle related data)
      await _supabase.from('question').delete().eq('id', questionId);
      return true;
    } catch (e) {
      debugPrint('Error deleting question: $e');
      return false;
    }
  }

  /// Delete an answer
  Future<bool> deleteAnswer(int answerId, String userId) async {
    try {
      // First verify the user owns this answer
      final answer = await _supabase
          .from('reponse')
          .select('utilisateur_id')
          .eq('id', answerId)
          .single();

      if (answer['utilisateur_id'] != userId) {
        debugPrint('User does not own this answer');
        return false;
      }

      // Delete the answer
      await _supabase.from('reponse').delete().eq('id', answerId);
      return true;
    } catch (e) {
      debugPrint('Error deleting answer: $e');
      return false;
    }
  }

  // --- Update Operations ---

  /// Update a question
  Future<bool> updateQuestion(
    int questionId,
    String userId,
    String title,
    String description,
  ) async {
    try {
      // First verify the user owns this question
      final question = await _supabase
          .from('question')
          .select('utilisateur_id')
          .eq('id', questionId)
          .single();

      if (question['utilisateur_id'] != userId) {
        debugPrint('User does not own this question');
        return false;
      }

      // Update the question
      await _supabase
          .from('question')
          .update({'titre': title, 'description_texte': description})
          .eq('id', questionId);

      return true;
    } catch (e) {
      debugPrint('Error updating question: $e');
      return false;
    }
  }

  /// Update an answer
  Future<bool> updateAnswer(int answerId, String userId, String content) async {
    try {
      // First verify the user owns this answer
      final answer = await _supabase
          .from('reponse')
          .select('utilisateur_id')
          .eq('id', answerId)
          .single();

      if (answer['utilisateur_id'] != userId) {
        debugPrint('User does not own this answer');
        return false;
      }

      // Update the answer
      await _supabase
          .from('reponse')
          .update({'texte': content})
          .eq('id', answerId);

      return true;
    } catch (e) {
      debugPrint('Error updating answer: $e');
      return false;
    }
  }

  /// Get all questions created by a specific user
  Future<List<Question>> getUserQuestions(String userId) async {
    try {
      final response = await _supabase
          .from('question')
          .select('*, utilisateur:utilisateur_id(*), matiere:matiere_id(*)')
          .eq('utilisateur_id', userId)
          .order('date_publication', ascending: false);

      final data = response as List<dynamic>;
      final questionsData = data.map((e) => e as Map<String, dynamic>).toList();

      // Enrich with likes data
      return await _enrichQuestionsWithLikes(questionsData, userId);
    } catch (e) {
      debugPrint('Error fetching user questions: $e');
      return [];
    }
  }

  /// Delete all data associated with a user (questions, answers, comments, reactions)
  /// This is used for account deletion
  Future<bool> deleteAllUserData(String userId) async {
    try {
      // 1. Delete all reactions by user
      await _supabase.from('reaction').delete().eq('utilisateur_id', userId);

      // 2. Delete all comments by user
      await _supabase.from('commentaire').delete().eq('utilisateur_id', userId);

      // 3. Delete all answers by user
      await _supabase.from('reponse').delete().eq('utilisateur_id', userId);

      // 4. Delete all questions by user (cascade should handle related answers/comments/reactions from others)
      // If no cascade on DB, we would need to delete referencing items first.
      // Assuming questions are top level here.
      await _supabase.from('question').delete().eq('utilisateur_id', userId);

      return true;
    } catch (e) {
      debugPrint('Error deleting all user data: $e');
      // We return true even if some fails to try to continue with account deletion
      // Ideally we would want transactional integrity here.
      return false;
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await _supabase
          .from('utilisateur')
          .select('*')
          .order('prenom', ascending: true);

      final data = response as List<dynamic>;
      return data.map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching users: $e');
      return [];
    }
  }
}
