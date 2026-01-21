# 🔧 Solution Alternative - Création Manuelle de l'Utilisateur

## Solution Rapide : SQL Direct

### Étape 1 : Récupérer l'ID de l'Utilisateur Actuel

Dans **Supabase Dashboard > SQL Editor**, exécutez :

```sql
-- Voir tous les utilisateurs authentifiés
SELECT id, email, created_at 
FROM auth.users 
ORDER BY created_at DESC;
```

**Copiez l'ID (UUID)** de votre utilisateur.

---

### Étape 2 : Créer l'Utilisateur dans la Table `utilisateur`

Remplacez `VOTRE-UUID-ICI` par l'ID copié à l'étape 1 :

```sql
-- Créer l'utilisateur dans la table utilisateur
INSERT INTO utilisateur (id, nom, prenom, email, role)
VALUES (
  'VOTRE-UUID-ICI',  -- ⚠️ Remplacez par votre UUID
  'Votre Nom',       -- Changez si vous voulez
  'Votre Prénom',    -- Changez si vous voulez
  'votre.email@example.com',  -- Votre vrai email
  'ETUDIANT'         -- Ou 'ENSEIGNANT'
)
ON CONFLICT (id) DO UPDATE SET
  nom = EXCLUDED.nom,
  prenom = EXCLUDED.prenom,
  email = EXCLUDED.email,
  role = EXCLUDED.role;
```

---

### Étape 3 : Vérifier

```sql
-- Vérifier que l'utilisateur existe maintenant
SELECT id, nom, prenom, email, role 
FROM utilisateur 
WHERE id = 'VOTRE-UUID-ICI';
```

---

### Étape 4 : Tester dans l'App

**Sans redémarrer l'app**, essayez d'ajouter une question.

✅ **Ça devrait fonctionner immédiatement !**

---

## 🎯 Solution Automatique : Trigger SQL

Pour que **tous les futurs utilisateurs** soient créés automatiquement :

```sql
-- 1. Créer la fonction
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.utilisateur (id, email, nom, prenom, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'nom', 'Utilisateur'),
    COALESCE(NEW.raw_user_meta_data->>'prenom', ''),
    COALESCE(NEW.raw_user_meta_data->>'role', 'ETUDIANT')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Créer le trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW 
  EXECUTE FUNCTION public.handle_new_user();

-- 3. Créer les utilisateurs existants
INSERT INTO utilisateur (id, email, nom, prenom, role)
SELECT 
  u.id,
  u.email,
  COALESCE(u.raw_user_meta_data->>'nom', 'Utilisateur'),
  COALESCE(u.raw_user_meta_data->>'prenom', ''),
  COALESCE(u.raw_user_meta_data->>'role', 'ETUDIANT')
FROM auth.users u
LEFT JOIN utilisateur ut ON u.id = ut.id
WHERE ut.id IS NULL
ON CONFLICT (id) DO NOTHING;
```

---

## 📋 Script Complet (Copier-Coller)

```sql
-- ============================================
-- SOLUTION COMPLÈTE - COPIER-COLLER
-- ============================================

-- 1. Voir vos utilisateurs Auth
SELECT id, email, created_at FROM auth.users ORDER BY created_at DESC;

-- 2. Créer TOUS les utilisateurs manquants automatiquement
INSERT INTO utilisateur (id, email, nom, prenom, role)
SELECT 
  u.id,
  u.email,
  'Utilisateur',
  '',
  'ETUDIANT'
FROM auth.users u
LEFT JOIN utilisateur ut ON u.id = ut.id
WHERE ut.id IS NULL
ON CONFLICT (id) DO NOTHING;

-- 3. Vérifier que ça a fonctionné
SELECT 
  u.id, 
  u.email, 
  ut.nom, 
  ut.prenom, 
  ut.role
FROM auth.users u
JOIN utilisateur ut ON u.id = ut.id
ORDER BY u.created_at DESC;

-- 4. Créer le trigger pour les futurs utilisateurs
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.utilisateur (id, email, nom, prenom, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'nom', 'Utilisateur'),
    COALESCE(NEW.raw_user_meta_data->>'prenom', ''),
    COALESCE(NEW.raw_user_meta_data->>'role', 'ETUDIANT')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW 
  EXECUTE FUNCTION public.handle_new_user();
```

---

## ✅ Avantages de Cette Solution

### Solution SQL Manuelle
- ✅ **Immédiat** - Pas besoin de redémarrer l'app
- ✅ **Simple** - Juste copier-coller le SQL
- ✅ **Sûr** - Vous contrôlez exactement ce qui est créé

### Solution Trigger
- ✅ **Automatique** - Fonctionne pour tous les futurs utilisateurs
- ✅ **Côté serveur** - Pas de code Flutter nécessaire
- ✅ **Fiable** - Garanti par la base de données

---

## 🎯 Quelle Solution Choisir ?

### Pour Tester Maintenant (Rapide)
→ **Script Complet** ci-dessus (2 minutes)

### Pour Production (Recommandé)
→ **Trigger SQL** + garder la modification de `AuthService` comme backup

---

## 🚀 Action Immédiate

1. Allez dans **Supabase Dashboard > SQL Editor**
2. Copiez-collez le **Script Complet**
3. Cliquez sur **Run**
4. Essayez d'ajouter une question dans l'app

**Ça devrait fonctionner immédiatement ! ✅**

---

**💡 Cette solution est plus rapide car elle ne nécessite aucun changement de code ni redémarrage !**
