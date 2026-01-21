# 🚀 Guide Rapide - Upload d'Images (5 minutes)

## ✅ Le Code est Déjà Prêt !

Vous n'avez **rien à coder**. Il suffit de configurer Supabase.

---

## 📋 3 Étapes Simples

### 1️⃣ Créer le Bucket (1 minute)

**Dans Supabase Dashboard :**

```
Storage → New bucket
├─ Name: mobile_learning
├─ Public bucket: ✅ COCHÉ (IMPORTANT !)
└─ Create bucket
```

---

### 2️⃣ Exécuter le SQL (2 minutes)

**Dans SQL Editor, copier-coller :**

```sql
-- Ajouter la colonne
ALTER TABLE utilisateur ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- Politiques
CREATE POLICY "Users can upload their own profile images"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'mobile_learning' AND (storage.foldername(name))[1] = 'profiles');

CREATE POLICY "Users can update their own profile images"
ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'mobile_learning' AND (storage.foldername(name))[1] = 'profiles');

CREATE POLICY "Users can delete their own profile images"
ON storage.objects FOR DELETE TO authenticated
USING (bucket_id = 'mobile_learning' AND (storage.foldername(name))[1] = 'profiles');

CREATE POLICY "Anyone can view profile images"
ON storage.objects FOR SELECT TO public
USING (bucket_id = 'mobile_learning');
```

---

### 3️⃣ Tester (2 minutes)

**Dans l'application :**

```
1. Profil → Modifier le profil
2. Cliquer sur l'avatar (icône caméra)
3. Sélectionner une image
4. Rogner si besoin
5. Sauvegarder
```

**Résultat attendu :**
```
✅ "Profil mis à jour avec succès"
✅ L'image s'affiche dans le profil
✅ L'image apparaît dans Storage > mobile_learning > profiles/
```

---

## 🔍 Vérification Rapide

### Dans Supabase Storage
```
Storage → mobile_learning → profiles/
└─ profile_{votre-id}.jpg ✅
```

### Dans la Base de Données
```sql
SELECT nom, prenom, avatar_url FROM utilisateur WHERE avatar_url IS NOT NULL;
```

---

## ⚠️ Problèmes Courants

### "Bucket not found"
→ Créer le bucket `mobile_learning`

### "Permission denied"
→ Exécuter le script SQL des politiques

### "Bucket must be public"
→ Storage > mobile_learning > Settings > Public bucket: ON

---

## ✅ Checklist Ultra-Rapide

- [ ] Bucket `mobile_learning` créé et **PUBLIC**
- [ ] Script SQL exécuté
- [ ] Test d'upload réussi

---

**🎉 C'est tout ! En 5 minutes, l'upload d'images fonctionne ! 🎉**

Pour plus de détails : [`CONFIGURATION_UPLOAD_IMAGES.md`](CONFIGURATION_UPLOAD_IMAGES.md)
