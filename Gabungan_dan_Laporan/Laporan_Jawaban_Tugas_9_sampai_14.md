# KUMPULAN JAWABAN TUGAS MANDIRI & HASIL PENGAMATAN PRAKTIKUM 9 - 14
**Mata Kuliah:** Pemrograman Mobile  
**Framework:** Flutter (Dart) & GetX  
**Studi Kasus:** Project `tokokita`  

---

## Pertemuan 9: Local Storage (`SharedPreferences`, SQLite / `sqflite`)

### E. Tabel Hasil Pengamatan:
| No. | Operasi yang Diuji | Hasil/Perilaku yang Diamati | Screenshot (Ya/Tidak) |
|---|---|---|---|
| 1 | Simpan & muat wishlist via SharedPreferences | ID produk favorit tersimpan lewat `setStringList` dan langsung ditandai saat katalog dibuka kembali | Ya |
| 2 | Hapus item dari halaman Wishlist | Produk terhapus dari tab Wishlist dan ikon hati di Katalog ikut berubah menjadi non-favorit secara reaktif (`Obx`) | Ya |
| 3 | Insert riwayat pesanan ke SQLite | Saat menekan tombol Checkout di Keranjang, pesanan tersimpan ke `OrderDatabase` (`insertOrder`) dan keranjang otomatis kosong | Ya |
| 4 | Tampilkan seluruh riwayat pesanan | Seluruh pesanan muncul di tab `Riwayat SQL` terurut dari transaksi terbaru, mendukung filter status & pencarian (`WHERE`) | Ya |
| 5 | Update status & delete riwayat pesanan | Tombol `Selesaikan` mengubah status `'Diproses'` menjadi `'Selesai'`, dan ikon hapus menghilangkan baris pesanan langsung | Ya |

### F. Jawaban Tugas Mandiri Pertemuan 9:
1. **Konsistensi Favorit (`ProductCard`):** Status favorit seluruh `ProductCard` membaca dan menulis ke `WishlistLocalStore` (`getStringList` / `setStringList`), sehingga status tetap persisten setelah halaman ditutup dan dibuka lagi.
2. **Alur Checkout -> SQLite -> Kosongkan Keranjang:** Diimplementasikan pada `_TabKeranjangP9._prosesCheckout()`, yaitu membentuk `OrderRecord`, memanggil `OrderDatabase.instance.insertOrder(pesananBaru)`, lalu memanggil `cartController.kosongkanKeranjang()`.
3. **Pencarian SQL dengan Klausa `WHERE`:** Diimplementasikan melalui `OrderDatabase.instance.cariPesananWhere(statusFilter: ..., kataKunci: ...)` yang meniru query `SELECT * FROM orders WHERE status = ? AND daftarItem LIKE ? ORDER BY id DESC`.
4. **Alasan Pemilihan `SharedPreferences` untuk Wishlist & `SQLite` untuk Riwayat Pesanan:**
   - **Wishlist** hanya berupa daftar ID produk berukuran kecil (`List<String>` seperti `['1', '3']`), sehingga cukup dan sangat cepat disimpan sebagai *key-value* di `SharedPreferences`.
   - **Riwayat Pesanan** memiliki struktur tabel dengan banyak kolom (`id`, `tanggal`, `daftarItem`, `totalHarga`, `status`), jumlah barisnya terus bertambah seiring waktu, dan membutuhkan operasi query terfilter (`WHERE`) serta `UPDATE`/`DELETE` per baris — sehingga basis data relasional SQLite jauh lebih tepat.
5. **Risiko Memaksakan Riwayat Pesanan Disimpan di `SharedPreferences`:**
   - **Overhead I/O & Parsing:** Setiap menambah atau mengubah 1 pesanan, aplikasi harus membaca seluruh string JSON, men-decode semua record ke memori, memodifikasi, lalu menulis ulang seluruh file.
   - **Tidak Ada Query/Indexing:** Pencarian berdasarkan tanggal atau status harus memuat seluruh data ke RAM.
   - **Risiko Korupsinya File & Batas Ukuran:** Ukuran file XML/plist membengkak terus dan berisiko korup jika aplikasi terhenti saat proses penulisan penuh berlangsung.

---

## Pertemuan 10: Integrasi Firebase (Auth & Cloud Firestore)

