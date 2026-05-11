# DevConnect - Developer Social Network

DevConnect is a production-ready Flutter social network for developers, featuring GitHub integration, real-time chat, and a rich feed with code snippets.

## Features
- **GitHub OAuth Login**: Secure authentication with GitHub.
- **Developer Profile**: Syncs bio, repos, and contributions from GitHub.
- **Dynamic Feed**: Posts with code syntax highlighting and repository cards.
- **Real-time Chat**: Direct messaging using Firebase Realtime Database.
- **Contribution Graph**: Custom-painted GitHub-style activity tracker.
- **Project Showcase**: Attach your GitHub repositories directly to posts.

## Tech Stack
- **Frontend**: Flutter 3.x
- **State Management**: GetX
- **Backend**: Firebase (Auth, Firestore, RTDB, FCM)
- **APIs**: GitHub REST API v3
- **Styling**: GitHub-inspired Dark Theme

## Setup Instructions

### 1. Firebase Setup
1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/).
2. Add an Android/iOS app to your project.
3. Download `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) and place them in the respective directories (`android/app/` and `ios/Runner/`).
4. Enable **GitHub** as an authentication provider in the Firebase Auth settings.

### 2. GitHub OAuth Setup
1. Go to your GitHub [Developer Settings](https://github.com/settings/developers).
2. Create a new OAuth App.
3. Set the Authorization callback URL to: `https://YOUR_FIREBASE_PROJECT_ID.firebaseapp.com/__/auth/handler` (copied from Firebase Console).
4. Copy the `Client ID` and `Client Secret` into `lib/core/constants/app_constants.dart`.

### 3. Installation
```bash
flutter pub get
flutter run
```

## Architecture
The app follows the **MVC (Model-View-Controller)** pattern enhanced with a **Service Layer** for decoupling business logic and API integrations.
- **Services**: Handle all external communications (Firebase, GitHub API).
- **Controllers**: Manage reactive state using GetX.
- **Models**: Define data structures and Firestore serialization.
- **Widgets**: Reusable UI components.
"# DevConnect" 
