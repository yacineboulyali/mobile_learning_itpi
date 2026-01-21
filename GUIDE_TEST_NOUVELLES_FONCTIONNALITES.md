# Guide de Test - Nouvelles Fonctionnalités

## 🧪 Tests à Effectuer

### 1. Test de la Bannière Hors Ligne

#### Objectif
Vérifier que la bannière d'alerte s'affiche correctement quand l'appareil est hors ligne.

#### Étapes
1. Lancer l'application
2. Activer le mode avion OU désactiver le WiFi et les données mobiles
3. **Résultat attendu** : Une bannière rouge apparaît en haut de l'écran avec le message "Pas de connexion Internet"
4. Réactiver la connexion
5. **Résultat attendu** : La bannière disparaît automatiquement

#### Points à vérifier
- ✅ La bannière apparaît sur tous les onglets (Accueil, Recherche, Profil)
- ✅ Le message est clair et visible
- ✅ La bannière disparaît quand la connexion revient
- ✅ Pas de crash ou d'erreur

---

### 2. Test de la Barre de Progression d'Upload

#### Objectif
Vérifier que la barre de progression s'affiche lors de l'upload d'une image de profil.

#### Étapes
1. Aller dans l'onglet **Profil**
2. Cliquer sur le bouton **Modifier** (icône crayon)
3. Cliquer sur l'avatar pour changer la photo
4. Sélectionner une image depuis la galerie
5. Ajuster et recadrer l'image
6. Cliquer sur **Valider**
7. Remplir les autres champs si nécessaire
8. Cliquer sur **Enregistrer les modifications**
9. **Résultat attendu** : 
   - Une dialog apparaît avec "Téléchargement de l'image..."
   - Une barre de progression se remplit de 0% à 100%
   - Le pourcentage s'affiche
   - Ensuite, le message change pour "Mise à jour du profil..."
   - Un message de succès apparaît

#### Points à vérifier
- ✅ La barre de progression est visible
- ✅ Le pourcentage s'affiche correctement
- ✅ L'image est bien uploadée sur Supabase
- ✅ L'avatar est mis à jour dans l'interface
- ✅ Message de succès affiché

---

### 3. Test de Synchronisation du Profil

#### Objectif
Vérifier que les modifications du profil sont bien sauvegardées dans la base de données et synchronisées.

#### Étapes - Partie 1 : Modification
1. Aller dans l'onglet **Profil**
2. Noter les informations actuelles (nom, prénom, email)
3. Cliquer sur **Modifier**
4. Changer le **prénom** (par exemple : "Alice" → "Alice Marie")
5. Changer le **nom** (par exemple : "Dupont" → "Dupont-Martin")
6. Cliquer sur **Enregistrer les modifications**
7. **Résultat attendu** : Message "Profil mis à jour avec succès" en vert

#### Étapes - Partie 2 : Vérification de la synchronisation
8. Revenir à l'onglet **Profil**
9. **Résultat attendu** : Les nouvelles informations sont affichées
10. Fermer complètement l'application
11. Relancer l'application
12. Aller dans l'onglet **Profil**
13. **Résultat attendu** : Les modifications sont toujours présentes

#### Étapes - Partie 3 : Vérification dans Supabase (optionnel)
14. Se connecter au dashboard Supabase
15. Aller dans la table `utilisateur`
16. Trouver l'utilisateur modifié
17. **Résultat attendu** : Les champs `nom` et `prenom` sont mis à jour

#### Points à vérifier
- ✅ Les modifications sont sauvegardées
- ✅ Les modifications persistent après redémarrage
- ✅ Les données sont bien dans Supabase
- ✅ Pas de données en cache obsolètes

---

### 4. Test de Rechargement Automatique

#### Objectif
Vérifier que le profil se recharge automatiquement depuis la base de données.

#### Étapes
1. Modifier le profil depuis un autre appareil OU directement dans Supabase
2. Sur l'appareil de test, changer d'onglet (aller sur Accueil)
3. Revenir sur l'onglet **Profil**
4. **Résultat attendu** : Les nouvelles données apparaissent automatiquement

#### Points à vérifier
- ✅ Le profil se recharge à chaque ouverture de l'onglet
- ✅ Les statistiques (nombre de questions/réponses) sont à jour
- ✅ L'avatar est bien synchronisé

---

### 5. Test de Gestion d'Erreurs

#### Objectif
Vérifier que l'application gère correctement les erreurs.

#### Test 5.1 : Upload sans connexion
1. Désactiver la connexion Internet
2. Essayer de modifier le profil et changer l'image
3. **Résultat attendu** : Message d'erreur clair

#### Test 5.2 : Modification sans connexion
1. Désactiver la connexion Internet
2. Essayer de modifier le nom/prénom
3. **Résultat attendu** : Message d'erreur "Erreur lors de la mise à jour du profil"

#### Points à vérifier
- ✅ Messages d'erreur clairs et en français
- ✅ Pas de crash de l'application
- ✅ L'utilisateur peut réessayer après rétablissement de la connexion

---

## 📊 Checklist Complète

### Fonctionnalités
- [ ] Bannière hors ligne s'affiche correctement
- [ ] Bannière disparaît quand la connexion revient
- [ ] Barre de progression visible lors de l'upload
- [ ] Pourcentage affiché correctement (0-100%)
- [ ] Image uploadée sur Supabase Storage
- [ ] Profil mis à jour dans la base de données
- [ ] Synchronisation automatique au chargement
- [ ] Statistiques à jour

### Interface Utilisateur
- [ ] Design cohérent avec le reste de l'app
- [ ] Messages en français
- [ ] Animations fluides
- [ ] Pas de bugs visuels

### Performance
- [ ] Pas de ralentissement
- [ ] Upload rapide des images
- [ ] Rechargement fluide du profil

### Robustesse
- [ ] Gestion des erreurs réseau
- [ ] Gestion des erreurs d'upload
- [ ] Pas de crash
- [ ] Données persistantes

---

## 🐛 Problèmes Connus à Surveiller

1. **Barre de progression** : La progression est simulée car Supabase ne fournit pas de progression en temps réel
2. **Cache d'images** : Les images peuvent être mises en cache par Flutter, nécessitant parfois un redémarrage complet
3. **Connectivité** : Sur certains émulateurs, la détection de connectivité peut ne pas fonctionner correctement

---

## 📝 Notes pour le Développeur

- Le service `ConnectivityService` est un singleton qui surveille en permanence la connexion
- Les images sont stockées dans le bucket `mobile_learning/profiles/` sur Supabase
- Le profil est rechargé à chaque `initState()` du `ProfileTab`
- La méthode `updateUserProfile()` met à jour sélectivement les champs modifiés
