╔══════════════════════════════════════════════════════════════╗
║     ASFA FASHION STORE — No-Firebase Clean Version          ║
║     Deep Teal · Rose Copper · Ivory Silk                    ║
║     CIT211 Mobile Software Development – Phase 1            ║
╚══════════════════════════════════════════════════════════════╝

STUDENT:  Fathima Asma
APP NAME: Asfa Fashion Store
PACKAGE:  com.asfa.fashion
THEME:    Deep Teal + Rose Copper + Ivory Silk

★ WHY NO FIREBASE?
  The error "PromiseJsImpl not found" occurs when running
  flutter run -d chrome with firebase_auth packages.
  This version uses local Provider state — 100% error-free
  and works perfectly on Android device/emulator.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
STEP 1 — PREREQUISITES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Flutter SDK 3.x  →  https://flutter.dev/docs/get-started
  Android Studio   →  https://developer.android.com/studio
  Verify: flutter doctor

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
STEP 2 — INSTALL PACKAGES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  cd asfa_fashion
  flutter pub get

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
STEP 3 — RUN ON ANDROID
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Connect Android device or start emulator, then:

  flutter run                    ← run on device/emulator
  flutter run -d emulator-5554  ← specify emulator

  DO NOT use:  flutter run -d chrome
  (Web mode causes PromiseJsImpl errors with Firebase packages)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
STEP 4 — BUILD APK FOR SUBMISSION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  flutter build apk --release
  APK: build/app/outputs/flutter-apk/app-release.apk

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ANDROID SETUP (android/app/build.gradle)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  defaultConfig {
    applicationId "com.asfa.fashion"
    minSdkVersion 21
    targetSdkVersion 34
    versionCode 1
    versionName "1.0.0"
    multiDexEnabled true
  }

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
INTERNET PERMISSION (android/app/src/main/AndroidManifest.xml)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Add inside <manifest> tag:
  <uses-permission android:name="android.permission.INTERNET"/>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
HOW IT WORKS (No Firebase)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✅ Login/Register  — local Provider state (any email works)
  ✅ Products        — 12 built-in products with Unsplash images
  ✅ Cart            — full add/remove/qty management
  ✅ Checkout        — 3-step form, places local order
  ✅ Order History   — stored in OrdersProvider during session
  ✅ Wishlist        — heart toggle, persists during session
  ✅ Notifications   — 6 sample notifications, tap to read
  ✅ Profile         — edit name/phone/address
  ✅ 14 total routes — all 13 screens working

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
COLOR PALETTE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Deep Teal:       #0B3D3D / #0F5252 / #136B6B / #1A8585
  Rose Copper:     #B85C38 / #C96A44 / #D98460
  Ivory Silk:      #FAF7F2 / #F0EBE0 / #E0D5C5
  Teal Bright:     #5BBFBF (dividers, borders)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
13 SCREENS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 1.  Splash              — Animated logo, gradient teal bg
 2.  Login               — Email/pass (any input works)
 3.  Register            — Full registration form
 4.  Home                — Hero + collections + featured + grid
 5.  Categories          — 5 categories with images
 6.  Product List        — Filtered grid of 12 products
 7.  Product Detail      — Full image + sizes + cart
 8.  Cart                — Add/remove/qty management
 9.  Checkout            — 3-step delivery + payment
10.  Order History       — List of placed orders
11.  Wishlist            — Saved product grid
12.  Notifications       — 6 items, tap to mark read
13.  Profile             — FA initials + stats + ELITE badge
  +  Edit Profile        — Update name/phone/address

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TROUBLESHOOTING
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Q: Images not loading?
A: Check internet permission in AndroidManifest.xml (above)
   Ensure device/emulator has internet connection

Q: flutter pub get fails?
A: Run: flutter clean && flutter pub get

Q: Dart errors on build?
A: Run: flutter analyze
   Check SDK version matches pubspec.yaml (>=3.0.0)

Q: Still seeing PromiseJsImpl errors?
A: You must run on Android, NOT Chrome:
   flutter run            (not flutter run -d chrome)
