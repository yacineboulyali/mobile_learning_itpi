import 'package:flutter/material.dart';

import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import 'developers_loading_screen.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLogin = true;
  bool isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = false;

  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  String _selectedRole = "ETUDIANT";
  File? _profileImage;

  // Password strength
  double _passwordStrength = 0.0;
  String _passwordStrengthText = "";
  Color _passwordStrengthColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final rememberMe = await AuthService().getRememberMe();
    final savedEmail = await AuthService().getSavedEmail();

    if (mounted && rememberMe && savedEmail != null) {
      setState(() {
        _rememberMe = rememberMe;
        _emailController.text = savedEmail;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.1),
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
                const Text(
                  "Bienvenue sur EduExchange",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Card Container
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 40,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Tabs
                      Row(
                        children: [
                          Expanded(child: _buildTab("Connexion", true)),
                          Expanded(child: _buildTab("Inscription", false)),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Forms
                      if (!isLogin) ...[
                        Center(
                          child: Stack(
                            children: [
                              GestureDetector(
                                onTap: _pickImage,
                                child: CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Colors.grey[200],
                                  backgroundImage: _profileImage != null
                                      ? FileImage(_profileImage!)
                                      : null,
                                  child: _profileImage == null
                                      ? Icon(
                                          Icons.person,
                                          size: 50,
                                          color: Colors.grey[400],
                                        )
                                      : null,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildTextField("Nom", _nomController),
                        const SizedBox(height: 12),
                        _buildTextField("Prénom", _prenomController),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedRole,
                          decoration: const InputDecoration(labelText: "Rôle"),
                          items: const [
                            DropdownMenuItem(
                              value: "ETUDIANT",
                              child: Text("Étudiant"),
                            ),
                            DropdownMenuItem(
                              value: "ENSEIGNANT",
                              child: Text("Enseignant"),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedRole = val!),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _buildTextField("Email", _emailController, isEmail: true),
                      const SizedBox(height: 12),
                      _buildTextField(
                        "Mot de passe",
                        _passwordController,
                        isPassword: true,
                      ),

                      // Barre de force du mot de passe (seulement pour l'inscription)
                      if (!isLogin && _passwordController.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              value: _passwordStrength,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _passwordStrengthColor,
                              ),
                              minHeight: 4,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _passwordStrengthText,
                              style: TextStyle(
                                fontSize: 12,
                                color: _passwordStrengthColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],

                      // Champ de confirmation (seulement pour l'inscription)
                      if (!isLogin) ...[
                        const SizedBox(height: 12),
                        _buildTextField(
                          "Confirmer le mot de passe",
                          _confirmPasswordController,
                          isPassword: true,
                          isConfirmPassword: true,
                        ),
                      ],

                      // Remember me checkbox (seulement pour la connexion)
                      if (isLogin) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                              activeColor: Theme.of(context).primaryColor,
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _rememberMe = !_rememberMe;
                                  });
                                },
                                child: Text(
                                  "Rester connecté",
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.color,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 24),

                      if (isLoading)
                        const CircularProgressIndicator()
                      else
                        CustomButton(
                          text: isLogin ? "Se connecter" : "S'inscrire",
                          onPressed: _handleAuth,
                        ),

                      const SizedBox(height: 24),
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

  Widget _buildTab(String title, bool loginTab) {
    final active = isLogin == loginTab;
    return GestureDetector(
      onTap: () => setState(() => isLogin = loginTab),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: active
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 2,
            color: active ? Theme.of(context).primaryColor : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isPassword = false,
    bool isEmail = false,
    bool isConfirmPassword = false,
  }) {
    bool obscure = isPassword
        ? (isConfirmPassword ? _obscureConfirmPassword : _obscurePassword)
        : false;

    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
      onChanged: (value) {
        if (isPassword && !isConfirmPassword && !isLogin) {
          _calculatePasswordStrength(value);
        }
      },
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    if (isConfirmPassword) {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    } else {
                      _obscurePassword = !_obscurePassword;
                    }
                  });
                },
              )
            : null,
      ),
    );
  }

  void _calculatePasswordStrength(String password) {
    double strength = 0.0;
    String strengthText = "";
    Color strengthColor = Colors.grey;

    if (password.isEmpty) {
      strength = 0.0;
      strengthText = "";
      strengthColor = Colors.grey;
    } else if (password.length < 6) {
      strength = 0.25;
      strengthText = "Faible";
      strengthColor = Colors.red;
    } else if (password.length < 8) {
      strength = 0.5;
      strengthText = "Moyen";
      strengthColor = Colors.orange;
    } else {
      // Check for complexity
      bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
      bool hasLowercase = password.contains(RegExp(r'[a-z]'));
      bool hasDigits = password.contains(RegExp(r'[0-9]'));
      bool hasSpecialCharacters = password.contains(
        RegExp(r'[!@#$%^&*(),.?":{}|<>]'),
      );

      int complexityCount = 0;
      if (hasUppercase) complexityCount++;
      if (hasLowercase) complexityCount++;
      if (hasDigits) complexityCount++;
      if (hasSpecialCharacters) complexityCount++;

      if (complexityCount >= 3 && password.length >= 10) {
        strength = 1.0;
        strengthText = "Très fort";
        strengthColor = Colors.green;
      } else if (complexityCount >= 2) {
        strength = 0.75;
        strengthText = "Fort";
        strengthColor = Colors.lightGreen;
      } else {
        strength = 0.5;
        strengthText = "Moyen";
        strengthColor = Colors.orange;
      }
    }

    setState(() {
      _passwordStrength = strength;
      _passwordStrengthText = strengthText;
      _passwordStrengthColor = strengthColor;
    });
  }

  Future<void> _handleAuth() async {
    setState(() => isLoading = true);

    // Validation des champs
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs.")),
      );
      setState(() => isLoading = false);
      return;
    }

    // Validation email
    if (!_emailController.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer un email valide.")),
      );
      setState(() => isLoading = false);
      return;
    }

    // Validation mot de passe
    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Le mot de passe doit contenir au moins 6 caractères."),
        ),
      );
      setState(() => isLoading = false);
      return;
    }

    // Validation champs inscription
    if (!isLogin) {
      if (_nomController.text.isEmpty || _prenomController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Veuillez remplir le nom et le prénom."),
          ),
        );
        setState(() => isLoading = false);
        return;
      }

      // Validation confirmation mot de passe
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Les mots de passe ne correspondent pas."),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => isLoading = false);
        return;
      }
    }

    try {
      if (isLogin) {
        // Connexion
        await AuthService().login(
          _emailController.text.trim(),
          _passwordController.text,
          rememberMe: _rememberMe,
        );

        if (mounted) {
          // Récupérer le prénom de l'utilisateur
          final user = AuthService().currentUser;
          final prenom = user?.prenom ?? 'Utilisateur';

          // Message de bienvenue
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Bienvenue $prenom ! Connexion établie."),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );

          // Petit délai pour que l'utilisateur voie le message
          await Future.delayed(const Duration(milliseconds: 500));

          if (!mounted) return;

          // Redirection vers l'écran de chargement avec les développeurs
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DevelopersLoadingScreen(),
            ),
          );
        }
      } else {
        // Inscription
        final success = await AuthService().register(
          _emailController.text.trim(),
          _passwordController.text,
          _nomController.text.trim(),
          _prenomController.text.trim(),
          _selectedRole,
          profileImage: _profileImage,
        );

        if (success) {
          if (mounted) {
            // Message d'inscription réussie
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Inscription bien effectuée"),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 1),
              ),
            );

            // Petit délai pour voir le message d'inscription
            await Future.delayed(const Duration(milliseconds: 800));

            // Connexion automatique après inscription
            try {
              await AuthService().login(
                _emailController.text.trim(),
                _passwordController.text,
              );

              if (mounted) {
                // Message de bienvenue après connexion
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Bienvenue ${_prenomController.text} ! Connexion établie.",
                    ),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );

                // Petit délai pour que l'utilisateur voie le message
                await Future.delayed(const Duration(milliseconds: 500));

                if (!mounted) return;

                // Redirection vers l'écran de chargement avec les développeurs
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DevelopersLoadingScreen(),
                  ),
                );
              }
            } catch (loginError) {
              // Si la connexion auto échoue, basculer vers l'onglet connexion
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Inscription bien effectuée ! Veuillez vous connecter.",
                    ),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 3),
                  ),
                );
                setState(() {
                  isLogin = true;
                  // Garder l'email mais vider le mot de passe
                  _passwordController.clear();
                  _nomController.clear();
                  _prenomController.clear();
                });
              }
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "Échec de l'inscription. Cet email est peut-être déjà utilisé.",
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = "Une erreur s'est produite.";

        if (e.toString().contains('User already registered')) {
          // Si l'utilisateur existe déjà, tentons de le connecter
          try {
            await AuthService().login(
              _emailController.text.trim(),
              _passwordController.text,
            );

            // Si la connexion réussit, on considère l'inscription (réinscription) comme réussie pour l'utilisateur à partir d'un compte supprimé partiellement
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Inscription bien effectuée (Connexion établie)",
                  ),
                  backgroundColor: Colors.green,
                ),
              );
              await Future.delayed(const Duration(milliseconds: 500));
              await Future.delayed(const Duration(milliseconds: 500));
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DevelopersLoadingScreen(),
                  ),
                );
              }
            }
            return; // Sortie anticipée réussie
          } catch (loginEx) {
            // Si le login échoue aussi, alors c'est vraiment un compte existant avec un autre mot de passe
            errorMessage = "Cet email est déjà utilisé.";
          }
        } else if (e.toString().contains('Invalid login credentials')) {
          errorMessage = "Email ou mot de passe incorrect.";
        } else if (e.toString().contains('Email not confirmed')) {
          errorMessage =
              "Veuillez confirmer votre email avant de vous connecter.";
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}
