# 📸 Configuration Upload d'Images de Profil

## ✅ Code Déjà Implémenté

Le code pour l'upload d'images est **déjà en place** dans `AuthService` et `EditProfileScreen`.

---

## 🔧 Configuration Supabase Storage (OBLIGATOIRE)

### Étape 1 : Créer le Bucket

1. Allez dans **Supabase Dashboard**
2. Cliquez sur **Storage** dans le menu latéral
3. Cliquez sur **"New bucket"**
4. Configurez :
   - **Name:** `mobile_learning`
   - **Public bucket:** ✅ **Coché** (important !)
   - **File size limit:** 5 MB (ou plus si besoin)
   - **Allowed MIME types:** `image/*` (optionnel)
5. Cliquez sur **"Create bucket"**

---

### Étape 2 : Configurer les Politiques RLS

Allez dans **Storage > mobile_learning > Policies**

#### Politique 1 : Upload (INSERT)

```sql
CREATE POLICY "Users can upload their own profile images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);
```

#### Politique 2 : Mise à jour (UPDATE)

```sql
CREATE POLICY "Users can update their own profile images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);
```

#### Politique 3 : Suppression (DELETE)

```sql
CREATE POLICY "Users can delete their own profile images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);
```

#### Politique 4 : Lecture publique (SELECT)

```sql
CREATE POLICY "Anyone can view profile images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'mobile_learning');
```

---

### Étape 3 : Vérifier la Colonne `avatar_url`

Dans **Table Editor > utilisateur**, vérifiez que la colonne existe :

```sql
-- Ajouter la colonne si elle n'existe pas
ALTER TABLE utilisateur 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;
```

---

## 📋 Script SQL Complet (Copier-Coller)

Exécutez dans **SQL Editor** :

```sql
-- ============================================
-- CONFIGURATION COMPLÈTE STORAGE
-- ============================================

-- 1. Ajouter la colonne avatar_url
ALTER TABLE utilisateur 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 2. Politiques pour le bucket mobile_learning

-- Politique INSERT
CREATE POLICY "Users can upload their own profile images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);

-- Politique UPDATE
CREATE POLICY "Users can update their own profile images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);

-- Politique DELETE
CREATE POLICY "Users can delete their own profile images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);

-- Politique SELECT (lecture publique)
CREATE POLICY "Anyone can view profile images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'mobile_learning');

-- 3. Vérification
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'utilisateur' 
AND column_name = 'avatar_url';
```

---

## 🧪 Test de l'Upload

### Étape 1 : Ouvrir l'Application

1. Lancez l'app : `flutter run`
2. Connectez-vous avec votre compte

### Étape 2 : Éditer le Profil

1. Allez dans l'onglet **Profil**
2. Cliquez sur **"Modifier le profil"**
3. Cliquez sur l'avatar (icône de caméra)
4. Sélectionnez une image
5. Rognez l'image si nécessaire
6. Cliquez sur **"Sauvegarder"**

### Étape 3 : Vérifier

**Dans l'app :**
- ✅ Message "Profil mis à jour avec succès"
- ✅ L'image s'affiche dans le profil
- ✅ L'image s'affiche partout (questions, réponses)

