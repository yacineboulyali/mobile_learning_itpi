import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../models/question_model.dart';
import '../../models/subject_model.dart';
import '../../widgets/question_card.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';
import '../question_detail_screen.dart';
import '../../providers/theme_provider.dart';
import '../../l10n/app_localizations.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _selectedFilter = "Tous";
  String _selectedSubject = "Tous les sujets";
  late Future<List<Question>> _questionsFuture;
  Future<List<Subject>>? _subjectsFuture;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    _loadSubjects();
  }

  void _loadQuestions() {
    final currentUserId = AuthService().currentUser?.id;
    _questionsFuture = DatabaseService().getQuestions(currentUserId);
  }

  void _loadSubjects() {
    _subjectsFuture = DatabaseService().getSubjects();
  }

  void _showTextSizeBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final themeProvider = Provider.of<ThemeProvider>(context);
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.textSize,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text("A", style: TextStyle(fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: themeProvider.textScale,
                      min: 0.8,
                      max: 1.4,
                      divisions: 6,
                      label: "${(themeProvider.textScale * 100).toInt()}%",
                      onChanged: (val) => themeProvider.setTextScale(val),
                    ),
                  ),
                  const Text("A", style: TextStyle(fontSize: 24)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Ensure "All Subjects" matches current language
    final allSubjectsText = l10n.allSubjects;
    // Note: This logic for resetting or matching selected subject on language change is basic
    //Ideally we would store keys for subjects, but for this demo we keep it simple.

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/logo.png', width: 30, height: 30),
            const SizedBox(width: 8),
            Text(
              l10n.appTitle,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).appBarTheme.titleTextStyle?.color,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields),
            tooltip: "Changer la taille du texte",
            onPressed: () => _showTextSizeBottomSheet(context),
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              l10n.studentMode,
              style: TextStyle(
                color: Theme.of(context).hintColor,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _loadQuestions();
            _loadSubjects();
          });
          final futures = <Future>[];
          futures.add(_questionsFuture);
          if (_subjectsFuture != null) {
            futures.add(_subjectsFuture!);
          }
          await Future.wait(futures);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              TextField(
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppTheme.textGray,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
              const SizedBox(height: 16),

              // Main Filters
              Row(
                children: [
                  Expanded(
                    child: _FilterTab(
                      text: l10n.all,
                      isSelected: _selectedFilter == "Tous",
                      onTap: () => setState(() => _selectedFilter = "Tous"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FilterTab(
                      text: l10n.students,
                      isSelected: _selectedFilter == "Etudiants",
                      onTap: () =>
                          setState(() => _selectedFilter = "Etudiants"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FilterTab(
                      text: l10n.teachers,
                      isSelected: _selectedFilter == "Profs",
                      onTap: () => setState(() => _selectedFilter = "Profs"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Subject Chips - Dynamic from Database
              FutureBuilder<List<Subject>>(
                future: _subjectsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 40,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final subjects = snapshot.data ?? [];

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SubjectChip(
                          label: allSubjectsText,
                          isSelected:
                              _selectedSubject == "Tous les sujets" ||
                              _selectedSubject == allSubjectsText,
                          onTap: () => setState(
                            () => _selectedSubject = allSubjectsText,
                          ),
                        ),
                        ...subjects.map((subject) {
                          return _SubjectChip(
                            label: subject.name,
                            isSelected: _selectedSubject == subject.name,
                            onTap: () {
                              setState(() {
                                _selectedSubject = subject.name;
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Feed connected to DB
              FutureBuilder<List<Question>>(
                future: _questionsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text("${l10n.errorLoading}${snapshot.error}"),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text(l10n.noQuestions));
                  }

                  var questions = snapshot.data!;

                  // Filter by Subject
                  if (_selectedSubject != allSubjectsText &&
                      _selectedSubject != "Tous les sujets") {
                    questions = questions.where((q) {
                      // Try to match by subject name if available
                      return q.subject?.name == _selectedSubject ||
                          q.subject?.code == _selectedSubject ||
                          // Fallback if subject is null but we chose a filter (unlikely match but safe)
                          false;
                    }).toList();
                  }

                  // Filter by Role
                  if (_selectedFilter == "Etudiants") {
                    questions = questions
                        .where(
                          (q) => q.author?.role?.toUpperCase() == "ETUDIANT",
                        )
                        .toList();
                  } else if (_selectedFilter == "Profs") {
                    questions = questions
                        .where((q) => q.author?.role?.toUpperCase() == "PROF")
                        .toList();
                  }

                  if (questions.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(l10n.noQuestions),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      return QuestionCard(
                        key: ValueKey(questions[index].id),
                        question: questions[index],
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QuestionDetailScreen(
                                question: questions[index],
                              ),
                            ),
                          );

                          // If result is true, it means the question was deleted or modified
                          if (result == true) {
                            setState(() {
                              _loadQuestions();
                            });
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).cardColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Theme.of(context).shadowColor.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
          border: isSelected && Theme.of(context).brightness == Brightness.dark
              ? Border.all(color: Theme.of(context).dividerColor)
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected
                ? Theme.of(context).textTheme.bodyLarge?.color
                : Theme.of(context).hintColor,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubjectChip({
    required this.label,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: !isSelected && Theme.of(context).brightness == Brightness.dark
              ? Border.all(color: Theme.of(context).dividerColor)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : Theme.of(context).textTheme.bodyMedium?.color,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