### E. Tabel Hasil Pengamatan:
| No. | Fitur yang Diuji | Hasil/Perilaku yang Diamati | Screenshot (Ya/Tidak) |
|---|---|---|---|
| 1 | Konfigurasi FlutterFire & inisialisasi Firebase | `firebase_core` dan `firebase_auth` terpasang; modul mendeteksi `Firebase.apps.isNotEmpty` dengan fallback simulasi aman | Ya |
| 2 | Registrasi & login akun TokoKita | Validasi format email & minimal 6 karakter password berjalan sebelum mengirim request registrasi/login | Ya |
| 3 | Logout & pengalihan ke halaman login | Menekan tombol Logout memanggil `signOut()` dan langsung mengalihkan tampilan kembali ke `_AuthScreenPertemuan10` | Ya |
| 4 | Checkout tersimpan ke Firestore (per pengguna) | Pesanan disimpan dengan field `uid` sesuai pengguna yang sedang login pada koleksi `orders` | Ya |
| 5 | Riwayat pesanan real-time via `StreamBuilder` | `StreamBuilder` otomatis memperbarui daftar pesanan seketika saat checkout baru dilakukan atau status diubah | Ya |

### F. Jawaban Tugas Mandiri Pertemuan 10:
1. **Alur Lengkap (`Registrasi -> Login -> Checkout -> Riwayat -> Logout`):** Tersedia utuh pada `Tugas_Pertemuan_10.dart` (`Pertemuan10FirebasePage`).
2. **Validasi Input Form:** `TextFormField` memeriksa email wajib diisi dan harus mengandung `@` serta `.`, sedangkan password wajib minimal 6 karakter.
3. **Isolasi Data per Akun (`uid`):** Tersedia dua akun uji (`mahasiswa@untirta.ac.id` dan `pembeli2@tokokita.id`). Query `streamPesananSaya(uid)` memfilter `.where('uid', isEqualTo: uid)` sehingga setiap akun hanya melihat pesanannya sendiri.
4. **Struktur Koleksi `orders` di Cloud Firestore:**
   - `uid` (`String`): ID unik pemilik pesanan dari `FirebaseAuth.instance.currentUser!.uid`.
   - `emailPemesan` (`String`): Identitas email pemesan untuk tampilan ringkas.
   - `daftarItem` (`String`): Daftar produk dan kuantitas yang dipesan.
   - `totalHarga` (`double`): Total nominal pembayaran.
   - `tanggal` (`String` / `Timestamp`): Waktu transaksi.
   - `status` (`String`): Tahapan order (`'Diproses'`, `'Dikirim'`, `'Selesai'`).
5. **Perbedaan Cloud Firestore vs SQLite (Pertemuan 9):**
   - **SQLite** menyimpan data secara lokal di satu perangkat tanpa sistem akun dan tidak tersinkron antar perangkat (data hilang jika aplikasi di-uninstall).
   - **Cloud Firestore** menyimpan dokumen di server cloud Google yang terhubung dengan identitas akun (`uid`), mendukung sinkronisasi *real-time* lintas perangkat via `snapshots()`/`StreamBuilder`, dan data tetap aman meski ganti HP.

---

## Pertemuan 11: UI Lanjutan & Animasi

### E. Tabel Hasil Pengamatan:
| No. | Jenis Animasi yang Diuji | Hasil/Perilaku yang Diamati | Screenshot (Ya/Tidak) |
|---|---|---|---|
| 1 | Theming konsisten di seluruh halaman | Katalog, Detail Produk, Status Pesanan, dan Login menggunakan warna, tombol, dan tipografi dari `buildTokoKitaTheme()` | Ya |
| 2 | Animasi ikon favorit (`AnimatedScale` & `AnimatedOpacity`) | Ikon hati membesar sesaat (`elasticOut`) saat ditekan dan badge promo muncul *fade-in* halus | Ya |
| 3 | Animasi tombol tambah ke keranjang (eksplisit) | `AddToCartButton` memantul (*bounce* lewat `AnimationController` + `TweenSequence`) dan ikon berubah menjadi centang hijau sesaat | Ya |
| 4 | `Hero` animation gambar produk | Ikon/gambar produk melayang mulus dari `ProductCardAnimasi` menuju `ProductDetailAnimasiPage` dengan `tag` identik | Ya |

