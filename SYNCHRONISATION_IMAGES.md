# 🔄 Synchronisation Images de Profil avec Supabase Storage

## Problème Identifié

Les images de profil ne s'affichent pas car :
1. Les URLs dans la table `utilisateur` sont null ou vides
2. Les images dans Storage ne sont pas liées aux utilisateurs

---

## ✅ Solution : Script SQL de Synchronisation

### Étape 1 : Vérifier les Images dans Storage

Allez dans **Supabase Dashboard > Storage > mobile_learning > profiles/**

Vous devriez voir des fichiers comme :
- `profile_user-id-1.jpg`
- `profile_user-id-2.jpg`
- etc.

---

### Étape 2 : Générer les URLs et Mettre à Jour la Base

Exécutez ce script SQL dans **SQL Editor** :

```sql
-- ============================================
-- SYNCHRONISATION DES IMAGES DE PROFIL
-- ============================================

-- 1. Voir les utilisateurs et leurs avatars actuels
SELECT id, nom, prenom, email, avatar_url 
FROM utilisateur 
ORDER BY nom;

-- 2. Mettre à jour les URLs pour les utilisateurs qui ont des images dans Storage
-- IMPORTANT: Remplacez 'VOTRE-PROJECT-REF' par votre vrai project reference
-- Vous le trouvez dans l'URL de votre projet Supabase

UPDATE utilisateur
SET avatar_url = 'https://VOTRE-PROJECT-REF.supabase.co/storage/v1/object/public/mobile_learning/profiles/profile_' || id || '.jpg'
WHERE EXISTS (
  SELECT 1 
  FROM storage.objects 
  WHERE bucket_id = 'mobile_learning' 
  AND name = 'profiles/profile_' || utilisateur.id || '.jpg'
);

-- 3. Vérifier les mises à jour
SELECT id, nom, prenom, avatar_url 
FROM utilisateur 
WHERE avatar_url IS NOT NULL;
```

---

### Étape 3 : Trouver Votre Project Reference

**Méthode 1 : Dans l'URL du Dashboard**
```
https://app.supabase.com/project/VOTRE-PROJECT-REF/...
                                 ^^^^^^^^^^^^^^^^
                                 Copiez cette partie
```

**Méthode 2 : Dans Settings**
```
Supabase Dashboard > Settings > API
Project URL: https://VOTRE-PROJECT-REF.supabase.co
                     ^^^^^^^^^^^^^^^^
```

---

### Étape 4 : Script Complet (Copier-Coller)

Remplacez `xxxxxxxxxxxxx` par votre project reference :

```sql
-- ============================================
-- SCRIPT COMPLET DE SYNCHRONISATION
-- ============================================

-- Remplacez xxxxxxxxxxxxx par votre project reference
DO $$
DECLARE
  project_ref TEXT := 'xxxxxxxxxxxxx'; -- ⚠️ REMPLACEZ ICI
  base_url TEXT;
BEGIN
  base_url := 'https://' || project_ref || '.supabase.co/storage/v1/object/public/mobile_learning/profiles/profile_';
  
  -- Mettre à jour tous les utilisateurs qui ont une image dans Storage
  UPDATE utilisateur
  SET avatar_url = base_url || id || '.jpg'
  WHERE EXISTS (
    SELECT 1 
    FROM storage.objects 
    WHERE bucket_id = 'mobile_learning' 
    AND name = 'profiles/profile_' || utilisateur.id || '.jpg'
  );
  
  RAISE NOTICE 'Synchronisation terminée. % utilisateurs mis à jour.', 
    (SELECT COUNT(*) FROM utilisateur WHERE avatar_url IS NOT NULL);
END $$;

-- Vérifier les résultats
SELECT 
  id, 
  nom, 
  prenom, 
  CASE 
    WHEN avatar_url IS NOT NULL THEN '✅ Image synchronisée'
    ELSE '❌ Pas d''image'
  END as statut,
  avatar_url
FROM utilisateur
ORDER BY nom;
```

---

## 🔍 Vérification

### Dans Supabase

**1. Vérifier Storage :**
```
Storage > mobile_learning > profiles/
✅ Voir les fichiers profile_xxx.jpg
```

**2. Vérifier Base de Données :**
```sql
SELECT id, nom, avatar_url FROM utilisateur WHERE avatar_url IS NOT NULL;
```

**Résultat attendu :**
```
id                  | nom    | avatar_url
--------------------+--------+------------------------------------------
abc-123-def-456     | John   | https://xxx.supabase.co/storage/.../profile_abc-123-def-456.jpg
```

---

### Dans l'Application

1. **Hot Reload** : Appuyez sur `r` dans le terminal
2. **Ouvrir une question**
3. ✅ Les photos de profil s'affichent
4. ✅ Les initiales s'affichent si pas de photo

---

## 🔄 Synchronisation Automatique Future

Pour que les nouvelles images soient automatiquement synchronisées, le code dans `AuthService.uploadProfileImage()` fait déjà ça :

```dart
// Dans auth_service.dart (déjà implémenté)
Future<String?> uploadProfileImage(File imageFile, String userId) async {
  // Upload vers Storage
  await _supabase.storage.from('mobile_learning').upload(path, imageFile);
  
  // Récupérer l'URL publique
  final String publicUrl = _supabase.storage
      .from('mobile_learning')
      .getPublicUrl(path);
  
  // ✅ Mettre à jour la base de données automatiquement
  await _supabase
      .from('utilisateur')
      .update({'avatar_url': publicUrl})
      .eq('id', userId);
  
  return publicUrl;
}
```

**Donc :** Les futures images uploadées seront automatiquement synchronisées ! ✅

---

## 🐛 Problèmes Courants

### Problème 1 : Images ne s'affichent toujours pas

**Cause :** Le bucket n'est pas public

**Solution :**
```
Storage > mobile_learning > Settings
Public bucket: ✅ ON
```

---

### Problème 2 : URL incorrecte

**Cause :** Mauvais project reference

**Solution :** Vérifier l'URL dans Settings > API

---

### Problème 3 : Images dans Storage mais pas dans la base

**Cause :** Le script SQL n'a pas été exécuté

**Solution :** Exécuter le script de synchronisation ci-dessus

---

## 📋 Checklist

- [ ] Trouver le project reference
- [ ] Remplacer dans le script SQL
- [ ] Exécuter le script
- [ ] Vérifier dans la base que les URLs sont remplies
- [ ] Hot reload l'app
- [ ] Vérifier que les photos s'affichent

---

## 💡 Alternative : Script Python

Si vous préférez, voici un script Python pour synchroniser :

```python
from supabase import create_client

# Configuration
SUPABASE_URL = "https://VOTRE-PROJECT-REF.supabase.co"
SUPABASE_KEY = "votre-anon-key"
PROJECT_REF = "VOTRE-PROJECT-REF"

supabase = create_client(SUPABASE_URL, SUPABASE_KEY)

# Lister les fichiers dans Storage
files = supabase.storage.from_('mobile_learning').list('profiles')

# Pour chaque fichier
for file in files:
    if file['name'].startswith('profile_') and file['name'].endswith('.jpg'):
        # Extraire l'user ID
        user_id = file['name'].replace('profile_', '').replace('.jpg', '')
        
        # Générer l'URL
        url = f"https://{PROJECT_REF}.supabase.co/storage/v1/object/public/mobile_learning/profiles/{file['name']}"
        
        # Mettre à jour la base
        supabase.table('utilisateur').update({
            'avatar_url': url
        }).eq('id', user_id).execute()
        
        print(f"✅ Synchronisé: {user_id}")

print("Terminé!")
```

---

## ✅ Résumé

### Actions Immédiates

1. **Trouver** votre project reference
2. **Exécuter** le script SQL
3. **Vérifier** dans la base
4. **Hot reload** l'app
5. **Tester** l'affichage

### Résultat Attendu

- ✅ Photos de profil s'affichent depuis Storage
- ✅ Initiales si pas de photo
- ✅ Synchronisation automatique pour les futures images

---

**🔄 Exécutez le script SQL pour synchroniser toutes les images ! 🔄**
