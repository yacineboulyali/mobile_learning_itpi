-- ============================================
-- Script SQL pour la Table Matière
-- ============================================

-- 1. Créer la table matiere (si elle n'existe pas)
CREATE TABLE IF NOT EXISTS matiere (
  id SERIAL PRIMARY KEY,
  code_matiere VARCHAR(50) UNIQUE NOT NULL,
  nom_matiere VARCHAR(100) NOT NULL,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Activer Row Level Security
ALTER TABLE matiere ENABLE ROW LEVEL SECURITY;

-- 3. Supprimer les anciennes politiques si elles existent
DROP POLICY IF EXISTS "Anyone can read subjects" ON matiere;
DROP POLICY IF EXISTS "Authenticated users can read subjects" ON matiere;

-- 4. Créer les politiques de sécurité

-- Politique: Tous les utilisateurs authentifiés peuvent lire les matières
CREATE POLICY "Authenticated users can read subjects"
  ON matiere
  FOR SELECT
  TO authenticated
  USING (true);

-- Politique: Seuls les enseignants peuvent ajouter des matières (optionnel)
-- Décommentez si vous voulez restreindre l'ajout de matières
-- CREATE POLICY "Teachers can insert subjects"
--   ON matiere
--   FOR INSERT
--   TO authenticated
--   WITH CHECK (
--     EXISTS (
--       SELECT 1 FROM utilisateur
--       WHERE id = auth.uid()
--       AND role = 'ENSEIGNANT'
--     )
--   );

-- 5. Insérer des matières par défaut
INSERT INTO matiere (code_matiere, nom_matiere, description) VALUES
  ('MATH', 'Mathématiques', 'Cours de mathématiques - Algèbre, géométrie, analyse'),
  ('PHYS', 'Physique', 'Cours de physique - Mécanique, thermodynamique, optique'),
  ('INFO', 'Informatique', 'Cours d''informatique - Programmation, algorithmes, bases de données'),
  ('HIST', 'Histoire', 'Cours d''histoire - Histoire ancienne, moderne et contemporaine'),
  ('FRAN', 'Français', 'Cours de français - Littérature, grammaire, expression écrite'),
  ('ANGL', 'Anglais', 'Cours d''anglais - Grammaire, vocabulaire, conversation'),
  ('CHIM', 'Chimie', 'Cours de chimie - Chimie organique, inorganique, analytique'),
  ('BIO', 'Biologie', 'Cours de biologie - Biologie cellulaire, génétique, écologie'),
  ('GEO', 'Géographie', 'Cours de géographie - Géographie physique et humaine'),
  ('PHILO', 'Philosophie', 'Cours de philosophie - Logique, éthique, métaphysique')
ON CONFLICT (code_matiere) DO NOTHING;

-- 6. Créer une fonction pour mettre à jour automatiquement updated_at
CREATE OR REPLACE FUNCTION update_matiere_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 7. Créer un trigger pour mettre à jour updated_at automatiquement
DROP TRIGGER IF EXISTS update_matiere_updated_at_trigger ON matiere;
CREATE TRIGGER update_matiere_updated_at_trigger
    BEFORE UPDATE ON matiere
    FOR EACH ROW
    EXECUTE FUNCTION update_matiere_updated_at();

-- 8. Créer des index pour améliorer les performances
CREATE INDEX IF NOT EXISTS idx_matiere_code ON matiere(code_matiere);
CREATE INDEX IF NOT EXISTS idx_matiere_nom ON matiere(nom_matiere);

-- ============================================
-- Vérifications
-- ============================================

-- Vérifier que la table existe
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name = 'matiere';

-- Vérifier les politiques RLS
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE tablename = 'matiere';

-- Compter les matières
SELECT COUNT(*) as total_matieres FROM matiere;

-- Afficher toutes les matières
SELECT id, code_matiere, nom_matiere, description, created_at
FROM matiere
ORDER BY nom_matiere;

-- ============================================
-- Requêtes Utiles
-- ============================================

-- Ajouter une nouvelle matière
-- INSERT INTO matiere (code_matiere, nom_matiere, description) VALUES
--   ('ECON', 'Économie', 'Cours d''économie - Microéconomie, macroéconomie');

-- Modifier une matière
-- UPDATE matiere 
-- SET description = 'Nouvelle description'
-- WHERE code_matiere = 'MATH';

-- Supprimer une matière (attention aux contraintes de clé étrangère!)
-- DELETE FROM matiere WHERE code_matiere = 'ECON';

-- Rechercher des matières
-- SELECT * FROM matiere WHERE nom_matiere ILIKE '%math%';

-- ============================================
-- Relation avec la table question
-- ============================================

-- Vérifier que la colonne matiere_id existe dans la table question
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'question' AND column_name = 'matiere_id';

-- Compter les questions par matière
SELECT 
  m.nom_matiere,
  COUNT(q.id) as nombre_questions
FROM matiere m
LEFT JOIN question q ON q.matiere_id = m.id
GROUP BY m.id, m.nom_matiere
ORDER BY nombre_questions DESC;

-- Trouver les matières sans questions
SELECT m.nom_matiere
FROM matiere m
LEFT JOIN question q ON q.matiere_id = m.id
WHERE q.id IS NULL;

-- ============================================
-- Notes Importantes
-- ============================================

/*
1. Assurez-vous que la table 'question' a une colonne 'matiere_id' qui référence 'matiere.id'
2. Les politiques RLS permettent à tous les utilisateurs authentifiés de lire les matières
3. Pour ajouter/modifier des matières, vous pouvez:
   - Utiliser le dashboard Supabase (Table Editor)
   - Exécuter des requêtes SQL directement
   - Créer une interface admin dans votre application
4. Si vous supprimez une matière, assurez-vous qu'aucune question ne l'utilise
   ou configurez une contrainte ON DELETE CASCADE/SET NULL
*/