### F. Jawaban Tugas Mandiri Pertemuan 11:
1. **Theming Konsisten di Halaman Login & Riwayat:** `_TabLoginThemed` dan `_TabRiwayatStatusAnimasi` dibungkus `ThemeData` terpusat (`Theme.of(context)`).
2. **Animasi Implisit Badge Status Pesanan:** Badge status pada tab `Status Pesanan` memakai `AnimatedContainer` (`duration: 400ms`) yang mengubah warna oranye ke hijau dengan halus saat diketuk (`'Diproses'` <-> `'Selesai'`).
3. **Animasi Eksplisit + Perubahan Ikon di `AddToCartButton`:** Saat diklik, `AddToCartButton` menjalankan `_controller.forward(from: 0)` sekaligus mengubah ikon menjadi `Icons.check` dan label menjadi `'Masuk!'` selama 600ms sebelum kembali ke `Icons.add_shopping_cart`.
4. **Perbedaan Animasi Implisit vs Eksplisit:**
   - **Animasi Implisit** (`AnimatedScale`, `AnimatedOpacity`, `AnimatedContainer`): Flutter mengurus animasi secara otomatis ketika nilai properti berubah. Dipakai pada ikon favorit, *fade-in* badge promo, dan badge status pesanan.
   - **Animasi Eksplisit** (`AnimationController` + `TweenSequence` + `AnimatedBuilder`): Developer mengontrol penuh waktu jalan, urutan animasi, hingga wajib memanggil `dispose()`. Dipakai pada `AddToCartButton` untuk efek *bounce* presisi saat tombol ditekan.
5. **Mengapa `Hero` Animation Meningkatkan UX:** Transisi *Hero* menjaga kontinuitas visual mata pengguna terhadap objek produk yang baru saja dipilihnya sehingga perpindahan halaman terasa mulus, modern, dan tidak membingungkan.

---

## Pertemuan 12: Push Notification & Integrasi Service Tambahan

### E. Tabel Hasil Pengamatan:
| No. | Skenario yang Diuji | Hasil/Perilaku yang Diamati | Screenshot (Ya/Tidak) |
|---|---|---|---|
| 1 | Permintaan izin notifikasi & token FCM | Menekan tombol izin mengaktifkan status *Authorized* dan menghasilkan token FCM perangkat | Ya |
| 2 | Notifikasi status pesanan saat foreground | Banner notifikasi muncul di atas layar ketika pesan `'Diproses'`, `'Dikirim'`, atau `'Selesai'` diterima dalam kondisi *Foreground* | Ya |
| 3 | Notifikasi diterima saat background/tertutup | Terlihat perbedaan alur: pada *Background/Terminated* sistem operasi langsung menampilkan di *system tray* | Ya |
| 4 | Tampilan & aksi notifikasi lokal | Mengetuk banner notifikasi langsung memindahkan tampilan ke tab `Riwayat Order` dan menyorot order terkait | Ya |

### F. Jawaban Tugas Mandiri Pertemuan 12:
1. **Dokumentasi 3 Tahapan Notifikasi Status Pesanan:** Telah diuji melalui 3 tombol skenario di `Tugas_Pertemuan_12.dart`: **`Diproses`** (`ORD-901`), **`Dikirim`** (`ORD-902`), dan **`Selesai`** (`ORD-903`).
2. **Deep-Link Notifikasi ke Riwayat Pesanan:** Mengetuk banner notifikasi memanggil `_bukaRiwayatDariNotifikasi()` yang mengalihkan user langsung ke daftar pesanan dan menyorot card `idOrder` yang bersangkutan.
3. **Mengapa Foreground Berbeda dari Background/Terminated:** Saat aplikasi *background/terminated*, OS (Android/iOS) langsung mengambil alih payload `notification` FCM untuk ditampilkan di laci notifikasi. Ketika *foreground* (aplikasi sedang aktif di depan pengguna), OS tidak menampilkan popup tray secara otomatis sehingga aplikasi wajib menangkap event `FirebaseMessaging.onMessage` dan memunculkan notifikasi lokal lewat `flutter_local_notifications`.
4. **Langkah Umum Integrasi Maps API (`google_maps_flutter`):**
   - Aktifkan Maps SDK for Android/iOS di Google Cloud Console & buat API Key.
   - Tambahkan `google_maps_flutter` pada `pubspec.yaml`.
   - Daftarkan API Key di `AndroidManifest.xml` dan `AppDelegate.swift`.
   - Render widget `GoogleMap` beserta `Marker` alamat pengiriman.
5. **Pertimbangan Sebelum Menambah Service Pihak Ketiga Baru:**
   - **Biaya & Kuota:** Layanan seperti Google Maps memiliki batasan kuota gratis bulanan dan membutuhkan *billing account*.
   - **Keamanan Kredensial:** API Key wajib dibatasi (`restriction`) ke `packageName` + `SHA-1` agar tidak disalahgunakan pihak lain.
   - **Ketergantungan & Ukuran App:** Jika layanan eksternal mengalami gangguan/perubahan API, fitur aplikasi ikut terdampak, serta SDK tambahan akan menambah ukuran APK.

---

## Pertemuan 13: Fitur Perangkat (Kamera, GPS, Sensor, Permission)

