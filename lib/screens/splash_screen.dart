import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _breathingController;
  late AnimationController _progressController;

  late Animation<double> _scaleEntrance;
  late Animation<double> _fadeEntrance;
  late Animation<double> _scaleBreathing;
  late Animation<Offset> _bounceBreathing;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Entrance Animation (Initial Appearance)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _scaleEntrance = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.elasticOut),
    );

    _fadeEntrance = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // 2. Breathing/Bouncing Animation (Continuous)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleBreathing = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    _bounceBreathing =
        Tween<Offset>(begin: Offset.zero, end: const Offset(0, -0.05)).animate(
          CurvedAnimation(
            parent: _breathingController,
            curve: Curves.easeInOut,
          ),
        );

    // 3. Progress Bar Animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.linear),
    );

    // Start Animations
    _entranceController.forward();
    _progressController.forward();

    // Start initialization and navigation logic
    _initApp();
  }

  Future<void> _initApp() async {
    // 1. Minimum duration for splash screen
    final minDuration = Future<void>.delayed(const Duration(seconds: 3));

    // 2. Pre-cache images
    final imagePreloading = Future<void>(() async {
      try {
        if (!mounted) return;

        const imagesToCache = [
          'assets/logo.png',
          'assets/images/developers/dev1.png',
          'assets/images/developers/dev2.png',
          'assets/images/developers/dev3.png',
          'assets/images/developers/dev4.png',
          'assets/images/developers/dev5.png',
          'assets/images/developers/dev6.png',
        ];

        await Future.wait(
          imagesToCache.map((path) async {
            if (!mounted) return;
            try {
              await precacheImage(AssetImage(path), context);
            } catch (e) {
              // Ignore individual image errors to prevent app blocking
              debugPrint('Failed to cache image $path: $e');
            }
          }),
        );
      } catch (e) {
        debugPrint('Pre-caching error: $e');
      }
    });

    // 3. Check authentication status
    final authCheck = Future<void>(() async {
      try {
        await AuthService().fetchCurrentUser();
      } catch (e) {
        debugPrint('Auth check error: $e');
      }
    });

    // Wait for all mechanisms to complete
    await Future.wait([minDuration, imagePreloading, authCheck]);

    // Navigate based on auth status
    if (mounted) {
      final user = AuthService().currentUser;

      if (user != null) {
        // User is logged in, go to main screen
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const MainScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      } else {
        // No user, go to login
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const LoginScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _breathingController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Use LayoutBuilder or SingleChildScrollView to handle small screens
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Logo
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _entranceController,
                    _breathingController,
                  ]),
                  builder: (context, child) {
                    return SlideTransition(
                      position: _bounceBreathing,
                      child: ScaleTransition(
                        scale: _scaleBreathing,
                        child: ScaleTransition(
                          scale: _scaleEntrance,
                          child: FadeTransition(
                            opacity: _fadeEntrance,
                            child: child,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(
                            context,
                            // ignore: deprecated_member_use
                          ).primaryColor.withOpacity(0.4),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // App Name
                FadeTransition(
                  opacity: _fadeEntrance,
                  child: Text(
                    "EduExchange",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 32), // Reduced spacing
                // Progress Bar Loader
                FadeTransition(
                  opacity: _fadeEntrance,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48.0),
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, child) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: _progressAnimation.value,
                                minHeight: 6,
                                backgroundColor: Theme.of(
                                  context,
                                  // ignore: deprecated_member_use
                                ).primaryColor.withOpacity(0.2),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColor,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Chargement...",
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
