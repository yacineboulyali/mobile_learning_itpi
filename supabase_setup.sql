-- ============================================
-- Script de Configuration Supabase pour EduExchange
-- ============================================

-- 1. Créer la table utilisateur (si elle n'existe pas déjà)
CREATE TABLE IF NOT EXISTS utilisateur (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nom TEXT NOT NULL,
  prenom TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL CHECK (role IN ('ETUDIANT', 'ENSEIGNANT')),
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Activer Row Level Security (RLS)
ALTER TABLE utilisateur ENABLE ROW LEVEL SECURITY;

-- 3. Supprimer les anciennes politiques si elles existent
DROP POLICY IF EXISTS "Users can read own profile" ON utilisateur;
DROP POLICY IF EXISTS "Users can insert own profile" ON utilisateur;
DROP POLICY IF EXISTS "Users can update own profile" ON utilisateur;
DROP POLICY IF EXISTS "Users can read all profiles" ON utilisateur;

-- 4. Créer les politiques de sécurité

-- Politique: Les utilisateurs peuvent lire tous les profils (pour voir les autres utilisateurs)
CREATE POLICY "Users can read all profiles"
  ON utilisateur
  FOR SELECT
  TO authenticated
  USING (true);

-- Politique: Les utilisateurs peuvent créer leur propre profil lors de l'inscription
CREATE POLICY "Users can insert own profile"
  ON utilisateur
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

-- Politique: Les utilisateurs peuvent mettre à jour leur propre profil uniquement
CREATE POLICY "Users can update own profile"
  ON utilisateur
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- 5. Créer une fonction pour mettre à jour automatiquement updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 6. Créer un trigger pour mettre à jour updated_at automatiquement
DROP TRIGGER IF EXISTS update_utilisateur_updated_at ON utilisateur;
CREATE TRIGGER update_utilisateur_updated_at
    BEFORE UPDATE ON utilisateur
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 7. Créer des index pour améliorer les performances
CREATE INDEX IF NOT EXISTS idx_utilisateur_email ON utilisateur(email);
CREATE INDEX IF NOT EXISTS idx_utilisateur_role ON utilisateur(role);

-- 8. Vérifier que les autres tables existent (optionnel, selon votre schéma)
-- Si vous avez d'autres tables comme matiere, question, reponse, etc.
-- Ajoutez-les ici avec leurs politiques RLS

-- ============================================
-- Configuration de l'authentification Supabase
-- ============================================

-- Pour désactiver la confirmation par email (développement uniquement):
-- Allez dans: Dashboard → Authentication → Settings
-- Désactivez "Enable email confirmations"

-- Pour la production, gardez la confirmation email activée
-- et configurez votre serveur SMTP dans les paramètres

-- ============================================
-- Test de la configuration
-- ============================================

-- Vérifier que la table existe
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name = 'utilisateur';

-- Vérifier les politiques RLS
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE tablename = 'utilisateur';

-- Compter les utilisateurs (devrait être 0 au début)
SELECT COUNT(*) as total_users FROM utilisateur;
