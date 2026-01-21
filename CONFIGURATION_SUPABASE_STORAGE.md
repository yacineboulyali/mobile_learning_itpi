# ⚙️ Guide de Configuration - Supabase Storage

## Configuration du Bucket pour les Images de Profil

### 📋 Étapes à Suivre

#### 1. Créer le Bucket dans Supabase

1. **Aller dans Supabase Dashboard**
   - Ouvrir votre projet Supabase
   - Cliquer sur "Storage" dans le menu latéral

2. **Créer un nouveau bucket**
   - Cliquer sur "New bucket"
   - Nom du bucket : `mobile_learning`
   - Type : **Public** (pour permettre l'accès aux URLs)
   - Cliquer sur "Create bucket"

---

#### 2. Configurer les Politiques de Sécurité (RLS)

**Aller dans Storage > mobile_learning > Policies**

##### Politique 1 : Upload (INSERT)
```sql
CREATE POLICY "Users can upload their own profile images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);
```

##### Politique 2 : Mise à jour (UPDATE)
```sql
CREATE POLICY "Users can update their own profile images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);
```

##### Politique 3 : Suppression (DELETE)
```sql
CREATE POLICY "Users can delete their own profile images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'mobile_learning' 
  AND (storage.foldername(name))[1] = 'profiles'
);
```

##### Politique 4 : Lecture publique (SELECT)
```sql
CREATE POLICY "Anyone can view profile images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'mobile_learning');
```

---

#### 3. Vérifier la Colonne avatar_url

**Aller dans Table Editor > utilisateur**

Vérifier que la colonne `avatar_url` existe. Si non, l'ajouter :

```sql
ALTER TABLE utilisateur 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;
```

---

### ✅ Vérification de la Configuration

#### Test 1 : Créer le Bucket
```bash
# Dans Supabase Dashboard
Storage > New Bucket
Name: mobile_learning
Public: Yes
```

#### Test 2 : Tester l'Upload
1. Lancer l'application
2. Se connecter
3. Aller dans Éditer le profil
4. Sélectionner une image
5. Sauvegarder
6. ✅ Vérifier dans Storage > mobile_learning > profiles/

#### Test 3 : Vérifier l'URL
1. Dans Storage, cliquer sur l'image uploadée
2. Copier l'URL publique
3. Ouvrir l'URL dans un navigateur
4. ✅ L'image devrait s'afficher

---

### 🔧 Structure Attendue

```
Supabase Dashboard
├── Storage
│   └── mobile_learning (bucket)
│       └── profiles/
│           ├── profile_user1_id.jpg
│           ├── profile_user2_id.jpg
│           └── profile_user3_id.jpg
│
└── Table Editor
    └── utilisateur
        ├── id (UUID)
        ├── nom (TEXT)
        ├── prenom (TEXT)
        ├── email (TEXT)
        ├── role (TEXT)
        └── avatar_url (TEXT) ← Doit exister
```

---

### 🐛 Dépannage

#### Erreur : "Bucket not found"
**Solution :** Vérifier que le bucket `mobile_learning` existe et est public

#### Erreur : "Permission denied"
**Solution :** Vérifier que les politiques RLS sont bien configurées

#### Erreur : "Column avatar_url does not exist"
**Solution :** Ajouter la colonne avec la commande SQL ci-dessus

#### L'image ne s'affiche pas
**Solution :** 
1. Vérifier que le bucket est public
2. Vérifier l'URL dans la base de données
3. Vérifier les politiques de lecture

---

### 📝 Commandes SQL Complètes

```sql
-- 1. Ajouter la colonne avatar_url si elle n'existe pas
ALTER TABLE utilisateur 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 2. Créer les politiques pour le storage
-- (À exécuter dans Storage > Policies, pas dans SQL Editor)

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
```

---

### ✅ Checklist de Configuration

- [ ] Bucket `mobile_learning` créé
- [ ] Bucket configuré en mode Public
- [ ] Politique INSERT créée
- [ ] Politique UPDATE créée
- [ ] Politique DELETE créée
- [ ] Politique SELECT créée
- [ ] Colonne `avatar_url` existe dans la table `utilisateur`
- [ ] Test d'upload réussi
- [ ] Image visible dans le Storage
- [ ] URL publique accessible

---

### 🚀 Après la Configuration

Une fois la configuration terminée :

1. **Tester l'upload** :
   ```
   App > Login > Profile > Edit Profile > Select Image > Save
   ```

2. **Vérifier dans Supabase** :
   ```
   Storage > mobile_learning > profiles/ > Voir l'image
   ```

3. **Vérifier dans la base** :
   ```sql
   SELECT id, nom, prenom, avatar_url 
   FROM utilisateur 
   WHERE avatar_url IS NOT NULL;
   ```

---

**🎉 Configuration terminée ! L'upload d'images est maintenant fonctionnel ! 🎉**
