# Améliorations : Suppression de Compte et Inscription

## 1. Suppression de Compte

Une nouvelle option "**Zone de danger**" a été ajoutée dans l'onglet Profil (`ProfileTab`), tout en bas de la page.

### Fonctionnalités :
- 🗑️ Bouton **"Supprimer mon compte"** en rouge/
- ⚠️ Boîte de dialogue de confirmation expliquant que l'action est irréversible.
- 🔄 Suppression de l'entrée dans la table `utilisateur` de Supabase.
- 🖼️ Suppression de l'avatar s'il existe.
- 🚪 Déconnexion automatique après suppression.

*Note : La suppression complète du compte Supabase Auth nécessite généralement une fonction serveur (Edge Function) pour des raisons de sécurité. L'implémentation actuelle supprime toutes les données utilisateur de l'application et déconnecte la session.*

## 2. Inscription et Réinscription

Le flux d'inscription dans `LoginScreen` a été amélioré pour mieux gérer les cas de réinscription (notamment après une suppression de compte).

### Changements :
- ✅ **Message de succès** : Affiche désormais "Inscription bien effectuée" au lieu du message par défaut.
- 🔄 **Connexion Automatique** : Tente de connecter l'utilisateur immédiatement après l'inscription.
- 🛠️ **Gestion "Email déjà utilisé"** : 
  - Si l'inscription échoue car l'email existe déjà (cas typique de réinscription après suppression partielle), l'application tente automatiquement de **connecter** l'utilisateur avec le mot de passe fourni.
  - Si cette connexion réussit, le message **"Inscription bien effectuée (Connexion établie)"** s'affiche, offrant une expérience fluide à l'utilisateur.
  - Si le mot de passe est incorrect, le message d'erreur standard "Cet email est déjà utilisé" s'affiche.

## Fichiers Modifiés

- `lib/services/auth_service.dart` : Ajout de la méthode `deleteAccount()`.
- `lib/screens/tabs/profile_tab.dart` : Ajout de l'interface de suppression de compte.
- `lib/screens/login_screen.dart` : Mise à jour des messages et de la logique d'inscription.
