-- ============================================
-- Script SQL pour Auto-Confirmer les Emails
-- ============================================

-- 1. Confirmer tous les emails non confirmés (utilisateurs existants)
UPDATE auth.users 
SET email_confirmed_at = NOW(),
    confirmed_at = NOW()
WHERE email_confirmed_at IS NULL;

-- 2. Vérifier les utilisateurs confirmés
SELECT 
  id,
  email,
  email_confirmed_at,
  confirmed_at,
  created_at
FROM auth.users
ORDER BY created_at DESC;

-- 3. Confirmer un email spécifique
-- UPDATE auth.users 
-- SET email_confirmed_at = NOW(),
--     confirmed_at = NOW()
-- WHERE email = 'email@example.com';

-- ============================================
-- Fonction pour Auto-Confirmer les Nouveaux Utilisateurs
-- ============================================

-- Créer une fonction qui confirme automatiquement les emails
CREATE OR REPLACE FUNCTION auto_confirm_user_email()
RETURNS TRIGGER AS $$
BEGIN
  -- Auto-confirmer l'email lors de la création
  NEW.email_confirmed_at = NOW();
  NEW.confirmed_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Créer un trigger sur la table auth.users
-- Note: Ceci nécessite des privilèges élevés et peut ne pas fonctionner
-- dans certaines configurations Supabase
DROP TRIGGER IF EXISTS auto_confirm_email_trigger ON auth.users;
CREATE TRIGGER auto_confirm_email_trigger
  BEFORE INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION auto_confirm_user_email();

-- ============================================
-- Alternative: Fonction RPC pour Confirmer un Email
-- ============================================

-- Créer une fonction RPC accessible depuis l'application
CREATE OR REPLACE FUNCTION confirm_user_email(user_email TEXT)
RETURNS BOOLEAN AS $$
BEGIN
  UPDATE auth.users
  SET email_confirmed_at = NOW(),
      confirmed_at = NOW()
  WHERE email = user_email
    AND email_confirmed_at IS NULL;
  
  RETURN FOUND;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Utilisation depuis Dart:
-- await supabase.rpc('confirm_user_email', params: {'user_email': email});

-- ============================================
-- Vérifications
-- ============================================

-- Compter les utilisateurs confirmés vs non confirmés
SELECT 
  COUNT(CASE WHEN email_confirmed_at IS NOT NULL THEN 1 END) as confirmed,
  COUNT(CASE WHEN email_confirmed_at IS NULL THEN 1 END) as not_confirmed,
  COUNT(*) as total
FROM auth.users;

-- Lister les utilisateurs non confirmés
SELECT 
  id,
  email,
  created_at,
  EXTRACT(EPOCH FROM (NOW() - created_at))/3600 as hours_since_creation
FROM auth.users
WHERE email_confirmed_at IS NULL
ORDER BY created_at DESC;

-- ============================================
-- Nettoyage (si nécessaire)
-- ============================================

-- Supprimer les utilisateurs non confirmés après 24h (optionnel)
-- DELETE FROM auth.users
-- WHERE email_confirmed_at IS NULL
--   AND created_at < NOW() - INTERVAL '24 hours';

-- ============================================
-- Notes Importantes
-- ============================================

/*
ATTENTION:
1. Ces scripts modifient directement la table auth.users
2. Certaines opérations nécessitent des privilèges élevés
3. Le trigger sur auth.users peut ne pas fonctionner selon votre plan Supabase
4. Pour la production, utilisez plutôt les paramètres Supabase Dashboard

RECOMMANDATION:
- Pour le développement: Utilisez ces scripts
- Pour la production: Configurez via Dashboard Supabase
  (Authentication → Settings → Disable email confirmations)

SÉCURITÉ:
- Désactiver la vérification email réduit la sécurité
- À utiliser uniquement en développement ou avec d'autres mesures de sécurité
- En production, gardez la vérification email activée
*/
