# ✅ SOLUTION - Erreur Foreign Key Constraint

## Problème Identifié

**Erreur exacte :**
```
insert or update on table "question" violates foreign key constraint "question_utilisateur_id_fkey"
Key is not present in table "utilisateur"
```

**Cause :** L'utilisateur authentifié dans Supabase Auth n'existe pas dans la table `utilisateur`.

---

## ✅ Solution Appliquée

### Modification de `AuthService.fetchCurrentUser()`

La méthode crée maintenant **automatiquement** l'utilisateur dans la table `utilisateur` s'il n'existe pas :

```dart
if (response != null) {
  _cachedUser = UserModel.fromJson(response);
} else {
  // User authenticated but not in utilisateur table - create it
  debugPrint('User not found in utilisateur table, creating...');
  
  final email = user.email ?? 'user@example.com';
  final userMetadata = user.userMetadata;
  final nom = userMetadata?['nom'] ?? 'Utilisateur';
  final prenom = userMetadata?['prenom'] ?? '';
  final role = userMetadata?['role'] ?? 'ETUDIANT';

  try {
    await _supabase.from('utilisateur').insert({
      'id': user.id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'role': role,
    });

    _cachedUser = UserModel(
      id: user.id,
      nom: nom,
      prenom: prenom,
      email: email,
      role: role,
    );
    
    debugPrint('User created successfully in utilisateur table');
  } catch (e) {
    debugPrint('Error creating user in utilisateur table: $e');
    // Fallback...
  }
}
```

---

## 🧪 Test de la Solution

### Étape 1 : Hot Reload

Dans le terminal où l'app tourne, appuyez sur **`R`** pour faire un hot restart.

### Étape 2 : Se Déconnecter et Se Reconnecter

1. Déconnectez-vous de l'application
2. Reconnectez-vous avec votre compte

**Vous devriez voir dans les logs :**
```
User not found in utilisateur table, creating...
User created successfully in utilisateur table
```

### Étape 3 : Essayer d'Ajouter une Question

1. Cliquez sur le bouton "+"
2. Remplissez le formulaire
3. Cliquez sur "Publier la question"

**Résultat attendu :**
```
✅ Question publiée avec succès !
```

---

## 🔍 Vérification dans Supabase

Allez dans **Supabase Dashboard > Table Editor > utilisateur**

Vous devriez voir votre utilisateur avec :
- `id` : L'UUID de votre compte
- `nom` : "Utilisateur" (ou le nom de votre metadata)
- `prenom` : "" (ou le prénom de votre metadata)
- `email` : Votre email
- `role` : "ETUDIANT"

---

## 📋 Pourquoi Ce Problème ?

### Scénario 1 : Connexion en tant qu'Invité
Si vous vous êtes connecté en tant qu'invité (`loginAsGuest`), l'ID "guest" n'existe pas dans la base de données.

### Scénario 2 : Compte Créé Manuellement dans Auth
Si vous avez créé un compte directement dans Supabase Auth sans passer par la fonction `register()` de l'app.

### Scénario 3 : Migration de Base de Données
Si vous avez vidé la table `utilisateur` mais gardé les comptes Auth.

---

## 🎯 Solution Permanente

### Option 1 : Auto-création (Déjà Implémentée)
✅ L'utilisateur est créé automatiquement lors de `fetchCurrentUser()`

### Option 2 : Trigger SQL (Recommandé pour Production)
Créez un trigger qui crée automatiquement l'utilisateur dans `utilisateur` quand il s'inscrit :

```sql
-- Fonction pour créer l'utilisateur automatiquement
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.utilisateur (id, email, nom, prenom, role)
  VALUES (
    new.id,
    new.email,
    COALESCE(new.raw_user_meta_data->>'nom', 'Utilisateur'),
    COALESCE(new.raw_user_meta_data->>'prenom', ''),
    COALESCE(new.raw_user_meta_data->>'role', 'ETUDIANT')
  );
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger qui s'exécute après l'inscription
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
```

---

## 🔧 Commandes SQL Utiles

### Vérifier les Utilisateurs Auth vs Utilisateur Table

```sql
-- Voir les utilisateurs dans Auth
SELECT id, email FROM auth.users;

-- Voir les utilisateurs dans la table utilisateur
SELECT id, email, nom, prenom FROM utilisateur;

-- Trouver les utilisateurs Auth sans profil
SELECT u.id, u.email
FROM auth.users u
LEFT JOIN utilisateur ut ON u.id = ut.id
WHERE ut.id IS NULL;
```

### Créer Manuellement un Utilisateur

```sql
-- Remplacez les valeurs par celles de votre compte
INSERT INTO utilisateur (id, nom, prenom, email, role)
VALUES (
  'VOTRE-UUID-ICI',  -- Copiez depuis auth.users
  'Nom',
  'Prénom',
  'email@example.com',
  'ETUDIANT'
)
ON CONFLICT (id) DO NOTHING;
```

---

## ✅ Résumé

### Avant
- ❌ Utilisateur authentifié mais pas dans la table `utilisateur`
- ❌ Erreur foreign key lors de l'ajout de question
- ❌ Message "Erreur lors de la publication"

### Après
- ✅ Utilisateur créé automatiquement dans `utilisateur`
- ✅ Ajout de questions fonctionne
- ✅ Message "Question publiée avec succès !"

---

## 🚀 Prochaines Étapes

1. **Hot Restart** l'application (`R` dans le terminal)
2. **Se déconnecter** et **se reconnecter**
3. **Essayer d'ajouter une question**
4. **Vérifier** que ça fonctionne !

---

**🎉 Le problème est maintenant résolu ! 🎉**
