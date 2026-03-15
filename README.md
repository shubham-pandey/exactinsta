# ExactInsta

A highly polished, exact replica of the Instagram mobile application built with Flutter. 

## Features

This project focuses heavily on replicating the exact feel, gestures, and UI states of the native iOS Instagram app, including:

- **Native Gestures**: Perfected double-tap to like with haptic feedback, and custom pinch-to-zoom on feed images that dim the background.
- **Scroll & Refresh**: Apple-like native bouncing properties and custom iOS pull-to-refresh loaders using `CupertinoSliverRefreshControl`.
- **UI Polish**: Exact match UI components including the "Your Story" tray, dark/light themes, customized gray loaders on black backgrounds (no cross-fade delays), and crisp white snackbars.
- **Interactions**: Read-more expanding text truncations, customized carousel indicators, and precise icon sizing.
- **Haptics**: `vibration` package integration for nuanced haptics (different amplitudes for double tap vs quick actions).

## Getting Started

To run this project locally, ensure you have the Flutter SDK installed and configured.

```bash
flutter pub get
flutter run
```

## State Management

This project uses **GetX** for state management. 
- **Why GetX?** It was chosen for its lightweight nature, ease of reactive programming, and performance. Without the need for extensive boilerplate like BLoC or passing context everywhere like Provider, GetX allows controllers (like the `FeedController`) to manage the feed's interactions efficiently across deep widget trees while keeping the native gestures highly performant.

## How to Build the App

To generate an executable (like an APK for Android or an App bundle for iOS) for production formatting and performance:

**For Android (APK):**
```bash
flutter build apk --release
```

**For Android (App Bundle):**
```bash
flutter build appbundle --release
```

**For iOS:**
```bash
flutter build ios --release
```
