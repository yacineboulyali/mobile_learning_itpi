import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/subject_model.dart';

class NewQuestionScreen extends StatefulWidget {
  const NewQuestionScreen({super.key});

  @override
  State<NewQuestionScreen> createState() => _NewQuestionScreenState();
}

class _NewQuestionScreenState extends State<NewQuestionScreen> {
  Subject? selectedSubject;
  List<Subject> subjects = [];
  bool _isLoadingSubjects = true;

  // Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    setState(() => _isLoadingSubjects = true);
    try {
      final loadedSubjects = await DatabaseService().getSubjects();
      if (mounted) {
        setState(() {
          subjects = loadedSubjects;
          // Select first subject by default if available
          if (subjects.isNotEmpty) {
            selectedSubject = subjects.first;
          }
          _isLoadingSubjects = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingSubjects = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur de chargement des matières: $e")),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Build subjects in 2 rows with horizontal scroll
  Widget _buildSubjectsGrid() {
    if (subjects.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Theme.of(context).hintColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Aucune matière disponible",
                style: TextStyle(color: Theme.of(context).hintColor),
              ),
            ),
          ],
        ),
      );
    }

    // Split subjects into 2 rows
    final int itemsPerRow = (subjects.length / 2).ceil();
    final firstRow = subjects.take(itemsPerRow).toList();
    final secondRow = subjects.skip(itemsPerRow).toList();

    return Column(
      children: [
        // First row
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: firstRow.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildSubjectChip(firstRow[index]),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Second row
        if (secondRow.isNotEmpty)
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: secondRow.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildSubjectChip(secondRow[index]),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildSubjectChip(Subject subject) {
    final isSelected = selectedSubject?.id == subject.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSubject = subject;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Center(
          child: Text(
            subject.name,
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : Theme.of(context).textTheme.bodyMedium?.color,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Nouvelle Question",
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body: _isLoadingSubjects
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Matière",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Display subjects in 2 rows with horizontal scroll
                  _buildSubjectsGrid(),
                  const SizedBox(height: 24),

                  Text(
                    "Titre de la question",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: "Ex: Problème avec les dérivées...",
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    "Description détaillée",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      hintText: "Expliquez votre problème en détail...",
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 32),

                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    CustomButton(
                      text: "Publier la question",
                      onPressed: () async {
                        final authService = AuthService();
                        if (authService.currentUserId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Vous devez être connecté."),
                            ),
                          );
                          return;
                        }

                        if (_titleController.text.isEmpty ||
                            _descriptionController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Veuillez remplir tous les champs !",
                              ),
                            ),
                          );
                          return;
                        }

                        if (selectedSubject == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Veuillez sélectionner une matière !",
                              ),
                            ),
                          );
                          return;
                        }

                        setState(() => _isLoading = true);

                        try {
                          // Use subject code if available, otherwise use name
                          final subjectIdentifier =
                              selectedSubject!.code.isNotEmpty
                              ? selectedSubject!.code
                              : selectedSubject!.name;

                          final success = await DatabaseService().addQuestion(
                            _titleController.text.trim(),
                            _descriptionController.text.trim(),
                            subjectIdentifier,
                            authService.currentUserId!,
                          );

                          if (!context.mounted) return;

                          setState(() => _isLoading = false);

                          if (success) {
                            Navigator.pop(
                              context,
                              true,
                            ); // Return true to indicate success
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Question publiée avec succès !"),
                                backgroundColor: AppTheme.successGreen,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Erreur lors de la publication."),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            setState(() => _isLoading = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Erreur: $e"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                    ),
                ],
              ),
            ),
    );
  }
}
