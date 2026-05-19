# Studio Timer Pro

**Studio Timer Pro** is a robust, production-grade Flutter application designed specifically for music studios to manage session timers. It acts with the reliability of a native system-level clock application, ensuring that timers trigger flawlessly even when the device is locked, asleep, or the app is running in the background.

## 🚀 Key Features

*   **System-Level Reliability:** Utilizes Wake Locks, System Alert Windows (Draw Over Other Apps), and Full-Screen Intents to bypass strict Android battery optimizations and wake the device when a timer finishes.
*   **Unified Overlapping Alarms:** Elegantly handles scenarios where multiple studios finish at the same time. The unified "Waktu Habis" (Time's Up) screen dynamically lists all finished studios and allows you to dismiss them all with a single swipe up.
*   **Dynamic Studio Management:** Add, remove, and manage your studio names dynamically through a beautiful, centralized Settings page.
*   **Live Timer Tracking:** The sleek list-based home screen displays the active, real-time countdown for any running studio timer directly on the dashboard.
*   **Global Custom Ringtone:** Set a single, consistent custom audio file as the alarm ringtone for all studios.
*   **State Persistence:** Timers survive app closures and device reboots. If you close the app, your active timers will resume perfectly when reopened.
*   **Theme Support:** Fully supports dynamic switching between Dark Mode and Light Mode.

---

## 📦 Quick Install (APK)

If you simply want to use the application on your Android device without building it from source, you can install the provided APK directly:

1. Locate the `timerapp.apk` file in this repository.
2. Transfer it to your Android device.
3. Open the file on your device and follow the prompts to install it (you may need to allow installation from "Unknown Sources" in your device settings).
4. **Important:** On the first launch, the app will ask for permission to ignore battery optimizations and draw over other apps. **You must grant these permissions** for the background alarms to function correctly.

---

## 🛠️ Developer Setup

If you want to build the app from source or contribute to the development, follow these steps:

### Prerequisites
*   [Flutter SDK](https://docs.flutter.dev/get-started/install) (Version 3.11.5 or newer)
*   Dart SDK
*   Android Studio / Android SDK (for compiling the Android build)

### Installation Steps

1. **Clone the repository** (or download the source code):
   ```bash
   git clone <repository-url>
   cd studio_timer
   ```

2. **Install dependencies:**
   Fetch all required Flutter packages.
   ```bash
   flutter pub get
   ```

3. **Generate App Icons:**
   If you have modified the source logo (`assets/icon/icon.png`), regenerate the native Android and iOS launcher icons using:
   ```bash
   dart run flutter_launcher_icons
   ```

4. **Run the application:**
   Connect your physical device or start an emulator, then run:
   ```bash
   flutter run
   ```

## 🏗️ Architecture & Packages Used
*   [`alarm`](https://pub.dev/packages/alarm) - Core package handling Android system-level alarm scheduling, wake locks, and audio playback.
*   [`shared_preferences`](https://pub.dev/packages/shared_preferences) - Local persistent storage for timer states, studio lists, and settings.
*   [`file_picker`](https://pub.dev/packages/file_picker) - Allows users to browse their device and select custom MP3 files for ringtones.
*   [`permission_handler`](https://pub.dev/packages/permission_handler) - Runtime requests for critical system permissions (Battery Optimization, System Alert Window, Notifications).
