<h1 align="center">
  <img src="Icon.png" width="120" alt="Seyal Logo">
  <br>
  Seyal - Daily Task Tracker
</h1>

<p align="center">
  <strong>A premium, ultra-smooth daily task manager built with Flutter and Isar.</strong>
</p>

## ✨ Features
* **Three Handcrafted Themes**: Crisp Paper (Light), deep midnight Dark, and pure-back Night (AMOLED) modes.
* **True Soft Neumorphism**: Incredibly smooth, hardware-accelerated 3D shadows and elements across all UI surfaces. 
* **Dynamic Animations**: Satisfying hover scales, bounce interactions, and seamless transitions powered by native Flutter physics.
* **Daily Milestone Streaks**: Built-in gamification! Maintain task streaks and track analytics day over day.
* **Native Device Notifications**: Fully synced background repeating and localized time alarms to remind you of your tasks.
* **Local First**: Powered by `Isar` NoSQL database meaning full 120 FPS performance, no internet required, completely private.

## 🚀 Optimization
This application is configured for **aggressive R8 minification & tree-shaking**. Unused Dart logic, SDK bloat, and dummy library files are strictly purged during release meaning Seyal targets an exceptionally low memory and storage footprint native to the device runtime.

### Build Instructions
To build the highly optimized APK release version (for Android):
```bash
flutter clean
flutter build apk --release
```

## 🛠️ Architecture
Built using:
* **Flutter** (SDK >=3.3.0)
* **Riverpod** (State Management)
* **Isar** (Local DB)
* **Flutter Local Notifications** (Native Background Alarms)

---
*Created carefully as a beautiful productivity hub.*
