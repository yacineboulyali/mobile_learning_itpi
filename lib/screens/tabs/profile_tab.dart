import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';

import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../developers_screen.dart';
import '../edit_profile_screen.dart';
import '../login_screen.dart';
import '../user_questions_screen.dart';
import '../user_list_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int _questionCount = 0;
  int _answerCount = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadUserStats();
  }

  Future<void> _loadUserProfile() async {
    // Refresh user profile from database
    await AuthService().fetchCurrentUser();
    if (mounted) {
      setState(() {}); // Rebuild with updated user data
    }
  }

  Future<void> _loadUserStats() async {
    final user = AuthService().currentUser;
    if (user == null) return;

    setState(() => _isLoadingStats = true);

    final questionCount = await DatabaseService().getUserQuestionCount(user.id);
    final answerCount = await DatabaseService().getUserAnswerCount(user.id);

    if (mounted) {
      setState(() {
        _questionCount = questionCount;
        _answerCount = answerCount;
        _isLoadingStats = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService(),
      builder: (context, child) {
        final user = AuthService().currentUser;

        if (user == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Vous n'êtes pas connecté."),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    child: const Text("Se connecter"),
                  ),
                ],
              ),
            ),
          );
        }

        final themeProvider = Provider.of<ThemeProvider>(context);
        final languageProvider = Provider.of<LanguageProvider>(context);
        final l10n = AppLocalizations.of(context)!;

        ImageProvider? imageProvider;
        if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
          if (user.avatarUrl!.startsWith('http') ||
              user.avatarUrl!.startsWith('https')) {
            // Add timestamp to force cache refresh
            final baseUrl = user.avatarUrl!.split('?').first;
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            imageProvider = NetworkImage('$baseUrl?t=$timestamp');
          } else {
            imageProvider = FileImage(File(user.avatarUrl!));
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.profile),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfileScreen(),
                    ),
                  );
                  // Reload profile and stats from database
                  await _loadUserProfile();
                  await _loadUserStats();
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.red),
                onPressed: () {
                  AuthService().logout();
                  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Avatar
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: imageProvider,
                            backgroundColor: Theme.of(context).disabledColor,
                            child: imageProvider == null
                                ? const Icon(
                                    Icons.person,
                                    size: 50,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const EditProfileScreen(),
                                  ),
                                );
                                // Reload profile and stats from database
                                await _loadUserProfile();
                                await _loadUserStats();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).scaffoldBackgroundColor,
                                    width: 3,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.name,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      if (user.email != null && user.email!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          user.email!,
                          style: TextStyle(
                            color: Theme.of(context).hintColor,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        user.role ?? 'ETUDIANT',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Stats
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: l10n.questions,
                        value: _isLoadingStats ? "..." : "$_questionCount",
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StatCard(
                        label: l10n.answers,
                        value: _isLoadingStats ? "..." : "$_answerCount",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // My Questions Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.list_alt),
                    label: const Text("Voir mes questions"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserQuestionsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.group),
                    label: const Text("Voir les utilisateurs"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserListScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Settings Section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.appearance,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    children: [
                      _ThemeOption(
                        title: l10n.system,
                        icon: Icons.brightness_auto,
                        value: ThemeMode.system,
                        groupValue: themeProvider.themeMode,
                        onChanged: (val) => themeProvider.setThemeMode(val!),
                      ),
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                      _ThemeOption(
                        title: l10n.light,
                        icon: Icons.wb_sunny_rounded,
                        value: ThemeMode.light,
                        groupValue: themeProvider.themeMode,
                        onChanged: (val) => themeProvider.setThemeMode(val!),
                      ),
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                      _ThemeOption(
                        title: l10n.dark,
                        icon: Icons.nightlight_round,
                        value: ThemeMode.dark,
                        groupValue: themeProvider.themeMode,
                        onChanged: (val) => themeProvider.setThemeMode(val!),
                      ),
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                      // Font Size Slider
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Taille du texte: ${(themeProvider.textScale * 100).toInt()}%",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.color,
                              ),
                            ),
                            Row(
                              children: [
                                const Text("A", style: TextStyle(fontSize: 12)),
                                Expanded(
                                  child: Slider(
                                    value: themeProvider.textScale,
                                    min: 0.8,
                                    max: 1.4,
                                    divisions: 6,
                                    label:
                                        "${(themeProvider.textScale * 100).toInt()}%",
                                    onChanged: (val) =>
                                        themeProvider.setTextScale(val),
                                  ),
                                ),
                                const Text("A", style: TextStyle(fontSize: 24)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Language Section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.language,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    children: [
                      _LanguageOption(
                        title: "Français",
                        flag: "🇫🇷",
                        value: const Locale('fr'),
                        groupValue: languageProvider.locale,
                        onChanged: (val) => languageProvider.setLocale(val),
                      ),
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                      _LanguageOption(
                        title: "English",
                        flag: "🇺🇸",
                        value: const Locale('en'),
                        groupValue: languageProvider.locale,
                        onChanged: (val) => languageProvider.setLocale(val),
                      ),
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                      _LanguageOption(
                        title: "العربية",
                        flag: "🇲🇦", // Morocco Flag
                        value: const Locale('ar'),
                        groupValue: languageProvider.locale,
                        onChanged: (val) => languageProvider.setLocale(val),
                      ),
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                      _LanguageOption(
                        title: "Español",
                        flag: "🇪🇸",
                        value: const Locale('es'),
                        groupValue: languageProvider.locale,
                        onChanged: (val) => languageProvider.setLocale(val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // À propos Section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "À propos",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DevelopersScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.people,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              "Développeurs",
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: Theme.of(context).hintColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Zone de danger
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Zone de danger",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.3),
                    ),
                  ),
                  child: InkWell(
                    onTap: () => _showDeleteAccountDialog(),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.delete_forever, color: Colors.red),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              "Supprimer mon compte",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.red.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDeleteAccountDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer le compte ?"),
        content: const Text(
          "Cette action est irréversible. Toutes vos données (profil, questions, réponses) seront définitivement supprimées.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final result = await AuthService().deleteAccount();

      if (mounted) {
        Navigator.pop(context); // Close loading

        if (result == 'success') {
          // Navigate to login
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Compte supprimé avec succès."),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Erreur lors de la suppression du compte."),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    }
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String flag;
  final Locale value;
  final Locale groupValue;
  final ValueChanged<Locale> onChanged;

  const _LanguageOption({
    required this.title,
    required this.flag,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Check language code matching
    final isSelected = value.languageCode == groupValue.languageCode;
    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check, color: Theme.of(context).primaryColor),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode?> onChanged;

  const _ThemeOption({
    required this.title,
    required this.icon,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).hintColor,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check, color: Theme.of(context).primaryColor),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
