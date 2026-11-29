# Firebase Cloud Messaging (Push Notification) - Flutter App
> **Tugas Praktikum Pertemuan 9 - Pemrograman Mobile Lanjutan**  
> Dosen Pengampu: **IKetut Gunawan**  
> Program Studi: **Teknik Informatika (TI 24 P SE 1)** - Institute Technology and Business Binasarana Global

---

## 👤 Informasi Mahasiswa
* **Nama**: Muhammad Ilham Muttaqim
* **NIM**: `1124160073`
* **Kelas**: `TI 24 P SE 1`
* **Project Firebase**: `flutter-projectse1-87fc2`

---

## 📋 Ringkasan Materi 9 (Firebase Cloud Messaging)

Proyek ini melanjutkan aplikasi **Login Firebase Authentication (`login_firebase`)** dengan menambahkan fitur **Push Notification** menggunakan **Firebase Cloud Messaging (FCM)** dan **Flutter Local Notifications**, serta pengujian pengiriman pesan melalui **Postman (FCM HTTP v1 API)**.

### 1. Dependensi yang Ditambahkan (`pubspec.yaml`)
```bash
flutter pub add firebase_messaging flutter_local_notifications
```
* **`firebase_messaging`**: Menerima pesan FCM, mengambil FCM Token, subscribe topic (`kelas`), dan menangani klik notifikasi saat background/terminated.
* **`flutter_local_notifications`**: Menampilkan notifikasi *heads-up* (pop-up) secara lokal ketika aplikasi berada dalam kondisi *foreground*.

### 2. Konfigurasi Android
* **`android/app/build.gradle.kts`**:
  * Mengatur `compileSdk = 37` dan `minSdk = 24`.
  * Mengaktifkan `isCoreLibraryDesugaringEnabled = true` pada `compileOptions`.
  * Menambahkan dependensi `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`.
* **`android/app/src/main/AndroidManifest.xml`**:
  * Menambahkan izin notifikasi Android 13+: `android.permission.POST_NOTIFICATIONS`.
  * Menambahkan default notification channel meta-data dengan ID `high_importance_channel`.

### 3. Struktur File Baru & Perubahan (`lib/`)
```text
lib/
├── main.dart                        (Diubah: onBackgroundMessage, NotificationService.init, navigatorKey)
├── firebase_options.dart            (Tetap)
├── notification_service.dart        (Baru: izin notifikasi, channel, token, topic, handler 3 kondisi)
├── notification_detail_screen.dart  (Baru: halaman detail judul, isi, dan data payload saat notifikasi diklik)
├── fcm_token_card.dart              (Baru: kartu tampilan FCM Token + tombol Salin Token)
└── pages/
    ├── splash_screen.dart           (Diubah: mencegah splash menimpa halaman Detail Notifikasi saat launch dari terminated)
    ├── login_page.dart              (Tetap)
    └── home_page.dart               (Diubah: menampilkan FcmTokenCard di Dashboard Mahasiswa)
```

### 4. Pengujian via Postman (FCM HTTP v1 API)
* **Endpoint**:
  `POST https://fcm.googleapis.com/v1/projects/flutter-projectse1-87fc2/messages:send`
* **Authorization**: `Bearer <OAuth 2.0 Access Token>` (scope: `https://www.googleapis.com/auth/firebase.messaging` melalui Google OAuth 2.0 Playground).
* **Skenario Pengujian**:
  1. **Foreground** (aplikasi sedang terbuka) ➔ Notifikasi pop-up muncul via `flutter_local_notifications` & klik membuka `NotificationDetailScreen`.
  2. **Background** (aplikasi diminimize) ➔ Notifikasi muncul otomatis oleh Android & klik membuka `NotificationDetailScreen` via `onMessageOpenedApp`.
  3. **Terminated** (aplikasi ditutup) ➔ Notifikasi tetap masuk & klik menjalankan aplikasi langsung menuju `NotificationDetailScreen` via `getInitialMessage`.

### 5. Latihan / Tugas (Bab 12)
1. **Kategori `promo`**: Ikon pada `NotificationDetailScreen` otomatis berubah menjadi keranjang belanja (`Icons.shopping_cart`) berwarna hijau ketika payload `data` memuat `"kategori": "promo"`.
2. **Subscribe / Unsubscribe Topic `"kelas"`**: Menambahkan kartu kontrol pada `HomePage` dengan tombol **Subscribe** (`subscribeToTopic('kelas')`) dan **Unsubscribe** (`unsubscribeFromTopic('kelas')`) beserta indikator status berlangganan.
3. **Notifikasi Bergambar (`image`)**: Pengujian pengiriman field `"image": "https://picsum.photos/600/300"` pada `message.notification` melalui Postman saat aplikasi berada di *background*.
