import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../widgets/question_card.dart';
import 'question_detail_screen.dart';

class UserQuestionsScreen extends StatefulWidget {
  const UserQuestionsScreen({super.key});

  @override
  State<UserQuestionsScreen> createState() => _UserQuestionsScreenState();
}

class _UserQuestionsScreenState extends State<UserQuestionsScreen> {
  bool _isLoading = true;
  List<Question> _questions = [];

  @override
  void initState() {
    super.initState();
    _loadUserQuestions();
  }

  Future<void> _loadUserQuestions() async {
    final user = AuthService().currentUser;
    if (user != null) {
      setState(() => _isLoading = true);
      // Fetch user specific questions using the new method in DatabaseService
      final questions = await DatabaseService().getUserQuestions(user.id);
      if (mounted) {
        setState(() {
          _questions = questions;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteQuestion(int questionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer la question"),
        content: const Text(
          "Êtes-vous sûr de vouloir supprimer cette question ? Cette action est irréversible.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final user = AuthService().currentUser;
      if (user == null) return;

      final success = await DatabaseService().deleteQuestion(
        questionId,
        user.id,
      );
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Question supprimée avec succès")),
          );
          _loadUserQuestions(); // Refresh list
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Erreur lors de la suppression")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes Questions")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _questions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.question_answer_outlined,
                    size: 64,
                    color: Theme.of(context).disabledColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Vous n'avez posé aucune question.",
                    style: TextStyle(
                      color: Theme.of(context).disabledColor,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final question = _questions[index];
                return Stack(
                  children: [
                    QuestionCard(
                      question: question,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                QuestionDetailScreen(question: question),
                          ),
                        );
                        // Refresh on return as it might have been modified/deleted
                        _loadUserQuestions();
                      },
                    ),
                    // Overlay Edit/Delete buttons
                    Positioned(
                      top: 8,
                      right: 8,
                      child: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (value) {
                          if (value == 'delete') {
                            _deleteQuestion(question.id);
                          } else if (value == 'edit') {
                            // Navigate to edit (using QuestionDetailScreen's edit logic logic or creating new)
                            // Actually, QuestionDetailScreen handles editing.
                            // We can just open details which allows editing.
                            // Or we could implement direct edit navigation if EditQuestionScreen existed separately.
                            // For now, let's open details with a hint?
                            // Or just let the user know they can edit in details.
                            // But the requirement is "menu de modifation et suppression".
                            // Let's simplify: we navigate to details.
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    QuestionDetailScreen(question: question),
                              ),
                            ).then((_) => _loadUserQuestions());
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 20),
                                SizedBox(width: 8),
                                Text('Modifier'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Supprimer',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
