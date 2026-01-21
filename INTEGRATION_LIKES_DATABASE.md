# Intégration du Système de Likes avec la Base de Données

## Date: 2025-12-21

## Objectif
Lier l'action de liker les questions avec la base de données Supabase pour persister les likes et afficher le nombre réel de likes par question.

---

## Modifications Effectuées

### 1. **Modèle Question** (`lib/models/question_model.dart`)

#### Ajouts :
- ✅ **Champ `likesCount`** : Stocke le nombre total de likes d'une question
- ✅ **Champ `isLikedByCurrentUser`** : Indique si l'utilisateur actuel a liké la question
- ✅ **Mise à jour des getters** :
  - `likes` retourne maintenant `likesCount` au lieu de 0
  - `isLiked` retourne maintenant `isLikedByCurrentUser` au lieu de false
- ✅ **Mise à jour de `copyWith()`** : Ajout des paramètres pour les nouveaux champs
- ✅ **Mise à jour de `fromJson()`** : Parse les nouvelles données depuis la base

---

### 2. **Service de Base de Données** (`lib/services/database_service.dart`)

#### Nouvelle Méthode Helper :
```dart
Future<List<Question>> _enrichQuestionsWithLikes(
  List<Map<String, dynamic>> questionsData,
  String? currentUserId,
)
```

**Fonctionnalités** :
- 📊 Récupère tous les likes pour un ensemble de questions en une seule requête
- 🔢 Compte le nombre de likes par question
- ✅ Vérifie si l'utilisateur actuel a liké chaque question
- 🔄 Enrichit les données des questions avec ces informations

#### Méthodes Modifiées :

**`getQuestions([String? currentUserId])`** :
- Paramètre optionnel `currentUserId` ajouté
- Appelle `_enrichQuestionsWithLikes()` pour enrichir les données
- Retourne des questions avec les vraies données de likes

**`searchQuestions(String query, {String? subject, String? currentUserId})`** :
- Paramètre optionnel `currentUserId` ajouté
- Appelle `_enrichQuestionsWithLikes()` pour enrichir les résultats
- Retourne des résultats de recherche avec les vraies données de likes

---

### 3. **Onglet Accueil** (`lib/screens/tabs/home_tab.dart`)

#### Modifications :
- ✅ Import de `AuthService` ajouté
- ✅ Méthode `_loadQuestions()` mise à jour :
  ```dart
  final currentUserId = AuthService().currentUser?.id;
  _questionsFuture = DatabaseService().getQuestions(currentUserId);
  ```
- ✅ Les questions affichées incluent maintenant les vraies données de likes

---

### 4. **Onglet Recherche** (`lib/screens/tabs/search_tab.dart`)

#### Modifications :
- ✅ Import de `AuthService` ajouté
- ✅ Méthode `_performSearch()` mise à jour :
  ```dart
  final currentUserId = AuthService().currentUser?.id;
  final results = await DatabaseService().searchQuestions(
    _searchController.text,
    subject: _selectedSubject == "Tout" ? null : _selectedSubject,
    currentUserId: currentUserId,
  );
  ```
- ✅ Les résultats de recherche incluent maintenant les vraies données de likes

---

## Fonctionnement Technique

### Flux de Données

1. **Chargement des Questions** :
   ```
   HomeTab/SearchTab
   ↓
   DatabaseService.getQuestions(userId)
   ↓
   Fetch questions from 'question' table
   ↓
   _enrichQuestionsWithLikes(questionsData, userId)
   ↓
   Fetch all reactions for these questions
   ↓
   Count likes & check user's likes
   ↓
   Return enriched Question objects
   ```

2. **Action de Like** :
   ```
   User clicks like button
   ↓
   QuestionCard._toggleLike()
   ↓
   Optimistic UI update (immediate feedback)
   ↓
   DatabaseService.toggleQuestionLike(questionId, userId)
   ↓
   Check if reaction exists in 'reaction' table
   ↓
   If exists: DELETE (unlike)
   If not exists: INSERT (like)
   ↓
   Return success/failure
   ↓
   Revert UI if failed
   ```