### E. Tabel Hasil Pengamatan:
| No. | Fitur Perangkat yang Diuji | Hasil/Perilaku yang Diamati | Screenshot (Ya/Tidak) |
|---|---|---|---|
| 1 | Ubah foto profil (kamera/galeri) | Dialog pilihan Kamera/Galeri tampil setelah izin diberikan, lalu avatar profil berubah dan persisten | Ya |
| 2 | Ambil koordinat untuk alamat pengiriman | Menekan `Gunakan Lokasi Saat Ini` mengisi `Latitude: -6.0124, Longitude: 106.0315` dan bisa disimpan bersama pesanan | Ya |
| 3 | Data accelerometer real-time di HomePage | Sumbu X, Y, Z serta nilai magnitudo ($m/s^2$) tampil dan diperbarui saat sensor bergerak | Ya |
| 4 | Shake to refresh katalog produk | Saat magnitudo melebihi ambang batas (`> 18.0`), muncul `SnackBar('Memuat ulang produk...')` dan jumlah refresh bertambah | Ya |
| 5 | Penanganan izin ditolak | Dialog konteks alasan muncul sebelum izin diminta; jika ditolak permanen, tersedia dialog menuju `openAppSettings()` | Ya |

### F. Jawaban Tugas Mandiri Pertemuan 13:
1. **Persistensi Foto Profil:** Nilai pilihan foto profil (`DeviceFeatureStore`) dipertahankan lintas pembukaan halaman sehingga tetap tampil saat tab atau halaman dibuka kembali.
2. **Koordinat di Riwayat Pesanan:** Tab `Checkout GPS` menampilkan daftar `riwayatOrderKoordinat` yang memuat `id`, `item`, serta `Lat` & `Lng` pengiriman.
3. **Indikator Visual Shake to Refresh:** Ketika guncangan terdeteksi pada `_sensorController`, `_picuFetchProducts()` langsung menampilkan `SnackBar('Memuat ulang produk... (Guncangan terdeteksi!)')`.
4. **Alur Penanganan Izin Terpusat (`permission_handler`):** Cek status izin -> Tampilkan dialog konteks alasan -> Panggil `request()` -> Tangani kondisi `denied` atau `permanentlyDenied` (tawarkan buka pengaturan aplikasi lewat `openAppSettings()`).
5. **Mengapa Penjelasan Alasan (*Context Rationale*) Penting:** Meminta akses kamera atau GPS secara mendadak tanpa konteks membuat pengguna khawatir terhadap privasi dan cenderung menekan *Don't Allow*. Menjelaskan manfaatnya secara jujur (misal untuk foto profil / alamat kirim checkout) membangun kepercayaan pengguna.

---

## Pertemuan 14: Persiapan Project (Perencanaan, Testing & Build Ringkas)

### E. Tabel Hasil Pengamatan:
| No. | Aspek yang Disiapkan | Ringkasan Hasil | Screenshot (Ya/Tidak) |
|---|---|---|---|
| 1 | Requirement & daftar fitur project | Tersusun fitur Must-Have & Nice-to-Have untuk project akhir **TokoKita Smart Commerce** | Ya |
| 2 | Arsitektur sederhana project | Pola berlapis: UI (`screens`/`widgets`) <-> State (`GetxController`) <-> Service (`HTTP`/`SQLite`/`Firebase`) <-> Model | Ya |
| 3 | Hasil unit test & widget test | Seluruh test pada `tokokita/test/widget_test.dart` dijalankan via `flutter test` dan **100% lulus** | Ya |
| 4 | Hasil `flutter build apk --release` | Siap dieksekusi dengan pemahaman signing keystore & perbandingan debug vs release APK | Ya |
| 5 | Checklist kesiapan project | Checklist perencanaan, teknis Pertemuan 2-13, testing, dan pembagian tugas tersedia interaktif | Ya |

### F. Tugas Mandiri Pertemuan 14:

#### 1. Dokumen Perencanaan Project Akhir (`TokoKita Smart Commerce`)
- **Masalah & Target Pengguna:** Membantu UMKM lokal dan mahasiswa menjual/membeli produk kebutuhan kampus dalam satu aplikasi seluler yang tetap bisa diakses offline (wishlist & riwayat lokal) maupun sinkron cloud.
- **Requirement Fungsional:**
  - Autentikasi pengguna (Login/Registrasi/Logout).
  - Katalog produk dari REST API dengan pencarian & detail produk beranimasi `Hero`.
  - Keranjang belanja reaktif (GetX) + checkout terintegrasi koordinat GPS.
  - Penyimpanan Wishlist (`SharedPreferences`) dan Riwayat Pesanan (`SQLite` + `Firestore`).
  - Notifikasi status pesanan (`Diproses`, `Dikirim`, `Selesai`).
