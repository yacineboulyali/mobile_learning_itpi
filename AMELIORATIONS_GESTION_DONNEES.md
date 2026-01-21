# Améliorations : Gestion des Questions et Suppression de Compte

Ce document détaille les ajouts permettant aux utilisateurs de gérer leurs propres questions et d'assurer une suppression complète de leurs données lors de la fermeture de leur compte.

## 1. Gestion des Questions Utilisateur ("Mes Questions")

Une nouvelle fonctionnalité a été ajoutée pour permettre aux utilisateurs de retrouver facilement toutes les questions qu'ils ont posées.

### Fonctionnalités :
- 📋 **Liste dédiée** : Un nouvel écran "Mes Questions" (`UserQuestionsScreen`) liste toutes les questions créées par l'utilisateur connecté.
- 🔗 **Accès Facile** : Un bouton "Voir mes questions" a été ajouté dans l'onglet Profil (`ProfileTab`), sous les statistiques.
- ✏️ **Modification** : Depuis la liste, l'utilisateur peut accéder aux détails pour modifier la question.
- 🗑️ **Suppression Rapide** : Chaque question dans la liste dispose d'un menu contextuel (trois points) permettant de la supprimer directement, avec une confirmation de sécurité.
- 🔄 **Synchronisation** : Les modifications et suppressions sont immédiatement répercutées dans la base de données et l'affichage est rafraîchi.

## 2. Suppression de Compte Sécurisée (Cascade)

La suppression de compte a été renforcée pour garantir qu'aucune donnée orpheline ne reste dans la base de données.

### Fonctionnalités :
- 🧹 **Nettoyage Complet** : La méthode `deleteAccount` appelle désormais `deleteAllUserData` avant de supprimer l'utilisateur.
- ⛓️ **Suppression en Cascade Manuelle** :
    1.  Suppression de toutes les **réactions** (likes) de l'utilisateur.
    2.  Suppression de tous les **commentaires** de l'utilisateur.
    3.  Suppression de toutes les **réponses** de l'utilisateur.
    4.  Suppression de toutes les **questions** de l'utilisateur (ce qui entraînera la suppression des réponses/commentaires liés à ces questions si la cascade est configurée, sinon elles sont supprimées).
    5.  Suppression de l'avatar et du profil utilisateur.

Cela assure que lorsqu'un utilisateur décide de partir, toutes ses traces (questions posées, réponses données) sont effacées conformément à la demande.

## Fichiers Modifiés

- `lib/services/database_service.dart` : Ajout de `getUserQuestions` et `deleteAllUserData`.
- `lib/services/auth_service.dart` : Intégration de `deleteAllUserData` dans le processus de suppression.
- `lib/screens/tabs/profile_tab.dart` : Ajout du bouton "Voir mes questions".
- `lib/screens/user_questions_screen.dart` : Création du nouvel écran de gestion des questions.
