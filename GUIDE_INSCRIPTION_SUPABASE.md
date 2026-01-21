# Guide de Configuration et Test de l'Inscription Supabase

## ✅ Configuration Actuelle

Votre application est déjà configurée pour fonctionner avec Supabase:

### 1. Fichier `.env`
```
SUPABASE_URL=https://wxvhrqjaeanbfiuidulg.supabase.co
SUPABASE_ANON_KEY=sb_publishable_hASNsilKKy3PfpcSeY9UBg_54FUPAWD
```

### 2. Service d'Authentification (`lib/services/auth_service.dart`)
- ✅ Fonction `register()` implémentée
- ✅ Fonction `login()` implémentée  
- ✅ Fonction `logout()` implémentée
- ✅ Création automatique du profil utilisateur dans la table `utilisateur`

### 3. Écran de Connexion (`lib/screens/login_screen.dart`)
- ✅ Formulaire d'inscription avec validation
- ✅ Validation email (format)
- ✅ Validation mot de passe (minimum 6 caractères)
- ✅ Validation nom et prénom
- ✅ Sélection du rôle (ETUDIANT/ENSEIGNANT)
- ✅ Messages d'erreur détaillés

## 📋 Structure de la Table Supabase

Assurez-vous que votre table `utilisateur` dans Supabase a la structure suivante:

```sql
CREATE TABLE utilisateur (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  nom TEXT NOT NULL,
  prenom TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL CHECK (role IN ('ETUDIANT', 'ENSEIGNANT')),
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Activer Row Level Security
ALTER TABLE utilisateur ENABLE ROW LEVEL SECURITY;

-- Politique: Les utilisateurs peuvent lire leur propre profil
CREATE POLICY "Users can read own profile"
  ON utilisateur
  FOR SELECT
  USING (auth.uid() = id);

-- Politique: Les utilisateurs peuvent créer leur propre profil
CREATE POLICY "Users can insert own profile"
  ON utilisateur
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Politique: Les utilisateurs peuvent mettre à jour leur propre profil
CREATE POLICY "Users can update own profile"
  ON utilisateur
  FOR UPDATE
  USING (auth.uid() = id);
```

## 🧪 Comment Tester l'Inscription

### Sur Chrome (Actuellement en cours d'exécution)
1. L'application est déjà lancée sur Chrome
2. Cliquez sur l'onglet "Inscription"
3. Remplissez le formulaire:
   - Nom: Votre nom
   - Prénom: Votre prénom
   - Rôle: Choisissez ETUDIANT ou ENSEIGNANT
   - Email: Une adresse email valide
   - Mot de passe: Au moins 6 caractères
4. Cliquez sur "S'inscrire"
5. Si succès: Message vert "Inscription réussie !"
6. Vous serez automatiquement redirigé vers l'onglet "Connexion"
7. Connectez-vous avec vos identifiants

### Sur Android (Problème de build à résoudre)
Le build Android a actuellement un problème avec les plugins Kotlin/Java.
Solutions possibles:
- Utiliser Flutter Beta: `flutter channel beta && flutter upgrade`
- Ou continuer à développer sur Chrome/Web en attendant

## 🔍 Vérification dans Supabase

Après une inscription réussie:
1. Allez sur https://supabase.com/dashboard
2. Sélectionnez votre projet
3. Allez dans "Authentication" → "Users"
4. Vous devriez voir le nouvel utilisateur
5. Allez dans "Table Editor" → "utilisateur"
6. Vous devriez voir le profil créé avec nom, prénom, email, rôle

## 🐛 Gestion des Erreurs

L'application gère maintenant les erreurs suivantes:
- ❌ Champs vides
- ❌ Email invalide (pas de @)
- ❌ Mot de passe trop court (< 6 caractères)
- ❌ Email déjà utilisé
- ❌ Identifiants incorrects (connexion)
- ❌ Email non confirmé

## 📱 Prochaines Étapes

1. **Tester l'inscription sur Chrome** (maintenant)
2. **Vérifier dans Supabase** que les données sont bien créées
3. **Résoudre le problème Android** (optionnel, si vous voulez tester sur mobile)
4. **Ajouter la confirmation par email** (optionnel, dans Supabase Auth settings)
5. **Implémenter la réinitialisation du mot de passe** (optionnel)

## 🔧 Configuration Supabase Email (Optionnel)

Par défaut, Supabase envoie un email de confirmation. Pour désactiver:
1. Allez dans votre projet Supabase
2. Settings → Authentication
3. Désactivez "Enable email confirmations"

Ou configurez votre propre serveur SMTP pour les emails.