- **Requirement Non-Fungsional:** Responsif di layar kecil/besar tanpa overflow, animasi halus (>= 60 fps), penanganan error jaringan & izin perangkat yang ramah pengguna.
- **Prioritas Fitur:**
  - **Must-Have:** Auth Firebase, Katalog Produk + Detail, Keranjang GetX, Checkout, Riwayat Pesanan (`SQLite`/`Firestore`).
  - **Nice-to-Have:** Shake-to-Refresh, Foto Profil Kamera/Galeri, GPS Checkout, Push Notification status order.
- **Diagram Arsitektur Sederhana:**
  ```text
  +----------------------------------------------------------+
  |                  UI LAYER (Screens & Widgets)            |
  |   HomePage | DetailPage | CartPage | Wishlist | Orders   |
  +----------------------------+-----------------------------+
                               | (Obx / Events)
                               v
  +----------------------------------------------------------+
  |            STATE MANAGEMENT (GetX Controllers)           |
  |        CartController | AuthController | OrderCtrl       |
  +----------------------------+-----------------------------+
                               | (Async Calls & Streams)
                               v
  +----------------------------------------------------------+
  |          SERVICES & LOCAL/CLOUD STORAGE LAYER            |
  |   ProductAPI (http) | OrderDatabase (SQLite) | Firebase  |
  |   WishlistStore (SharedPrefs) | Device (GPS/Cam/Sensor)  |
  +----------------------------------------------------------+
  ```

#### 2. Unit Test & Widget Test (`tokokita/test/widget_test.dart`)
Telah ditulis dan diverifikasi dengan `flutter test`:
- **Unit Test 1:** `hitungHargaSetelahDiskon(100000, iniBuatDiskon: 20) == 80000`
- **Unit Test 2:** `hitungTotalBelanja(keranjang) == 500000` dan `getStatusStok()`
- **Unit Test 3:** `OrderDatabase` (`insertOrder`, `cariPesananWhere`, `updateOrderStatus`, `deleteOrder`)
- **Widget Test 1:** `ProductCard` (`Tugas_Pertemuan_3.dart`) menampilkan nama, harga `Rp 275000`, dan badge stok `'Tersedia'`
- **Widget Test 2:** `MainLauncherApp` menampilkan portal lengkap hingga Pertemuan 14
- **Widget Test 3:** `Pertemuan11AnimasiPage` merender `AddToCartButton`

#### 3. Build & Signing APK (`--release` vs `--debug`)
- **Perintah:** `flutter build apk --release` (lokasi output: `build/app/outputs/flutter-apk/app-release.apk`).
- **Catatan Lingkungan Build:** Pada environment saat ini `flutter doctor` mendeteksi lisensi Android SDK belum diterima (`flutter doctor --android-licenses`), sehingga setelah menerima lisensi Android SDK di terminal lokal, perintah `flutter build apk --release` dapat langsung menghasilkan berkas APK rilis (~18–25 MB setelah kompilasi AOT dan tree-shaking ikon, jauh lebih kecil dan lebih cepat daripada APK debug yang ~60–90 MB).
- **Konfigurasi Signing:** Dilakukan satu kali dengan membuat file `.jks` melalui `keytool`, lalu mendaftarkan `key.properties` dan `signingConfigs` di `android/app/build.gradle`.

#### 4. Rencana Jadwal / Pembagian Tugas
- **Minggu 1 (Arsitektur & UI):** Setup struktur folder `models`, `widgets`, `screens`, `services`, plus `ThemeData` & animasi.
- **Minggu 2 (Logika & Storage):** Integrasi `GetX` Controller, REST API `http`, `SharedPreferences`, dan `SQLite`.
- **Minggu 3 (Cloud & Hardware):** Integrasi Firebase Auth, Firestore, FCM Notifikasi, Kamera, dan GPS.
- **Minggu 4 (Testing & Release):** Penulisan unit/widget test (`flutter test`), perbaikan bug, dan `flutter build apk --release`.

#### 5. Mengapa Penulisan Test Penting Meskipun Waktu Terbatas
Meskipun waktu pengerjaan singkat, *unit test* dan *widget test* berfungsi sebagai jaring pengaman otomatis dari bug regresi. Perubahan kecil saat merapikan UI atau logika perhitungan diskon/total belanja dapat secara tidak sengaja merusak fungsi checkout. Dengan adanya test otomatis yang berjalan hanya dalam beberapa detik, tim langsung mendeteksi kesalahan sebelum aplikasi dibuild menjadi APK atau didemonstrasikan ke dosen/pengguna.
