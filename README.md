# SkillSwap 🤝

SkillSwap is a location-based, peer-to-peer knowledge exchange platform built with Flutter, Riverpod, and Firebase. The app intelligently matches local users based on a decentralized skills matrix, allowing individuals within a 50km radius to seamlessly propose hands-on skill exchanges (e.g., teaching Flutter in exchange for learning UI Design).

---

## 🚀 Key Features

* **Symmetric Skill Matching Engine:** Automatically calculates intersections between what you can teach and what other users want to learn.
* **Geospatial Radius Filtering:** Utilizes the device GPS via `geolocator` to securely compute distance vectors and surface local peers.
* **Real-time Synchronization:** Powered by Cloud Firestore streams for instantaneous profile updates and matching.
* **Secure Authentication:** Integration with Firebase Auth supporting seamless email/password pipelines.
* **Material 3 Design System:** Fully optimized, responsive UI layout with beautiful custom adaptive card structures and state-driven empty layouts.

---

## 🛠️ System Architecture & Tech Stack

* **Frontend:** Flutter SDK (Dart)
* **State Management:** Flutter Riverpod (`StateProvider`, `StreamProvider`)
* **Backend & DB:** Firebase Auth & Cloud Firestore
* **Location Tracking:** Core Android Geolocation Services

---

## 📦 Prerequisites

Before configuring the project, ensure your environment meets the following baseline criteria:

* **Flutter SDK:** `^3.19.0` or higher
* **Dart SDK:** `^3.3.0` or higher
* **OS:** Pop!_OS / Ubuntu Linux (or any standard Unix/Windows build environment)
* **Physical Device/Emulator:** Android API Level 21+ with Location Services enabled.

---

## 🔧 Installation & Configuration Guide

Follow these sequential steps to set up and execute the project locally.

### Step 1: Clone the Repository
```bash
git clone [https://github.com/your-username/skillswap.git](https://github.com/your-username/skillswap.git)
cd skillswap