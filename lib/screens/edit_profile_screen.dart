import 'dart:io';
import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;

  File? _avatarFile;
  String _currentAvatarUrl = '';
  Uint8List? _currentImageBytes;
  final ImagePicker _picker = ImagePicker();
  final CropController _cropController = CropController();

  // Rotation State
  double _rotationValue = 0.0;
  bool _isRotating = false;
  bool _isProcessing = false;
  img.Image? _baseImage;
  Uint8List? _originalBytes;

  @override
  void initState() {
    super.initState();
    final user = AuthService().currentUser;
    // Handle null user safely (though should be logged in to be here)
    _firstNameController = TextEditingController(text: user?.prenom ?? '');
    _lastNameController = TextEditingController(text: user?.nom ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _currentAvatarUrl = user?.avatarUrl ?? '';
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final imageBytes = await image.readAsBytes();

      // Decode image for rotation operations
      final decoded = img.decodeImage(imageBytes);

      setState(() {
        _currentImageBytes = imageBytes;
        _originalBytes = imageBytes;
        _baseImage = decoded;
        _rotationValue = 0.0;
        _isRotating = false;
        _isProcessing = false;
      });
      if (!mounted) return;
      _showCropDialog();
    }
  }

  void _showCropDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            child: Container(
              padding: const EdgeInsets.all(16),
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Ajuster la photo",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  if (_currentImageBytes != null)
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (!_isRotating && !_isProcessing)
                            Crop(
                              image: _currentImageBytes!,
                              controller: _cropController,
                              onCropped: (dynamic image) {
                                try {
                                  if (image is CropSuccess) {
                                    final bytes = image.croppedImage;
                                    _saveCroppedImage(bytes);
                                  } else if (image is Uint8List) {
                                    // Handle legacy return type if applicable
                                    _saveCroppedImage(image);
                                  } else {
                                    debugPrint(
                                      'Crop result type: ${image.runtimeType}',
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Le recadrage a échoué. Veuillez réessayer.',
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  debugPrint('Error processing crop: $e');
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Erreur: $e')),
                                  );
                                }
                              },
                              aspectRatio: 1,
                              withCircleUi: true,
                              baseColor: Theme.of(context).colorScheme.surface,
                              maskColor: Theme.of(
                                context,
                                // ignore: deprecated_member_use
                              ).scaffoldBackgroundColor.withOpacity(0.7),
                              radius: 20,
                              interactive: true,
                              // fixArea: true, // If needed for v2
                            )
                          else if (_originalBytes != null)
                            Transform.rotate(
                              angle: _rotationValue * 3.1415926535897932 / 180,
                              child: Image.memory(
                                _originalBytes!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          if (_isProcessing)
                            const Center(child: CircularProgressIndicator()),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.rotate_left, size: 20),
                      Expanded(
                        child: Slider(
                          value: _rotationValue,
                          min: 0,
                          max: 360,
                          onChanged: (value) {
                            setStateDialog(() {
                              _isRotating = true;
                              _rotationValue = value;
                            });
                          },
                          onChangeEnd: (value) async {
                            setStateDialog(() {
                              _isProcessing = true;
                              _isRotating = false;
                            });

                            // Yield to UI to show processing
                            await Future.delayed(
                              const Duration(milliseconds: 50),
                            );

                            if (_baseImage != null) {
                              final rotated = img.copyRotate(
                                _baseImage!,
                                angle: value,
                              );
                              final rotatedBytes = Uint8List.fromList(
                                img.encodePng(rotated),
                              );

                              if (mounted) {
                                setStateDialog(() {
                                  _currentImageBytes = rotatedBytes;
                                  _isProcessing = false;
                                });
                              }
                            }
                          },
                        ),
                      ),
                      const Icon(Icons.rotate_right, size: 20),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _currentImageBytes = null;
                          });
                          Navigator.pop(context);
                        },
                        child: const Text("Annuler"),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _cropController.crop();
                        },
                        child: const Text("Valider"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final user = AuthService().currentUser;
      if (user == null) return;

      try {
        String? avatarUrl = user.avatarUrl;
        File? imageToUpload;

        // Si une nouvelle image a été sélectionnée
        if (_avatarFile != null) {
          // 1. Sauvegarder l'image localement pour affichage immédiat
          final localPath = await AuthService().saveProfileImageLocally(
            _avatarFile!,
            user.id,
          );

          if (localPath != null) {
            // 2. Mettre à jour l'interface immédiatement avec l'image locale
            setState(() {
              _currentAvatarUrl = localPath;
            });

            // 3. Mettre à jour le profil avec le chemin local
            avatarUrl = localPath;
            imageToUpload = _avatarFile;
          }
        }

        // Show loading dialog
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Sauvegarde du profil...'),
              ],
            ),
          ),
        );

        // Update user profile in database
        final success = await AuthService().updateUserProfile(
          userId: user.id,
          nom: _lastNameController.text.trim(),
          prenom: _firstNameController.text.trim(),
          email: _emailController.text.trim(),
          avatarUrl: avatarUrl,
        );

        if (mounted) {
          Navigator.pop(context); // Close loading dialog

          if (success) {
            // Force refresh of the user data
            await AuthService().fetchCurrentUser();

            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profil mis à jour avec succès'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );

            // 4. Lancer le téléchargement en background si une image est présente
            if (imageToUpload != null) {
              _uploadImageInBackground(imageToUpload, user.id);
            }

            if (mounted) {
              Navigator.pop(context, true); // Return true to indicate change
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Erreur lors de la mise à jour du profil'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context); // Close loading dialog if still open
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  /// Télécharge l'image en background vers Supabase
  void _uploadImageInBackground(File imageFile, String userId) async {
    try {
      debugPrint('Début du téléchargement en background...');

      final uploadedUrl = await AuthService().uploadProfileImageToSupabase(
        imageFile,
        userId,
      );

      if (uploadedUrl != null) {
        debugPrint('Image téléchargée avec succès: $uploadedUrl');

        // Mettre à jour le profil avec l'URL Supabase
        final success = await AuthService().updateUserProfile(
          userId: userId,
          avatarUrl: uploadedUrl,
        );

        if (success) {
          // Mettre à jour l'interface avec l'URL réseau
          if (mounted) {
            setState(() {
              _currentAvatarUrl = uploadedUrl;
            });

            // Rafraîchir les données utilisateur
            await AuthService().fetchCurrentUser();
          }
        }
      } else {
        debugPrint('Échec du téléchargement de l\'image');
      }
    } catch (e) {
      debugPrint('Erreur lors du téléchargement en background: $e');
    }
  }

  Future<void> _saveCroppedImage(Uint8List bytes) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await tempFile.writeAsBytes(bytes);

      if (mounted) {
        setState(() {
          _avatarFile = tempFile;
          _currentImageBytes = null;
          _baseImage = null; // Reset
          _originalBytes = null; // Reset
        });
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Error saving cropped image: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de la sauvegarde de l'image: $e"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier mon profil")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar Section
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: _avatarFile != null
                            ? FileImage(_avatarFile!)
                            : (_currentAvatarUrl.isNotEmpty
                                      ? (_currentAvatarUrl.startsWith('http') ||
                                                _currentAvatarUrl.startsWith(
                                                  'https',
                                                )
                                            ? NetworkImage(
                                                '$_currentAvatarUrl?t=${DateTime.now().millisecondsSinceEpoch}',
                                              )
                                            : FileImage(
                                                File(_currentAvatarUrl),
                                              ))
                                      : null)
                                  as ImageProvider?,
                        child: _avatarFile == null && _currentAvatarUrl.isEmpty
                            ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.grey,
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Fields
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: "Prénom",
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre prénom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: "Nom",
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre nom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre email';
                  }
                  if (!value.contains('@')) {
                    return 'Veuillez entrer un email valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Enregistrer les modifications",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
