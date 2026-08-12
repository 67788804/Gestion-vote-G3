# Vote Burundi

Application Flutter de gestion de vote — République du Burundi.

## Prérequis (Windows)

1. Installer [Flutter](https://docs.flutter.dev/get-started/install/windows)
2. Installer [Android Studio](https://developer.android.com/studio) (SDK Android)
3. Dans un terminal :

```bat
flutter doctor
flutter doctor --android-licenses
```

## Lancer le projet

```bat
cd vote_burundi
flutter pub get
flutter devices
flutter run
```

## Build APK (installer sur téléphone)

```bat
flutter build apk --release
```

APK généré : `build\app\outputs\flutter-apk\app-release.apk`

## Comptes de test

| Rôle | Email | Mot de passe |
|------|-------|--------------|
| Électeur | jc.niyonkuru@email.bi | electeur123 |
| Admin | admin@vote.bi | admin123 |
| Observateur | obs@ceni.bi | obs123 |
| Diaspora | alice.nk@diaspora.bi | diaspora123 |

## Structure

```
lib/           Code source Dart
assets/        Images (photo carte électeur)
android/       Projet Android
ios/           Projet iOS
web/           Projet Web
pubspec.yaml   Dépendances
```
