# Guide de Test - Système de Likes

## 🧪 Comment Tester le Système de Likes

### Prérequis
- Application Flutter compilée et en cours d'exécution
- Connexion à la base de données Supabase active
- Au moins 2 comptes utilisateurs pour tester les interactions

---

## Test 1 : Like d'une Question

### Étapes :
1. **Ouvrir l'application** et se connecter avec un compte utilisateur
2. **Aller à l'onglet Accueil** (Home)
3. **Trouver une question** dans la liste
4. **Observer le compteur de likes** (icône ❤️ avec un nombre)
5. **Cliquer sur l'icône de like**

### Résultats Attendus :
- ✅ L'icône devient rouge (❤️ plein)
- ✅ Le compteur augmente de 1
- ✅ L'animation est fluide (mise à jour optimiste)
- ✅ Après rechargement de la page, le like est toujours présent

---

## Test 2 : Unlike d'une Question

### Étapes :
1. **Trouver une question** que vous avez déjà likée (icône rouge)
2. **Cliquer à nouveau sur l'icône de like**

### Résultats Attendus :
- ✅ L'icône devient grise (❤️ vide)
- ✅ Le compteur diminue de 1
- ✅ Après rechargement, le unlike est persisté

---

## Test 3 : Likes Multi-Utilisateurs

### Étapes :
1. **Utilisateur A** : Se connecter et liker une question
2. **Noter le compteur** (ex: 5 likes)
3. **Se déconnecter**
4. **Utilisateur B** : Se connecter avec un autre compte
5. **Trouver la même question**
6. **Observer le compteur**

### Résultats Attendus :
- ✅ Le compteur affiche 6 likes (5 + 1 de l'utilisateur A)
- ✅ L'icône est grise pour l'utilisateur B (il n'a pas encore liké)
- ✅ L'utilisateur B peut liker indépendamment

---

## Test 4 : Persistance des Likes

### Étapes :
1. **Liker plusieurs questions**
2. **Fermer complètement l'application**
3. **Redémarrer l'application**
4. **Vérifier les questions likées**

### Résultats Attendus :
- ✅ Toutes les questions likées ont l'icône rouge
- ✅ Les compteurs affichent les bons nombres
- ✅ Aucune perte de données

---

## Test 5 : Recherche avec Likes

### Étapes :
1. **Aller à l'onglet Recherche**
2. **Rechercher un mot-clé**
3. **Observer les résultats**

### Résultats Attendus :
- ✅ Les questions dans les résultats affichent les compteurs de likes
- ✅ Les likes de l'utilisateur sont correctement affichés
- ✅ On peut liker/unliker depuis les résultats de recherche

---

## Test 6 : Gestion d'Erreurs

### Étapes :
1. **Activer le mode avion** (simuler une perte de connexion)
2. **Essayer de liker une question**

### Résultats Attendus :
- ✅ L'UI se met à jour optimistiquement
- ✅ Après quelques secondes, l'UI revient à l'état précédent (rollback)
- ✅ Aucun crash de l'application

---

## Test 7 : Performance

### Étapes :
1. **Charger une page avec beaucoup de questions** (10+)
2. **Observer le temps de chargement**
3. **Scroller dans la liste**

### Résultats Attendus :
- ✅ Les likes se chargent rapidement (< 2 secondes)
- ✅ Pas de lag lors du scroll
- ✅ Une seule requête pour tous les likes (vérifier dans les logs)

---

## Test 8 : Statistiques du Profil

### Étapes :
1. **Liker plusieurs questions**
2. **Aller à l'onglet Profil**
3. **Observer les statistiques**

### Résultats Attendus :
- ✅ Le nombre de questions affiche le bon compteur
- ✅ Le nombre de réponses affiche le bon compteur
- ✅ Les statistiques se mettent à jour après actions

---

## 🐛 Débogage

### Vérifier les Logs
```dart
// Dans database_service.dart, les logs suivants devraient apparaître :
debugPrint('Error enriching questions with likes: $e');
debugPrint('Error toggling like: $e');
```

### Vérifier la Base de Données
```sql
-- Compter les likes d'une question
SELECT COUNT(*) FROM reaction 
WHERE question_id = 1 AND type = 'LIKE';

-- Voir tous les likes d'un utilisateur
SELECT * FROM reaction 
WHERE utilisateur_id = 'user-uuid' AND type = 'LIKE';
```

### Vérifier le Réseau
- Ouvrir les DevTools Flutter
- Onglet "Network" pour voir les requêtes Supabase
- Vérifier qu'il n'y a qu'une seule requête pour les likes

---

## ✅ Checklist de Test Complète

- [ ] Like d'une question fonctionne
- [ ] Unlike d'une question fonctionne
- [ ] Les compteurs sont corrects
- [ ] Les likes persistent après rechargement
- [ ] Multi-utilisateurs fonctionne
- [ ] Recherche affiche les likes
- [ ] Gestion d'erreurs (mode avion)
- [ ] Performance acceptable
- [ ] Statistiques du profil correctes
- [ ] Pas de crash
- [ ] Pas de lag

---

## 🎯 Scénario de Test Complet

### Scénario : "Journée d'un Étudiant"

1. **Matin** : L'étudiant se connecte et browse les questions
2. **Il like** 3 questions intéressantes
3. **Il pose** une nouvelle question
4. **Midi** : Il revient et voit que sa question a reçu 2 likes
5. **Il répond** à une question qu'il avait likée
6. **Après-midi** : Il recherche un sujet spécifique
7. **Il like** une question dans les résultats
8. **Il va sur son profil** et voit ses statistiques
9. **Soir** : Il unlike une question qu'il avait likée le matin
10. **Il se déconnecte** et tout est sauvegardé

### Résultat Attendu :
Toutes les actions sont persistées et l'expérience est fluide sans aucun bug.

---

## 📊 Métriques de Succès

- **Temps de chargement** : < 2 secondes pour charger les likes
- **Réactivité** : Mise à jour UI < 100ms (optimiste)
- **Fiabilité** : 100% de persistance des likes
- **Performance** : Pas de lag même avec 50+ questions

---

## 🚀 Prochaines Étapes

Si tous les tests passent :
1. ✅ Déployer en production
2. ✅ Monitorer les performances
3. ✅ Collecter les retours utilisateurs
4. ✅ Implémenter les améliorations futures

Si des tests échouent :
1. ❌ Vérifier les logs d'erreur
2. ❌ Déboguer le code concerné
3. ❌ Re-tester après correction
4. ❌ Documenter le bug et la solution
