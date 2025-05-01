# Guide pour rester dans le plan gratuit de Firebase

Ce document explique comment configurer l'application Crypto Alert pour rester dans les limites du plan gratuit de Firebase.

## Pourquoi ces changements?

Firebase Firestore a des limites strictes dans son plan gratuit (Spark):
- 1 GiB de stockage
- 50K lectures par jour
- 20K écritures par jour
- 20K suppressions par jour

Lorsque ces limites sont dépassées, Firebase vous invite à passer au plan Blaze (pay-as-you-go).

## Notre solution

Nous avons implémenté une stratégie hybride qui utilise:

1. **Firebase Realtime Database** au lieu de Firestore
   - Plan gratuit plus généreux (1GB de stockage)
   - Moins cher à l'échelle

2. **Mise en cache locale agressive**
   - Toutes les lectures passent d'abord par le cache local
   - Cache valide pendant 2 heures par défaut
   - Réduit considérablement les opérations de lecture/écriture distantes

3. **SharedPreferences pour les données non critiques**
   - Les alertes, préférences et certaines données utilisateur sont stockées localement
   - Les données importantes sont synchronisées avec la base de données distante quand possible

## Limites du plan gratuit de Firebase Realtime Database

- 1 GB de stockage
- 100 connexions simultanées
- 10 GB de transfert de données par mois

## Configuration et utilisation

1. L'application utilise automatiquement la stratégie optimisée.
2. Les données sont lues d'abord depuis le cache local.
3. Les mises à jour sont appliquées localement immédiatement, puis synchronisées en arrière-plan.
4. En cas d'échec de connexion, l'application continue de fonctionner avec les données en cache.

## Désactiver les fonctionnalités coûteuses

Certaines fonctionnalités peuvent consommer plus de ressources:

1. **Écoutes en temps réel**
   - Utilisez `listenToData()` avec parcimonie
   - Préférez les requêtes ponctuelles avec `getData()`

2. **Stockage d'images**
   - Limitez le téléchargement de photos de profil volumineuses
   - Les images sont stockées dans Firebase Storage (qui a son propre quota gratuit de 5GB)

## Surveillance de l'utilisation

Vous pouvez surveiller votre utilisation de Firebase:

1. Accédez à la [Console Firebase](https://console.firebase.google.com/)
2. Sélectionnez votre projet
3. Allez dans "Usage and billing" pour voir vos statistiques d'utilisation actuelles

## Que faire si vous atteignez les limites?

1. Augmentez la durée de validité du cache (`_cacheDuration` dans `DatabaseService`)
2. Réduisez la fréquence des mises à jour
3. Considérez l'utilisation complète hors ligne pour certaines fonctionnalités 