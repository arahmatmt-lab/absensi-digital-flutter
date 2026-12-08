# Absensi Digital KKN — Flutter (Android & iOS)

Versi Flutter dari aplikasi web "absensi-digital". Backend TIDAK berubah:
tetap memakai Google Apps Script (`code gs.txt`) di URL pada
`lib/services/api_service.dart` (`kApiUrl`).

## Cara menjalankan

1. Pasang Flutter SDK (>= 3.22): https://docs.flutter.dev/get-started/install
2. Di folder ini, buat folder platform android/ & ios/ (sekali saja):

       flutter create --platforms=android,ios --org com.kkn --project-name absensi_digital .

   (perintah ini TIDAK menimpa folder lib/ dan pubspec.yaml milikmu)
3. Ambil dependency: `flutter pub get`
4. Ikuti "Pengaturan Kamera" di bawah.
5. Jalankan: `flutter run`

## Pengaturan Kamera (wajib, untuk scan QR)

### Android
`android/app/src/main/AndroidManifest.xml` — tambahkan di dalam `<manifest>`,
sebelum `<application>`:

    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.CAMERA"/>

`android/app/build.gradle(.kts)` — pastikan `minSdk` minimal 21 (mobile_scanner):

    minSdk = 21        // Kotlin DSL
    minSdkVersion 21   // Groovy

### iOS
`ios/Runner/Info.plist` — tambahkan di dalam `<dict>`:

    <key>NSCameraUsageDescription</key>
    <string>Kamera dipakai untuk scan QR absensi.</string>

`ios/Podfile` — pastikan baris platform minimal iOS 12:

    platform :ios, '12.0'

Build iOS wajib dilakukan di macOS dengan Xcode.

## Build rilis

    flutter build apk --release        # Android APK
    flutter build appbundle --release  # Android Play Store
    flutter build ios --release        # iOS (di Mac)

## Struktur

    lib/
      main.dart                  # entry + penentu halaman berdasar sesi/role
      theme.dart  models.dart  utils.dart
      services/api_service.dart  # GET/POST ke Apps Script
      services/session_store.dart# sesi login (shared_preferences)
      widgets/                   # AppBar, chip, dialog rapat + QR
      screens/login_screen.dart
      screens/user/              # dashboard, scan, riwayat
      screens/admin/             # dashboard, rapat, anggota, tambah akun
