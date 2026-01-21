# 🔍 Guide de Débogage - Erreur de Publication

## Problème : Erreur lors de la publication de questions

### 🛠️ Améliorations Apportées

#### 1. **Recherche de Matière Améliorée**

La méthode `addQuestion` essaie maintenant **3 méthodes** pour trouver la matière :

```dart
// 1. Recherche exacte par nom
var matiereRes = await _supabase
    .from('matiere')
    .select('id')
    .eq('nom_matiere', codeMatiere)
    .maybeSingle();

// 2. Si non trouvé, recherche par code
if (matiereRes == null) {
  matiereRes = await _supabase
      .from('matiere')
      .select('id')
      .eq('code_matiere', codeMatiere)
      .maybeSingle();
}

// 3. Si toujours non trouvé, recherche insensible à la casse
if (matiereRes == null) {
  matiereRes = await _supabase
      .from('matiere')
      .select('id')
      .ilike('nom_matiere', codeMatiere)
      .limit(1)
      .maybeSingle();
}
```

#### 2. **Logs de Débogage Détaillés**

```dart
debugPrint('Found matiere with id: $matiereId for: $codeMatiere');
debugPrint('Matiere not found for: $codeMatiere, using default');
debugPrint('Inserting question with matiere_id: $matiereId');
debugPrint('Question inserted successfully');
debugPrint('Error adding question: $e');
debugPrint('Stack trace: ${StackTrace.current}');
```

---

## 🔍 Comment Déboguer

### Étape 1 : Activer les Logs

Dans votre terminal, lancez l'app en mode debug :
```bash
flutter run --debug
```

### Étape 2 : Voir les Logs

Après avoir essayé d'ajouter une question, regardez les logs dans le terminal. Vous devriez voir :

**Si succès :**
```
Found matiere with id: 2 for: Mathématiques
Inserting question with matiere_id: 2
Question inserted successfully
```

**Si matière non trouvée :**
```
Matiere not found for: Mathématiques, using default
Inserting question with matiere_id: 1
Question inserted successfully
```

**Si erreur :**
```
Error finding matiere: [détails de l'erreur]
Inserting question with matiere_id: 1
Error adding question: [détails de l'erreur]
Stack trace: [trace complète]
```

---

## 🐛 Erreurs Courantes et Solutions

### Erreur 1 : "Foreign key violation"

**Message :**
```
Error adding question: Foreign key violation on matiere_id
```

**Cause :** La matière avec l'ID 1 n'existe pas dans la base de données.

**Solution :**
```sql
-- Vérifier les matières existantes
SELECT id, nom_matiere FROM matiere;

-- Créer une matière par défaut si nécessaire
INSERT INTO matiere (id, nom_matiere, code_matiere) 
VALUES (1, 'Général', 'GEN');
```

---

### Erreur 2 : "Column 'xxx' does not exist"

**Message :**
```
Error adding question: column "date_publication" of relation "question" does not exist
```

**Cause :** La colonne n'existe pas dans la table.

**Solution :**
```sql
-- Ajouter la colonne manquante
ALTER TABLE question 
ADD COLUMN IF NOT EXISTS date_publication TIMESTAMP DEFAULT NOW();

ALTER TABLE question 
ADD COLUMN IF NOT EXISTS est_resolue BOOLEAN DEFAULT FALSE;
```

---

### Erreur 3 : "Not null violation"

**Message :**
```
Error adding question: null value in column "xxx" violates not-null constraint
```

**Cause :** Un champ requis n'est pas fourni.

**Solution :**
Vérifier que tous les champs requis sont dans l'insert :
```dart
await _supabase.from('question').insert({
  'titre': title,                    // ✅
  'description_texte': description,  // ✅
  'utilisateur_id': userId,          // ✅
  'matiere_id': matiereId,          // ✅
  'date_publication': DateTime.now().toIso8601String(), // ✅
  'est_resolue': false,             // ✅
});
```

---

### Erreur 4 : "Permission denied"

**Message :**
```
Error adding question: new row violates row-level security policy
```

**Cause :** Les politiques RLS (Row Level Security) bloquent l'insertion.

**Solution :**
```sql
-- Vérifier les politiques RLS
SELECT * FROM pg_policies WHERE tablename = 'question';

-- Créer une politique pour permettre l'insertion
CREATE POLICY "Users can insert their own questions"
ON question FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = utilisateur_id);
```

