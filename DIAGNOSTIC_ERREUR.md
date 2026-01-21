# 🔍 DIAGNOSTIC - Erreur de Publication

## Étapes de Diagnostic

### 1️⃣ Vérifier les Logs de l'Application

Lancez l'application en mode debug et regardez les logs :

```bash
flutter run --debug
```

Essayez d'ajouter une question et **copiez tous les logs** qui apparaissent dans le terminal.

Vous devriez voir quelque chose comme :
```
=== Starting addQuestion ===
Title: Mon titre
Description: Ma description
CodeMatiere: Mathématiques
UserId: abc-123
Searching for matiere: Mathématiques
Found matiere with id: 2
Inserting question with matiere_id: 2
=== Question inserted successfully ===
```

OU en cas d'erreur :
```
=== ERROR adding question ===
Error: [MESSAGE D'ERREUR ICI]
Type: [TYPE D'ERREUR]
Stack trace: [TRACE COMPLÈTE]
```

---

### 2️⃣ Vérifier la Structure de la Table dans Supabase

Allez dans **Supabase Dashboard > Table Editor > question**

Vérifiez que la table a ces colonnes :

| Colonne | Type | Nullable | Default |
|---------|------|----------|---------|
| id | int8 | NO | auto |
| titre | text | NO | - |
| description_texte | text | NO | - |
| utilisateur_id | uuid | NO | - |
| matiere_id | int8 | NO | - |
| date_publication | timestamp | YES | now() |
| est_resolue | boolean | YES | false |

---

### 3️⃣ Test Direct dans Supabase SQL Editor

Exécutez cette requête pour tester l'insertion :

```sql
-- Test 1: Vérifier que la table existe
SELECT * FROM question LIMIT 1;

-- Test 2: Vérifier les matières
SELECT id, nom_matiere FROM matiere;

-- Test 3: Test d'insertion manuelle
INSERT INTO question (titre, description_texte, utilisateur_id, matiere_id)
VALUES ('Test', 'Test description', 'VOTRE-USER-ID-ICI', 1)
RETURNING *;
```

**Si l'insertion manuelle échoue**, notez le message d'erreur exact.

---

### 4️⃣ Vérifier les Politiques RLS

Dans **Supabase Dashboard > Authentication > Policies > question**

Vérifiez qu'il existe une politique permettant l'insertion :

```sql
-- Voir les politiques actuelles
SELECT * FROM pg_policies WHERE tablename = 'question';

-- Si aucune politique n'existe, créez-en une
CREATE POLICY "Enable insert for authenticated users"
ON question FOR INSERT
TO authenticated
WITH CHECK (true);
```

---

### 5️⃣ Vérifier l'Authentification

Dans le code, ajoutez ce test avant d'ajouter une question :

```dart
// Dans new_question_screen.dart, avant l'appel à addQuestion
final user = Supabase.instance.client.auth.currentUser;
debugPrint('Current user: ${user?.id}');
debugPrint('User email: ${user?.email}');

if (user == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Vous devez être connecté')),
  );
  return;
}
```

---

## 🔧 Solutions Possibles

### Solution 1 : Problème de Politique RLS

Si l'erreur mentionne "policy" ou "permission denied" :

```sql
-- Désactiver temporairement RLS pour tester
ALTER TABLE question DISABLE ROW LEVEL SECURITY;

-- Tester l'ajout de question

-- Si ça fonctionne, réactiver et créer la bonne politique
ALTER TABLE question ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can insert their own questions"
ON question FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = utilisateur_id);
```

---

### Solution 2 : Problème de Foreign Key

Si l'erreur mentionne "foreign key" :

```sql
-- Vérifier que la matière existe
SELECT * FROM matiere WHERE id = 1;

-- Si elle n'existe pas, la créer
INSERT INTO matiere (id, nom_matiere, code_matiere)
VALUES (1, 'Général', 'GEN');
```

---

### Solution 3 : Problème de Type UUID

Si l'erreur mentionne "invalid input syntax for type uuid" :

Le `userId` n'est pas au bon format. Vérifiez :

```dart
debugPrint('UserId type: ${userId.runtimeType}');
debugPrint('UserId value: $userId');
```

---

### Solution 4 : Problème de Colonne Manquante

Si l'erreur mentionne "column does not exist" :

```sql
-- Ajouter les colonnes manquantes
ALTER TABLE question ADD COLUMN IF NOT EXISTS titre TEXT;
ALTER TABLE question ADD COLUMN IF NOT EXISTS description_texte TEXT;
ALTER TABLE question ADD COLUMN IF NOT EXISTS utilisateur_id UUID;
ALTER TABLE question ADD COLUMN IF NOT EXISTS matiere_id INTEGER;
```

---

## 📋 Checklist de Vérification Complète

- [ ] L'application est lancée en mode debug
- [ ] Les logs s'affichent dans le terminal
- [ ] La table `question` existe dans Supabase
- [ ] La table a toutes les colonnes requises
- [ ] La matière avec ID 1 existe
- [ ] Les politiques RLS permettent l'insertion
- [ ] L'utilisateur est authentifié
- [ ] Le userId est au format UUID valide

---

## 🎯 Action Immédiate

**Faites ceci maintenant :**

1. Lancez `flutter run --debug`
2. Essayez d'ajouter une question
3. **Copiez TOUS les logs** du terminal
4. Partagez-les pour qu'on puisse voir l'erreur exacte

Les logs contiendront le message d'erreur précis qui nous dira exactement quel est le problème.

---

## 💡 Script SQL de Diagnostic Complet

Exécutez ce script dans Supabase SQL Editor :

```sql
-- ============================================
-- SCRIPT DE DIAGNOSTIC COMPLET
-- ============================================

-- 1. Vérifier la structure de la table
SELECT 
    column_name, 
    data_type, 
    is_nullable, 
    column_default
FROM information_schema.columns
WHERE table_name = 'question'
ORDER BY ordinal_position;

-- 2. Vérifier les matières
SELECT id, nom_matiere, code_matiere FROM matiere;

-- 3. Vérifier les politiques RLS
SELECT 
    schemaname, 
    tablename, 
    policyname, 
    permissive, 
    roles, 
    cmd, 
    qual, 
    with_check
FROM pg_policies
WHERE tablename = 'question';

-- 4. Vérifier si RLS est activé
SELECT 
    tablename, 
    rowsecurity
FROM pg_tables
WHERE tablename = 'question';

-- 5. Test d'insertion (remplacez VOTRE-USER-ID)
-- INSERT INTO question (titre, description_texte, utilisateur_id, matiere_id)
-- VALUES ('Test Diagnostic', 'Description test', 'VOTRE-USER-ID', 1)
-- RETURNING *;
```

---

**🔍 Partagez les résultats de ce diagnostic pour identifier le problème exact ! 🔍**