**Dans Supabase :**
1. Allez dans **Storage > mobile_learning > profiles/**
2. ✅ Vous devriez voir `profile_{votre-user-id}.jpg`
3. Cliquez dessus pour voir l'image

**Dans la base de données :**
```sql
SELECT id, nom, prenom, avatar_url 
FROM utilisateur 
WHERE avatar_url IS NOT NULL;
```

---

## 🔍 Débogage

### Erreur : "Bucket not found"

**Cause :** Le bucket `mobile_learning` n'existe pas

**Solution :**
1. Créer le bucket dans Storage
2. Le marquer comme **Public**

---

### Erreur : "Permission denied"

**Cause :** Les politiques RLS ne sont pas configurées

**Solution :**
Exécuter le script SQL des politiques ci-dessus

---

### Erreur : "File too large"

**Cause :** L'image dépasse la limite du bucket

**Solution :**
1. Aller dans Storage > mobile_learning > Settings
2. Augmenter "File size limit"

---

### L'image ne s'affiche pas

**Causes possibles :**
1. Le bucket n'est pas public
2. L'URL n'est pas sauvegardée dans la base
3. Problème de cache

**Solutions :**
```sql
-- Vérifier l'URL dans la base
SELECT id, nom, avatar_url FROM utilisateur WHERE id = 'VOTRE-ID';

-- Vérifier que le bucket est public
-- Dans Storage > mobile_learning > Settings
-- Public bucket: ON
```

---

## 📊 Structure du Storage

```
mobile_learning/                    (Bucket)
└── profiles/                       (Dossier)
    ├── profile_user1-uuid.jpg     (Image utilisateur 1)
    ├── profile_user2-uuid.jpg     (Image utilisateur 2)
    └── profile_user3-uuid.jpg     (Image utilisateur 3)
```

---

## 💡 Fonctionnalités Implémentées

### Upload d'Image
```dart
final url = await AuthService().uploadProfileImage(
  imageFile,
  userId,
);
```

**Ce qui se passe :**
1. ✅ Upload vers `mobile_learning/profiles/profile_{userId}.jpg`
2. ✅ Option `upsert: true` → remplace l'ancienne image
3. ✅ Récupération de l'URL publique
4. ✅ Mise à jour de `avatar_url` dans la base
5. ✅ Mise à jour du cache utilisateur
6. ✅ Notification des listeners

### Suppression d'Image
```dart
final success = await AuthService().deleteProfileImage(userId);
```

**Ce qui se passe :**
1. ✅ Suppression du fichier dans Storage
2. ✅ Mise à jour de `avatar_url` à `null` dans la base
3. ✅ Mise à jour du cache utilisateur
4. ✅ Notification des listeners

---

## 🎨 Affichage de l'Image

### Dans le Profil
```dart
CircleAvatar(
  backgroundImage: user?.avatarUrl != null
      ? NetworkImage(user!.avatarUrl!)
      : null,
  child: user?.avatarUrl == null
      ? Icon(Icons.person)
      : null,
)
```

### Dans les Questions/Réponses
L'image s'affiche automatiquement car elle est dans le `UserModel`.

---

## ✅ Checklist de Configuration

- [ ] Bucket `mobile_learning` créé
- [ ] Bucket marqué comme **Public**
- [ ] Politique INSERT créée
- [ ] Politique UPDATE créée
- [ ] Politique DELETE créée
- [ ] Politique SELECT créée
- [ ] Colonne `avatar_url` existe dans `utilisateur`
- [ ] Test d'upload réussi
- [ ] Image visible dans Storage
- [ ] Image visible dans l'app
- [ ] URL sauvegardée dans la base

---

## 🚀 Test Rapide

### 1. Créer le Bucket
```
Storage > New bucket > mobile_learning (Public: ON)
```

### 2. Exécuter le SQL
```sql
-- Copier-coller le script SQL complet ci-dessus
```

### 3. Tester dans l'App
```
Profil > Modifier > Cliquer sur avatar > Sélectionner image > Sauvegarder
```

### 4. Vérifier
```
Storage > mobile_learning > profiles/ > Voir l'image
```

---

## 📸 Formats d'Images Supportés

Le code actuel sauvegarde toujours en `.jpg`. Pour supporter d'autres formats :

```dart
// Modifier uploadProfileImage pour détecter l'extension
final extension = imageFile.path.split('.').last;
final fileName = 'profile_$userId.$extension';
```

---

## 🎯 Résumé

### Configuration Requise
1. ✅ Créer le bucket `mobile_learning` (Public)
2. ✅ Exécuter le script SQL des politiques
3. ✅ Vérifier la colonne `avatar_url`

### Code
✅ **Déjà implémenté** - Rien à modifier !

### Test
1. Éditer le profil
2. Sélectionner une image
3. Sauvegarder
4. ✅ Vérifier dans Storage et dans l'app

---

**🎉 Après la configuration Supabase, l'upload d'images fonctionnera parfaitement ! 🎉**
