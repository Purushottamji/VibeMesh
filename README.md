# VibeMesh - Mobile Application 🚀

A modern, high-performance, and visually stunning social media mobile application built with **Flutter** and **Dart**. Inspired by premium dark-themed UI aesthetics, **VibeMesh** connects users through dynamic content feeds, rich media grids, and interactive social workflows, all backed by a production-ready cloud architecture.

---

## 🛠️ Tech Stack & Architecture

*   **Frontend Framework:** Flutter (Cross-Platform Android & iOS)
*   **Programming Language:** Dart
*   **State Management:** Provider Architecture (Decoupled & Predictable State)
*   **Network Client:** Http / Dio (REST API Integration)
*   **Backend Support:** Node.js, Express, MySQL (Hosted on Railway/Render)
*   **DevOps / CI-CD:** Google Cloud Service Account Authentication (Play Store Pipeline readiness)

---

## ✨ Features Implemented

*   **Premium Instagram-Inspired UI:** Crafted a beautiful midnight-themed interface featuring custom cursive typography, fluid spacing, and responsive layouts.
*   **Dynamic Social Feed:** Real-time rendering of user posts, interactive actions (like and comment workflows), and infinite scroll efficiency.
*   **Rich Profile & Image Grids:** Dedicated user profile views with square-grid post histories displaying high-resolution uploaded media.
*   **Social Connection System:** Complete follower-following lifecycle management including instant Follow/Unfollow status synchronization.
*   **State-Driven Cart & UI Operations:** Optimized performance with clean local reactive state updates using Provider to avoid redundant widget rebuilds.

---

## 🎨 UI Highlight: Custom Modern AppBar

The top navigation mimics industry-standard social designs, featuring custom cursive branding alongside interactive notification/favorite triggers and quick-access messaging icons:

```
AppBar(
  backgroundColor: const Color(0xFF13111C),
  elevation: 0,
  centerTitle: false,
  title: Text(
    "VibeMesh",
    style: GoogleFonts.lobster(
      fontWeight: FontWeight.normal,
      fontSize: 28,
      color: Colors.white,
      letterSpacing: 1.0,
    ),
  ),
  actions: [
    IconButton(icon: const Icon(Icons.favorite_border_rounded, size: 26), onPressed: () {}),
    IconButton(icon: const Icon(Icons.messenger_outline_rounded, size: 24), onPressed: () {}),
    const SizedBox(width: 8),
  ],
)
```

## 🚀 Getting Started (Local Setup)

### 1. Prerequisites
Make sure you have the Flutter SDK and Android Studio / Xcode installed on your system.

* Flutter version required: ^3.x.x

* Dart version required: ^3.x.x
### 2. Clone the Repository

```base
git clone [https://github.com/Purushottamji/vibemesh-flutter-app.git](https://github.com/Purushottamji/vibemesh-flutter-app.git)
cd vibemesh-flutter-app
```

### 3. Install Dependencies
Pull all the necessary packages and packages defined in pubspec.yaml:
```base
flutter pub get
```
### 4. Configure Backend Base URL
Locate your API constants configuration file (e.g., lib/core/constants.dart or your service layer) and update the BASE_URL to point to your live Render server or local fallback:

```dart
const String baseUrl = "[https://your-vibemesh-api.onrender.com/api](https://your-vibemesh-api.onrender.com/api)";
```
### 5. Run the Application
Ensure you have an emulator active or a physical device connected via USB debugging:

```base
# Run in debug mode
flutter run
```

## 📁 Project Architecture Overview
```Plaintext
├── assets/          # App graphics, custom launcher icons, and local fonts
├── lib/        
│   ├── models/      # Plain Old Dart Objects (PODOs) for data deserialization
│   ├── providers/   # State management classes handling business-logic and network states
│   ├── screens/     # Reusable UI components (Custom AppBars, Post Cards, Buttons)
│   ├── services/    # Shared constants, themes, network clients, and utilities
│   └── main.dart    # Application root configuration and Material root initialization
└── pubspec.yaml     # Application asset registries and package ecosystem declarations
```

## 🤝 Connect with Me
* Developer: Purushottam Kumar

* Email: purushottam.tech01@gmail.com

* GitHub: github.com/Purushottamji

* LinkedIn: linkedin.com/in/purushottamkumar01