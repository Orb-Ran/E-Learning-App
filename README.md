# NOVA Learning

Application d’apprentissage avec espaces étudiant et professeur.

## Structure

- `frontEnd/` : application Flutter et ses projets de plateformes.
- `backend/` : API HTTP écrite en Dart sans framework, avec modèles, contrôleurs,
  services et stockage MySQL.

L’API expose l’inscription et la connexion (`/api/auth`), le profil (`/api/me`),
le catalogue et la publication de cours (`/api/courses`), les inscriptions
étudiant (`/api/courses/{id}/enroll`, `/api/me/courses`) et les statistiques
professeur (`/api/teacher/summary`). Les leçons terminées sont enregistrées par
inscription et alimentent la progression du cours. Les enseignants peuvent
joindre des PDF (25 Mo maximum) et des vidéos MP4, WebM ou MOV (200 Mo maximum) ;
les fichiers sont stockés dans `MEDIA_STORAGE_PATH` et accessibles uniquement
aux étudiants inscrits et à l’enseignant propriétaire. Les mots de passe sont
stockés avec Argon2id et les sessions utilisent des jetons opaques.

## Démarrer le backend

1. Créez la base et un utilisateur MySQL avec les droits nécessaires :

   ```sql
   CREATE DATABASE nova_learning CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   CREATE USER 'nova'@'127.0.0.1' IDENTIFIED BY 'change-me';
   GRANT ALL PRIVILEGES ON nova_learning.* TO 'nova'@'127.0.0.1';
   ```

2. Depuis `backend/`, copiez `.env.example` vers `.env`, renseignez les
   paramètres MySQL, puis lancez :

   ```sh
   dart pub get
   dart run bin/server.dart
   ```

   Configurez aussi `MEDIA_STORAGE_PATH` vers un dossier persistant et
   accessible en écriture au processus Dart.

   Les tables sont créées au démarrage et le catalogue initial est inséré s’il
   manque. Le serveur écoute par défaut sur `0.0.0.0:8080`. Pour un déploiement,
   configurez TLS MySQL (`MYSQL_SECURE=true`), le HTTPS de l’API et une politique
   CORS limitée à votre domaine.

   La récupération de clé publique MySQL sans TLS est permise uniquement pour
   une adresse loopback locale ; pour tout hôte distant, configurez TLS.

## Démarrer le front-end

Depuis `frontEnd/` :

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:8080
```

Pour l’émulateur Android, utilisez `http://10.0.2.2:8080`. L’URL peut être
remplacée avec `API_BASE_URL`.

## Vérification

```sh
cd frontEnd
flutter analyze
flutter test

cd ../backend
dart analyze
dart test
```