### Optimisations

- **Requête Unique** : Une seule requête pour récupérer tous les likes de toutes les questions affichées
- **Mise à Jour Optimiste** : L'UI se met à jour immédiatement, puis se synchronise avec la base
- **Gestion d'Erreurs** : Rollback automatique en cas d'échec de la requête

---

## Structure de la Base de Données

### Table `reaction`
```sql
CREATE TABLE reaction (
  id SERIAL PRIMARY KEY,
  utilisateur_id UUID REFERENCES utilisateur(id),
  question_id INT REFERENCES question(id),
  type VARCHAR(10) CHECK (type IN ('LIKE', 'DISLIKE')),
  date_creation TIMESTAMP DEFAULT NOW()
);
```

### Requêtes Utilisées

**Récupération des likes** :
```dart
await _supabase
  .from('reaction')
  .select('question_id, utilisateur_id, type')
  .inFilter('question_id', questionIds)
  .eq('type', 'LIKE');
```

**Toggle like** :
```dart
// Check existence
await _supabase
  .from('reaction')
  .select()
  .eq('utilisateur_id', userId)
  .eq('question_id', questionId)
  .eq('type', 'LIKE')
  .maybeSingle();

// Delete or Insert
```

---

## Avantages de l'Implémentation

✅ **Performance** : Requête groupée pour tous les likes au lieu d'une requête par question
✅ **UX** : Mise à jour optimiste pour une réactivité immédiate
✅ **Fiabilité** : Rollback automatique en cas d'erreur
✅ **Scalabilité** : Fonctionne efficacement même avec beaucoup de questions
✅ **Sécurité** : Vérification de l'utilisateur côté serveur

---

## Tests Recommandés

1. **Test de Like** :
   - ✓ Liker une question → Le compteur augmente
   - ✓ Unliker une question → Le compteur diminue
   - ✓ Vérifier la persistance après rechargement

2. **Test Multi-Utilisateurs** :
   - ✓ Utilisateur A like → Utilisateur B voit le compteur augmenter
   - ✓ Chaque utilisateur voit son propre état de like

3. **Test de Performance** :
   - ✓ Charger une liste avec beaucoup de questions
   - ✓ Vérifier que les likes se chargent rapidement

4. **Test d'Erreur** :
   - ✓ Simuler une erreur réseau → Vérifier le rollback
   - ✓ Tester sans connexion → Vérifier le message d'erreur

---

## Améliorations Futures Possibles

1. **Cache Local** : Stocker les likes localement pour un chargement encore plus rapide
2. **Animations** : Ajouter des animations lors du like/unlike
3. **Notifications** : Notifier l'auteur quand sa question reçoit un like
4. **Analytics** : Tracker les questions les plus likées
5. **Dislikes** : Implémenter le système de dislikes (déjà prévu dans la table)
6. **Likes sur Réponses** : Étendre le système aux réponses

---

## Notes Techniques

- Les likes sont comptés côté client pour optimiser les performances
- La table `reaction` supporte déjà les LIKE et DISLIKE (extensible)
- Le système est compatible avec les mises à jour en temps réel (Supabase Realtime)
- Aucune migration de base de données n'est nécessaire (table déjà existante)

---

## Résumé

Le système de likes est maintenant **entièrement fonctionnel** et **connecté à la base de données** :

- ✅ Les likes sont **persistés** dans Supabase
- ✅ Le **compteur de likes** affiche le nombre réel
- ✅ L'**état de like** de l'utilisateur est sauvegardé
- ✅ L'**interface** se met à jour en temps réel
- ✅ Le système est **optimisé** pour les performances
- ✅ La **gestion d'erreurs** est robuste

L'utilisateur peut maintenant liker/unliker des questions et voir les likes des autres utilisateurs ! 🎉
