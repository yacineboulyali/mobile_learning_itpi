import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';
import '../../models/question_model.dart';
import '../../widgets/question_card.dart';
import '../question_detail_screen.dart';
import '../../l10n/app_localizations.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _searchController = TextEditingController();
  String _selectedSubject = "Tout";
  List<Question> _results = [];
  bool _isLoading = false;

  // Example subjects - could be fetched dynamically too
  final List<String> _subjects = [
    "Tout",
    "Mathematiques",
    "Physique",
    "Informatique",
    "Langues",
    "Histoire",
  ];

  @override
  void initState() {
    super.initState();
    // Initial fetch (empty query = show all)
    _performSearch();
  }

  Future<void> _performSearch() async {
    setState(() => _isLoading = true);
    try {
      final currentUserId = AuthService().currentUser?.id;
      final results = await DatabaseService().searchQuestions(
        _searchController.text,
        subject: _selectedSubject == "Tout" ? null : _selectedSubject,
        currentUserId: currentUserId,
      );
      if (mounted) {
        setState(() {
          _results = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur de recherche: $e')));
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine l10n. If absent (e.g. codegen failed), provide fallback text for robustness?
    // But usually we want to crash or fix the root cause.
    // We will assume AppLocalizations will exist after build fixes.
    final l10n = AppLocalizations.of(context);

    // Safety check if l10n is null (can happen if context is not yet fully initialized with locale or codegen missing)
    final searchHint = l10n?.searchHint ?? "Rechercher...";
    final noResults = l10n?.noResults ?? "Aucun résultat trouvé.";

    return Column(
      children: [
        // Search Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _performSearch();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 16,
                  ),
                ),
                onSubmitted: (_) => _performSearch(),
                onChanged: (_) {
                  // Optional: Debounce here for auto-search
                  // For now, simple state update to show/hide clear button
                  setState(() {});
                },
                textInputAction: TextInputAction.search,
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _subjects.map((subject) {
                    final isSelected = _selectedSubject == subject;
                    // Map generic subjects to localized strings
                    String displaySubject = subject;
                    if (l10n != null) {
                      switch (subject) {
                        case "Tout":
                          displaySubject = l10n.all;
                          break;
                        case "Mathematiques":
                          displaySubject = l10n.math;
                          break;
                        case "Physique":
                          displaySubject = l10n.physics;
                          break;
                        case "Informatique":
                          displaySubject = l10n.computerScience;
                          break;
                        case "Langues":
                          displaySubject = l10n.languages;
                          break;
                        case "Histoire":
                          displaySubject = l10n.history;
                          break;
                      }
                    }
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(displaySubject),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedSubject = subject);
                            _performSearch();
                          }
                        },
                        backgroundColor: Theme.of(context).cardColor,
                        selectedColor: Theme.of(context).primaryColor
                            .withOpacity(0.2), // ignore: deprecated_member_use
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).textTheme.bodyMedium?.color,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).dividerColor,
                        ),
                        checkmarkColor: Theme.of(context).primaryColor,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        // Results List
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _results.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Theme.of(context).disabledColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        noResults,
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
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final question = _results[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: QuestionCard(
                        question: question,
                        onTap: () async {
                          // Navigate to detail
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  QuestionDetailScreen(question: question),
                            ),
                          );

                          // If result is true, it means the question was deleted or modified
                          // We reload the search to reflect changes (e.g. remove deleted item or update content)
                          if (result == true) {
                            _performSearch();
                          }
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
