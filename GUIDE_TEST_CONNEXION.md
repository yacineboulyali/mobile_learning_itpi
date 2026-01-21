# 🧪 Guide de Test - Connexion Automatique

## ⚡ Test Rapide (2 minutes)

### Test 1: Inscription avec Connexion Auto

1. **Ouvrir l'application** (déjà lancée sur Chrome)

2. **Cliquer sur "Inscription"**

3. **Remplir le formulaire**:
   ```
   Nom: Test
   Prénom: Alice
   Rôle: Étudiant
   Email: alice.test@example.com
   Mot de passe: test123
   ```

4. **Cliquer sur "S'inscrire"**

5. **Vérifier**:
   - ✅ Message: "Bienvenue Alice ! Votre compte a été créé avec succès."
   - ✅ Message en vert
   - ✅ Redirection automatique vers l'application
   - ✅ Vous êtes sur l'onglet "Accueil"
   - ✅ Votre profil est visible (cliquer sur l'onglet "Profil")

### Test 2: Connexion Normale

1. **Se déconnecter**:
   - Aller sur l'onglet "Profil"
   - Cliquer sur "Se déconnecter"

2. **Cliquer sur "Connexion"**

3. **Entrer les identifiants**:
   ```
   Email: alice.test@example.com
   Mot de passe: test123
   ```

4. **Cliquer sur "Se connecter"**

5. **Vérifier**:
   - ✅ Message: "Bienvenue Alice ! Connexion établie."
   - ✅ Message en vert
   - ✅ Redirection automatique vers l'application
   - ✅ Vous êtes connecté

---

## 📋 Checklist Complète

### Inscription
- [ ] Formulaire d'inscription s'affiche
- [ ] Validation des champs fonctionne
- [ ] Inscription réussie
- [ ] Message de bienvenue personnalisé affiché
- [ ] Connexion automatique effectuée
- [ ] Redirection vers l'application
- [ ] Profil utilisateur créé

### Connexion
- [ ] Formulaire de connexion s'affiche
- [ ] Validation des champs fonctionne
- [ ] Connexion réussie
- [ ] Message de bienvenue personnalisé affiché
- [ ] Redirection vers l'application
- [ ] Profil utilisateur chargé

### Messages
- [ ] Message de bienvenue visible
- [ ] Couleur verte (succès)
- [ ] Durée appropriée (2 secondes)
- [ ] Prénom de l'utilisateur affiché
- [ ] Message disparaît automatiquement

### Navigation
- [ ] Redirection après 500ms
- [ ] Pas de clignotement
- [ ] Transition fluide
- [ ] Atterrissage sur l'onglet "Accueil"

---

## 🐛 Tests d'Erreur

### Test 3: Email Déjà Utilisé

1. **Essayer de s'inscrire avec le même email**:
   ```
   Email: alice.test@example.com
   ```

2. **Vérifier**:
   - ✅ Message d'erreur: "Cet email est peut-être déjà utilisé."
   - ✅ Message en rouge
   - ✅ Pas de redirection
   - ✅ Formulaire reste rempli

### Test 4: Mot de Passe Incorrect

1. **Essayer de se connecter avec un mauvais mot de passe**:
   ```
   Email: alice.test@example.com
   Mot de passe: wrong123
   ```

2. **Vérifier**:
   - ✅ Message d'erreur: "Email ou mot de passe incorrect."
   - ✅ Message en rouge
   - ✅ Pas de redirection
   - ✅ Formulaire reste rempli

---

## 📊 Résultats Attendus

### Inscription Réussie
```
1. Remplir formulaire
2. Cliquer "S'inscrire"
3. Voir "Bienvenue Alice ! Votre compte a été créé avec succès."
4. Attendre 500ms
5. Redirection vers l'application
6. Utilisateur connecté
```

### Connexion Réussie
```
1. Entrer identifiants
2. Cliquer "Se connecter"
3. Voir "Bienvenue Alice ! Connexion établie."
4. Attendre 500ms
5. Redirection vers l'application
6. Utilisateur connecté
```

---

## ⏱️ Temps de Test

- **Test 1 (Inscription)**: ~30 secondes
- **Test 2 (Connexion)**: ~20 secondes
- **Test 3 (Erreur email)**: ~15 secondes
- **Test 4 (Erreur password)**: ~15 secondes

**Total**: ~1 minute 20 secondes

---

## ✅ Validation

Si tous les tests passent:
- ✅ Connexion automatique fonctionne
- ✅ Messages de bienvenue s'affichent
- ✅ Redirection automatique opérationnelle
- ✅ Gestion d'erreurs robuste

**Fonctionnalité validée!** 🎉

---

## 🆘 En Cas de Problème

### Le message ne s'affiche pas
- Vérifier la console Chrome (F12)
- Vérifier que `mounted` est true
- Vérifier les logs Supabase

### Pas de redirection
- Vérifier que la connexion a réussi
- Vérifier les logs de navigation
- Vérifier que MainScreen existe

### Erreur de connexion auto
- Vérifier que l'email est confirmé dans Supabase
- Vérifier les politiques RLS
- Consulter [GUIDE_DESACTIVER_EMAIL_VERIFICATION.md](GUIDE_DESACTIVER_EMAIL_VERIFICATION.md)

---

**Bon test!** 🚀
