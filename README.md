# SkillSwap 🤝

### 🚀 [**Try the live app →**](https://skillswap-9aac8.web.app)

> A location-based, peer-to-peer skill exchange app. Find people near you, swap what you know for what you want to learn, and chat to plan the meet-up.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Riverpod](https://img.shields.io/badge/State-Riverpod-6C4DF6)
![Platforms](https://img.shields.io/badge/Platforms-Web%20%7C%20Android-14B8A6)

**Live demo:** https://skillswap-9aac8.web.app
**Demo login:** `demo@skillswap.com` / `demo1234` *(replace with your own test account)*

---

## 💡 The Idea

Everyone knows something someone else wants to learn. SkillSwap matches people whose skills complement each other (for example, *I teach Flutter and want to learn Guitar* meets *I teach Guitar and want to learn Flutter*) and who live within 50 km, so the exchange can happen in person.

---

## 🚀 Features

- **Smart skill matching:** compares what you can teach with what others want to learn, and the other way round. Matching is case-insensitive.
- **Nearby only:** uses GPS (or browser location on the web) to show people within a 50 km radius, sorted by distance.
- **Matching skills highlighted:** on every card, the skills that overlap with yours are highlighted so you see why you matched.
- **Connect with a quick message:** send a request with a ready-written intro message (you can edit it), so the other person knows what you offer.
- **Requests inbox:** incoming and sent requests with Pending / Accepted / Declined status and a live badge for new requests.
- **Real-time chat:** once a request is accepted, both people get a private chat room to plan the swap.
- **Editable profile:** update your name, bio, skills (add or remove chips) and location any time.
- **Secure authentication:** email and password sign-up and sign-in with Firebase Auth.
- **Colorful Material 3 UI:** gradient headers, colored avatars, bottom navigation and responsive layout.
- **Runs on Web and Android** from one Flutter codebase.

---

## 🛠️ Tech Stack

| Area | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State management | Riverpod (`StateProvider`, `StreamProvider`) |
| Authentication | Firebase Authentication (email / password) |
| Database | Cloud Firestore (real-time streams) |
| Location | `geolocator` |
| Hosting | Firebase Hosting |
| Design | Material 3, custom gradient theme |

---

## 🗂️ Project Structure

```
lib/
├── main.dart                     # App entry point, Firebase init
├── firebase_options.dart         # Firebase config per platform
├── models/
│   ├── user_model.dart           # Profile, skills, location
│   ├── match_request_model.dart  # Swap request + intro message + status
│   └── chat_message_model.dart
├── providers/
│   ├── auth_provider.dart        # Current user + live requests stream
│   └── match_provider.dart       # Skill + distance matching engine
├── services/
│   ├── firebase_service.dart     # Auth, Firestore reads and writes
│   └── location_service.dart     # GPS + distance calculation
├── screens/
│   ├── login_screen.dart
│   ├── profile_setup_screen.dart
│   ├── home_screen.dart          # Bottom navigation shell
│   ├── discover_tab.dart         # Nearby matches
│   ├── requests_screen.dart      # Incoming / sent requests
│   ├── chats_screen.dart         # Connections list
│   ├── chat_screen.dart          # Real-time chat
│   └── profile_screen.dart       # View and edit profile
└── widgets/
    └── common.dart               # Shared colors, avatars, chips, skill editor
```

---

## 🧠 How Matching Works

1. Load all users from Firestore (live stream).
2. Keep a user if **they teach something I want to learn** *or* **they want to learn something I teach**.
3. Calculate the distance to each remaining user and keep those within **50 km**.
4. Sort by distance, nearest first.

---

## 📦 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- A [Firebase](https://console.firebase.google.com/) project with **Authentication (Email/Password)** and **Cloud Firestore** enabled
- Node.js (only needed for the Firebase CLI)

### 1. Clone and install

```bash
git clone https://github.com/priyanka-advanii/SkillSwap.git
cd SkillSwap
flutter pub get
```

### 2. Connect your own Firebase project

The repo contains the Firebase config of the demo project. To use your own:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Select **android** and **web** when asked. This regenerates `lib/firebase_options.dart`.

### 3. Run it

```bash
flutter run -d chrome                     # if Chrome is installed
flutter run -d web-server --web-port 8080 # any browser, open http://localhost:8080
flutter run                               # connected Android device or emulator
```

Allow the location permission when the browser or phone asks.

---

## 🌐 Deploy to Firebase Hosting

```bash
flutter build web --release
firebase deploy --only hosting
```

`firebase.json` already points Hosting at `build/web` with single-page-app rewrites.

---

## 🔐 Firestore Rules (starter)

Only signed-in users can read and write:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

> Tighten these before real-world use, for example so users can only edit their own profile and only read chats they are part of.

**About the API keys in this repo:** Firebase client API keys identify the project and are not secrets. Access is protected by Firestore rules and Authentication, and the keys are restricted to this app's domains and package names in Google Cloud.

---

## 🗄️ Data Model

| Collection | Purpose | Key fields |
|---|---|---|
| `users/{uid}` | Public profile | `name`, `bio`, `skillsToTeach[]`, `skillsToLearn[]`, `latitude`, `longitude`, `rating` |
| `requests/{id}` | Swap requests | `senderId`, `receiverId`, `senderName`, `receiverName`, `message`, `status`, `participants[]`, `createdAt` |
| `chats/{chatId}/messages/{id}` | Chat messages | `senderId`, `text`, `timestamp` |

The chat ID is built from both user IDs (sorted), so both people always land in the same room.

---

## 🗺️ Roadmap

- [ ] Ratings and reviews after a completed swap
- [ ] Push notifications for new requests and messages
- [ ] Profile photos
- [ ] Filter by skill or distance
- [ ] Stricter per-user Firestore security rules
- [ ] iOS release

---

## 👩‍💻 Author

**Priyanka Advani**
GitHub: [@priyanka-advanii](https://github.com/priyanka-advanii)

---

## 📄 License

This project is for learning and portfolio purposes.
