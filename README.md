# Sudhanshu Singh — Portfolio

A responsive Flutter portfolio with an interactive app showcase, published/private project filters, screenshot galleries, experience, and contact links. Personal details and project links live in `lib/core/constants/portfolio_data.dart`; the current design lives in `lib/portfolio/portfolio_page.dart`.

## Motion and performance

The SD identity is used in the header, startup screen, favicon, and app icons. Section reveals run once. Hero animation pauses outside the viewport and when the app is inactive; reduced-motion settings disable decorative movement. Phone images use bounded decode dimensions and repaint boundaries. The startup screen dismisses on the first Flutter frame without an artificial minimum delay or external font requests.

## Preview

```powershell
flutter pub get
flutter run -d chrome
```

## Verify and build

```powershell
flutter analyze
flutter test
flutter build web --release
```

## Firebase Hosting

The existing Firebase project is `sudhanshu-flutter-portfolio`. Hosting serves `build/web`, with SPA rewrites already configured in `firebase.json`.

After reviewing the local build, publish using an authenticated Firebase CLI:

```powershell
firebase deploy --only hosting
```

The profile dialog uses the existing portfolio data. Add a real resume PDF before introducing a download link. No contact form backend is required: contact opens email, and the copy button copies the email address.
