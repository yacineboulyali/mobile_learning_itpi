import 'package:flutter/material.dart';

class DevelopersScreen extends StatelessWidget {
  const DevelopersScreen({super.key});

  // Liste des développeurs
  static const List<Map<String, String>> developers = [
    {
      'firstName': 'Yacine',
      'lastName': 'Boulyali',
      'initials': 'YB',
      'image': 'assets/images/developers/dev1.png',
    },
    {
      'firstName': 'Badia',
      'lastName': 'Midoune',
      'initials': 'BM',
      'image': 'assets/images/developers/dev2.png',
    },
    {
      'firstName': 'Athman',
      'lastName': 'Oussoha',
      'initials': 'AO',
      'image': 'assets/images/developers/dev3.png',
    },
    {
      'firstName': 'Laila',
      'lastName': 'Rhabri',
      'initials': 'LR',
      'image': 'assets/images/developers/dev4.png',
    },
    {
      'firstName': 'Samia',
      'lastName': 'Harsal',
      'initials': 'SH',
      'image': 'assets/images/developers/dev5.png',
    },
    {
      'firstName': 'Meryem',
      'lastName': 'Zellou',
      'initials': 'MZ',
      'image': 'assets/images/developers/dev6.png',
    },
  ];

  // Couleurs pour les avatars
  static const List<Color> avatarColors = [
    Color(0xFF6366F1), // Indigo
    Color(0xFFEC4899), // Pink
    Color(0xFF10B981), // Green
    Color(0xFFF59E0B), // Amber
    Color(0xFF8B5CF6), // Purple
    Color(0xFF06B6D4), // Cyan
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Développeurs',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                // En-tête
                const Icon(Icons.code, size: 64, color: Color(0xFF6366F1)),
                const SizedBox(height: 16),
                Text(
                  'Notre Équipe',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Les développeurs derrière EduExchange',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).hintColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Grille des développeurs (3 par ligne)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _calculateCrossAxisCount(context),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 24,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: developers.length,
                  itemBuilder: (context, index) {
                    return _buildDeveloperCard(
                      context,
                      developers[index]['firstName']!,
                      developers[index]['lastName']!,
                      developers[index]['initials']!,
                      avatarColors[index % avatarColors.length],
                      developers[index]['image'], // Peut être null
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Footer
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.favorite, color: Colors.red, size: 32),
                      const SizedBox(height: 12),
                      Text(
                        'Développé avec passion',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Version 1.0.0',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper to calculate cross axis count based on screen width
  int _calculateCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 600) return 4;
    if (width > 350) return 3;
    return 2;
  }

  Widget _buildDeveloperCard(
    BuildContext context,
    String firstName,
    String lastName,
    String initials,
    Color color,
    String? imagePath, // Paramètre optionnel pour l'image
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Photo en cercle avec image ou initiales
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Always show a background color as placeholder
            color: color.withValues(alpha: 0.2),
            boxShadow: [
              BoxShadow(
                color: imagePath == null
                    ? color.withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: imagePath != null
              ? ClipOval(
                  child: Image.asset(
                    imagePath,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('Error loading image: $imagePath - $error');
                      // Show initials on error
                      return Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [color, color.withValues(alpha: 0.7)],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color, color.withValues(alpha: 0.7)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 12),

        // Nom du développeur sur deux lignes
        Column(
          children: [
            Text(
              firstName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              lastName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ],
    );
  }
}