---

### Erreur 5 : "User not authenticated"

**Message :**
```
Error adding question: JWT expired
```

**Cause :** L'utilisateur n'est plus authentifié.

**Solution :**
```dart
// Vérifier l'authentification avant d'ajouter
final user = _supabase.auth.currentUser;
if (user == null) {
  throw Exception('User not authenticated');
}
```

---

## 🧪 Tests de Diagnostic

### Test 1 : Vérifier la Connexion à Supabase

```dart
Future<void> testConnection() async {
  try {
    final response = await _supabase.from('matiere').select().limit(1);
    debugPrint('Connection OK: $response');
  } catch (e) {
    debugPrint('Connection ERROR: $e');
  }
}
```

### Test 2 : Vérifier les Matières

```dart
Future<void> testMatieres() async {
  try {
    final response = await _supabase.from('matiere').select();
    debugPrint('Matières disponibles: $response');
  } catch (e) {
    debugPrint('Error fetching matières: $e');
  }
}
```

### Test 3 : Vérifier l'Authentification

```dart
Future<void> testAuth() async {
  final user = _supabase.auth.currentUser;
  if (user != null) {
    debugPrint('User authenticated: ${user.id}');
  } else {
    debugPrint('User NOT authenticated');
  }
}
```

### Test 4 : Test d'Insertion Simple

```dart
Future<void> testInsert() async {
  try {
    await _supabase.from('question').insert({
      'titre': 'Test',
      'description_texte': 'Test description',
      'utilisateur_id': 'user-id-here',
      'matiere_id': 1,
      'date_publication': DateTime.now().toIso8601String(),
      'est_resolue': false,
    });
    debugPrint('Insert OK');
  } catch (e) {
    debugPrint('Insert ERROR: $e');
  }
}
```

---

## 📋 Checklist de Vérification

Avant de publier une question, vérifier :

- [ ] L'utilisateur est authentifié
- [ ] Le titre n'est pas vide
- [ ] La description n'est pas vide
- [ ] Une matière est sélectionnée
- [ ] La connexion Supabase fonctionne
- [ ] Les colonnes existent dans la table
- [ ] Les politiques RLS permettent l'insertion
- [ ] La matière par défaut (ID 1) existe

---

## 🔧 Commandes SQL Utiles

### Vérifier la Structure de la Table

```sql
-- Voir toutes les colonnes
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'question';
```

### Vérifier les Matières

```sql
-- Lister toutes les matières
SELECT id, nom_matiere, code_matiere FROM matiere;

-- Créer des matières de test
INSERT INTO matiere (nom_matiere, code_matiere) VALUES
  ('Mathématiques', 'MATH'),
  ('Physique', 'PHYS'),
  ('Informatique', 'INFO'),
  ('Chimie', 'CHIM'),
  ('Biologie', 'BIO');
```

### Vérifier les Questions

```sql
-- Voir les dernières questions
SELECT id, titre, matiere_id, utilisateur_id, date_publication 
FROM question 
ORDER BY date_publication DESC 
LIMIT 10;
```

---

## 💡 Conseils de Débogage

### 1. Utiliser Flutter DevTools

```bash
flutter pub global activate devtools
flutter pub global run devtools
```

### 2. Activer les Logs Supabase

```dart
// Dans main.dart
Supabase.initialize(
  url: supabaseUrl,
  anonKey: supabaseKey,
  debug: true, // Active les logs détaillés
);
```

### 3. Capturer les Erreurs Détaillées

```dart
try {
  await addQuestion(...);
} catch (e, stackTrace) {
  debugPrint('Error: $e');
  debugPrint('Stack: $stackTrace');
  // Afficher à l'utilisateur
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Erreur: ${e.toString()}')),
  );
}
```

---

## 🎯 Solution Rapide

Si vous avez toujours une erreur, essayez cette version simplifiée :

```dart
Future<bool> addQuestionSimple(
  String title,
  String description,
  String userId,
) async {
  try {
    await _supabase.from('question').insert({
      'titre': title,
      'description_texte': description,
      'utilisateur_id': userId,
      'matiere_id': 1, // Matière par défaut
    });
    return true;
  } catch (e) {
    debugPrint('Error: $e');
    return false;
  }
}
```

---

**🔍 Avec ces améliorations, vous devriez pouvoir identifier et résoudre l'erreur ! 🔍**
