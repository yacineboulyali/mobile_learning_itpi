import 'package:flutter/material.dart';
import 'dart:async';
import 'main_screen.dart';

class DevelopersLoadingScreen extends StatefulWidget {
  const DevelopersLoadingScreen({super.key});

  @override
  State<DevelopersLoadingScreen> createState() =>
      _DevelopersLoadingScreenState();
}

class _DevelopersLoadingScreenState extends State<DevelopersLoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Timer _redirectTimer;
  late Timer _progressTimer;
  double _progress = 0.0;
  bool _isDisposed = false;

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
  void initState() {
    super.initState();

    // Animation de fondu
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    // Mise à jour de la barre de progression toutes les 100ms
    const totalDuration = 10000; // 10 secondes en millisecondes
    const updateInterval = 100; // Mise à jour toutes les 100ms
    const increment = updateInterval / totalDuration;

    _progressTimer = Timer.periodic(
      const Duration(milliseconds: updateInterval),
      (timer) {
        if (_isDisposed) {
          timer.cancel();
          return;
        }

        setState(() {
          _progress += increment;
          if (_progress >= 1.0) {
            _progress = 1.0;
          }
        });
      },
    );

    // Redirection après 10 secondes
    _redirectTimer = Timer(const Duration(seconds: 10), () {
      _navigateToMain();
    });
  }

  void _navigateToMain() {
    if (!_isDisposed && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _controller.dispose();
    _redirectTimer.cancel();
    _progressTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo et titre
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/logo_um5.png',
                    width: 70,
                    height: 70,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'EduExchange',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Développé par',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                const SizedBox(height: 32),

                // Grille des développeurs (3 par ligne)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _calculateCrossAxisCount(context),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: developers.length,
                    itemBuilder: (context, index) {
                      return _buildDeveloperCard(
                        developers[index]['firstName']!,
                        developers[index]['lastName']!,
                        developers[index]['initials']!,
                        avatarColors[index % avatarColors.length],
                        index,
                        developers[index]['image'], // Peut être null
                      );
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // Barre de progression et bouton Ignorer
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      // Texte de chargement avec pourcentage
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Chargement...',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.color,
                            ),
                          ),
                          Text(
                            '${(_progress * 100).toInt()}%',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Barre de progression
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _progress,
                          minHeight: 8,
                          backgroundColor: Theme.of(context).dividerColor,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Bouton Ignorer
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _navigateToMain,
                          icon: const Icon(Icons.skip_next, size: 20),
                          label: const Text(
                            'Ignorer',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 24,
                            ),
                            side: BorderSide(
                              color: Theme.of(context).primaryColor,
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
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
    if (width > 600) {
      return 4;
    } else if (width > 350) {
      return 3;
    }
    return 2;
  }

  Widget _buildDeveloperCard(
    String firstName,
    String lastName,
    String initials,
    Color color,
    int index,
    String? imagePath, // Paramètre optionnel pour l'image
  ) {
    // Animation décalée pour chaque carte
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Photo en cercle avec image ou initiales
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Always show a placeholder background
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
                      width: 70,
                      height: 70,
                      cacheWidth: 300,
                      fit: BoxFit.cover,
                      frameBuilder:
                          (
                            BuildContext context,
                            Widget child,
                            int? frame,
                            bool wasSynchronouslyLoaded,
                          ) {
                            return AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                              child: child,
                            );
                          },
                      errorBuilder: (context, error, stackTrace) {
                        // Only show initials on actual error
                        return Container(
                          width: 70,
                          height: 70,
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
                                fontSize: 24,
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
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 8),

          // Nom du développeur sur deux lignes
          Column(
            children: [
              Text(
                firstName,
                style: TextStyle(
                  fontSize: 12,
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
                  fontSize: 12,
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
      ),
    );
  }
}
