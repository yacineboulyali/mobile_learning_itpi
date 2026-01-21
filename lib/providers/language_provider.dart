import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  Locale _locale = const Locale('fr');

  LanguageProvider() {
    _loadLocale();
  }

  Locale get locale => _locale;

  Future<void> setLocale(Locale locale) async {
    if (_locale != locale) {
      _locale = locale;
      notifyListeners();
      await _saveLocale(locale);
    }
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final String? languageCode = prefs.getString('language_code');
    if (languageCode != null) {
      _locale = Locale(languageCode);
      notifyListeners();
    }
  }

  Future<void> _saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }

  // Simple Localization Map
  final Map<String, Map<String, String>> _localizedValues = {
    'fr': {
      'app_title': 'EduExchange',
      'home': 'Accueil',
      'search': 'Rechercher',
      'profile': 'Profil',
      'appearance': 'Apparence',
      'language': 'Langue',
      'system': 'Système',
      'light': 'Clair',
      'dark': 'Sombre',
      'logout': 'Se déconnecter',
      'questions': 'Questions',
      'answers': 'Réponses',
      'connexion': 'Connexion',
      'inscription': 'Inscription',
      'all': 'Tous',
      'students': 'Par étudiants',
      'teachers': 'Avec Prof',
      'student_mode': 'Mode Etudiant',
      'search_hint': 'Rechercher une question...',
      'no_questions': 'Aucune question trouvée.',
      'error_loading': 'Erreur de chargement: ',
      'all_subjects': 'Tous les sujets',
    },
    'en': {
      'app_title': 'EduExchange',
      'home': 'Home',
      'search': 'Search',
      'profile': 'Profile',
      'appearance': 'Appearance',
      'language': 'Language',
      'system': 'System',
      'light': 'Light',
      'dark': 'Dark',
      'logout': 'Logout',
      'questions': 'Questions',
      'answers': 'Answers',
      'connexion': 'Login',
      'inscription': 'Register',
      'all': 'All',
      'students': 'By Students',
      'teachers': 'With Teachers',
      'student_mode': 'Student Mode',
      'search_hint': 'Search for a question...',
      'no_questions': 'No questions found.',
      'error_loading': 'Error loading: ',
      'all_subjects': 'All Subjects',
    },
    'ar': {
      'app_title': 'EduExchange',
      'home': 'الرئيسية',
      'search': 'بحث',
      'profile': 'الملف الشخصي',
      'appearance': 'المظهر',
      'language': 'اللغة',
      'system': 'النظام',
      'light': 'فاتح',
      'dark': 'داكن',
      'logout': 'تسجيل خروج',
      'questions': 'أسئلة',
      'answers': 'إجابات',
      'connexion': 'دخول',
      'inscription': 'تسجيل',
      'all': 'الكل',
      'students': 'من الطلاب',
      'teachers': 'مع المعلمين',
      'student_mode': 'وضع الطالب',
      'search_hint': 'ابحث عن سؤال...',
      'no_questions': 'لم يتم العثور على أسئلة.',
      'error_loading': 'خطأ في التحميل: ',
      'all_subjects': 'كل المواضيع',
    },
    'es': {
      'app_title': 'EduExchange',
      'home': 'Inicio',
      'search': 'Buscar',
      'profile': 'Perfil',
      'appearance': 'Apariencia',
      'language': 'Idioma',
      'system': 'Sistema',
      'light': 'Claro',
      'dark': 'Oscuro',
      'logout': 'Cerrar sesión',
      'questions': 'Preguntas',
      'answers': 'Respuestas',
      'connexion': 'Iniciar sesión',
      'inscription': 'Registrarse',
      'all': 'Todos',
      'students': 'Por estudiantes',
      'teachers': 'Con profesores',
      'student_mode': 'Modo Estudiante',
      'search_hint': 'Buscar una pregunta...',
      'no_questions': 'No se encontraron preguntas.',
      'error_loading': 'Error al cargar: ',
      'all_subjects': 'Todos los temas',
    },
  };

  String getText(String key) {
    return _localizedValues[_locale.languageCode]?[key] ?? key;
  }
}
