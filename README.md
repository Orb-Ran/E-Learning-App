# NOVA Learning

Prototype Flutter mobile-first d’apprentissage, avec des espaces étudiant et
professeur. L’application est front-end uniquement : les comptes, inscriptions,
notifications et pièces jointes sont simulés localement et ne sont pas envoyés à
un serveur.

## Structure

- `lib/app.dart` : configuration, thème, langue et chaînes de l’application.
- `lib/auth.dart` : accueil, connexion et création de compte.
- `lib/student.dart` : navigation, catalogue, progression et profil étudiant.
- `lib/teacher.dart` : tableau de bord, profil et création de cours.
- `lib/course.dart` : modèle, catalogue en mémoire et détails d’un cours.
- `lib/main.dart` : point d’entrée et exports conservés pour les tests.

## Vérification

```sh
flutter analyze
flutter test
```
