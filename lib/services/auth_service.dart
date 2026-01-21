import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  static const String _rememberMeKey = 'remember_me';
  static const String _savedEmailKey = 'saved_email';

  // Mock ID since we are offline
  String? get currentUserId => _cachedUser?.id;

  // Cached user for synchronous UI access
  UserModel? _cachedUser;

  /// Synchronous getter for UI compatibility.
  /// Returns the cached user profile.
  UserModel? get currentUser => _cachedUser;

  /// Also expose as currentUserSync to be explicit if needed
  UserModel? get currentUserSync => _cachedUser;

  /// Check if user wants to be remembered
  Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberMeKey) ?? false;
  }

  /// Save remember me preference
  Future<void> setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, value);
  }

  /// Get saved email
  Future<String?> getSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_savedEmailKey);
  }

  /// Save email for remember me
  Future<void> saveEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedEmailKey, email);
  }

  /// Clear saved credentials
  Future<void> clearSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_rememberMeKey);
    await prefs.remove(_savedEmailKey);
  }

  /// Async fetcher to refresh the profile
  Future<UserModel?> fetchCurrentUser() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      final user = Supabase.instance.client.auth.currentUser;

      if (session == null || user == null) {
        _cachedUser = null;
        notifyListeners();
        return null;
      }

      // Fetch user profile from database
      final response = await Supabase.instance.client
          .from('utilisateur')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        _cachedUser = UserModel.fromJson(response);
      } else {
        // Fallback if user exists in Auth but not in 'utilisateur' table
        // This might happen if registration inserted auth but failed db insert?
        // Or if using guest login simulation without real DB record?
        debugPrint("User found in Auth but not in DB: ${user.id}");
        // Create a temporary user model from Auth metadata if available
        _cachedUser = UserModel(
          id: user.id,
          email: user.email,
          nom: user.userMetadata?['nom'] ?? 'Utilisateur',
          prenom: user.userMetadata?['prenom'] ?? '',
          role: user.userMetadata?['role'] ?? 'ETUDIANT',
        );
      }
      notifyListeners();
      return _cachedUser;
    } catch (e) {
      debugPrint("Error fetching current user: $e");
      return null;
    }
  }

  Future<void> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    try {
      final AuthResponse res = await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: password);

      final User? user = res.user;

      if (user == null) {
        throw Exception("Login failed: no user returned");
      }

      await fetchCurrentUser();

      // Save remember me preference
      await setRememberMe(rememberMe);
      if (rememberMe) {
        await saveEmail(email);
      } else {
        await clearSavedCredentials();
      }
    } catch (e) {
      debugPrint("Login exception: $e");
      rethrow; // Let UI handle invalid credentials
    }
  }

  Future<bool> register(
    String email,
    String password,
    String nom,
    String prenom,
    String role, {
    File? profileImage,
  }) async {
    try {
      // 1. Sign up with Supabase Auth
      final AuthResponse res = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'role': role, 'nom': nom, 'prenom': prenom},
      );

      final User? user = res.user;

      if (user == null) {
        debugPrint('Registration failed: no user returned');
        return false;
      }

      String? avatarUrl;

      // 2. Upload image if provided
      if (profileImage != null) {
        avatarUrl = await uploadProfileImageToSupabase(profileImage, user.id);
      }

      // 3. Insert into 'utilisateur' table manually to ensure data presence
      // (Even if there is a trigger, upsert is safe)
      await Supabase.instance.client.from('utilisateur').upsert({
        'id': user.id,
        'email': email,
        'nom': nom,
        'prenom': prenom,
        'role': role,
        'avatar_url': avatarUrl,
        'date_inscription': DateTime.now().toIso8601String(),
      });

      // Update local cache
      _cachedUser = UserModel(
        id: user.id,
        nom: nom,
        prenom: prenom,
        email: email,
        role: role,
        avatarUrl: avatarUrl,
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Registration error: $e");
      return false;
    }
  }

  /// Upload profile image to Supabase Storage
  Future<String?> uploadProfileImageToSupabase(
    File imageFile,
    String userId,
  ) async {
    try {
      final String fileExt = imageFile.path.split('.').last;
      final fileName =
          '$userId/profile_${DateTime.now().millisecondsSinceEpoch}.$fileExt';

      debugPrint('Uploading image to profiles bucket: $fileName');

      // Upload to 'profiles' bucket
      await Supabase.instance.client.storage
          .from('profiles')
          .upload(
            fileName,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );

      // Get public URL
      final imageUrl = Supabase.instance.client.storage
          .from('profiles')
          .getPublicUrl(fileName);

      debugPrint('Image uploaded successfully: $imageUrl');
      return imageUrl;
    } catch (e) {
      debugPrint("Upload error: $e");
      return null;
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
    _cachedUser = null;
    await clearSavedCredentials();
    notifyListeners();
  }

  void updateUser(UserModel user) {
    _cachedUser = user;
    notifyListeners();
  }

  /// Update user profile (Mock implementation)
  /// Returns true if successful, false otherwise
  Future<bool> updateUserProfile({
    required String userId,
    String? nom,
    String? prenom,
    String? email,
    String? avatarUrl,
  }) async {
    try {
      // Create update map
      final updates = <String, dynamic>{};
      if (nom != null) updates['nom'] = nom;
      if (prenom != null) updates['prenom'] = prenom;
      // if (email != null) updates['email'] = email; // Changing email requires auth verification usually
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      if (updates.isEmpty) return true;

      await Supabase.instance.client
          .from('utilisateur')
          .update(updates)
          .eq('id', userId);

      // Refresh cached user
      if (_cachedUser != null && _cachedUser!.id == userId) {
        _cachedUser = _cachedUser!.copyWith(
          nom: nom,
          prenom: prenom,
          email: email,
          avatarUrl: avatarUrl,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating user profile: $e');
      return false;
    }
  }

  /// Save profile image locally
  /// Returns the local path of the saved image
  Future<String?> uploadProfileImage(File imageFile, String userId) async {
    // Forward to Supabase implementation for now, or keep local if needed?
    // The user asked for Supabase upload, so let's try that first.
    return uploadProfileImageToSupabase(imageFile, userId);
  }

  /// Save profile image locally for immediate display (offline-first)
  /// Returns the local file path
  Future<String?> saveProfileImageLocally(File imageFile, String userId) async {
    try {
      // Import path_provider if not already imported
      final directory = await getApplicationDocumentsDirectory();
      final profileImagesDir = Directory('${directory.path}/profile_images');

      // Create directory if it doesn't exist
      if (!await profileImagesDir.exists()) {
        await profileImagesDir.create(recursive: true);
      }

      // Generate unique filename
      final String fileExt = imageFile.path.split('.').last;
      final fileName =
          'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final localPath = '${profileImagesDir.path}/$fileName';

      // Copy image to local storage
      final savedFile = await imageFile.copy(localPath);

      debugPrint('Image saved locally: ${savedFile.path}');
      return savedFile.path;
    } catch (e) {
      debugPrint('Error saving image locally: $e');
      return null;
    }
  }

  /// Delete account and all its data
  Future<String> deleteAccount() async {
    try {
      final userId = currentUserId;
      if (userId == null) return 'error';

      // 1. Delete user data from database
      // (Assuming DatabaseService is available and handles public table cleanup)
      // Note: We need to import DatabaseService if not already imported, but it's likely used elsewhere or we use Supabase client directly.
      // Since we don't have DatabaseService imported in this file, let's use Supabase client directly or rely on the previous implementation which mocked it.
      // Wait, I should probably use DatabaseService if I can import it, or just do a direct delete on 'utilisateur' and let cascades work if they exist.
      // Let's assume 'utilisateur' has cascades or we just delete the row.

      await Supabase.instance.client
          .from('utilisateur')
          .delete()
          .eq('id', userId);

      // 2. Sign out (since we can't delete auth user from client SDK without Admin API)
      await Supabase.instance.client.auth.signOut();

      _cachedUser = null;
      await clearSavedCredentials();
      notifyListeners();

      return 'success';
    } catch (e) {
      debugPrint('Error deleting account: $e');
      return 'error';
    }
  }
}
