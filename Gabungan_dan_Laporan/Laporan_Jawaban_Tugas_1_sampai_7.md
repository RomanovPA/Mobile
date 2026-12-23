# KUMPULAN JAWABAN TUGAS MANDIRI & ANALISIS PRAKTIKUM 1 - 7
**Mata Kuliah:** Pemrograman Mobile  
**Framework:** Flutter (Dart) & GetX  
**Studi Kasus:** Project TokoKita  

---

## Pertemuan 1: Pengantar Mobile Programming & Ekosistem Flutter/Dart

### Jawaban Tugas Mandiri:
1. **Perbedaan Utama Pengembangan Aplikasi Native vs Cross-Platform:**
   - **Native:** Dikembangkan secara eksklusif untuk satu sistem operasi menggunakan bahasa pemrograman dan SDK resmi pabrikan platform (contoh: Kotlin/Java untuk Android di Android Studio, atau Swift/Objective-C untuk iOS di Xcode). Keunggulannya adalah performa optimal dan akses langsung ke seluruh API perangkat keras, namun memerlukan dua tim atau basis kode terpisah yang menaikkan biaya dan waktu pengembangan.
   - **Cross-Platform:** Dikembangkan menggunakan satu basis kode (single codebase) yang dapat dijalankan di berbagai sistem operasi sekaligus (Android, iOS, Web, Desktop). Contoh terbaiknya adalah **Flutter** yang mengompilasi kode Dart langsung ke kode mesin asli tanpa jembatan perantara.

2. **Tiga Package Populer di pub.dev:**
   - `http`: Package standar untuk melakukan komunikasi jaringan HTTP (REST API: GET, POST, PUT, DELETE).
   - `get` (GetX): Framework serbaguna yang menyediakan state management reaktif, navigasi rute tanpa BuildContext, dan dependency injection.
   - `google_fonts`: Package untuk memuat ratusan pilihan font Google secara dinamis tanpa perlu mengunduh file `.ttf` secara manual.

3. **Fungsi Berkas `pubspec.yaml`:**
   - Merupakan berkas manifes dan konfigurasi utama pada proyek Flutter. Berfungsi untuk mendefinisikan identitas proyek (nama, deskripsi, versi), mendaftarkan dependensi pustaka pihak ketiga (`dependencies` dan `dev_dependencies`), serta mendaftarkan aset statis (gambar, ikon, font lokal).

4. **Perbedaan Hot Reload dan Hot Restart:**
   - **Hot Reload:** Menyuntikkan pembaruan kode secara instan ke Dart VM yang sedang berjalan tanpa mematikan aplikasi dan **tanpa mereset state** (nilai variabel dan posisi layar saat itu tetap dipertahankan).
   - **Hot Restart:** Memulai ulang aplikasi dari fungsi `main()` awal sehingga **seluruh state aplikasi direset kembali ke kondisi default**, berguna saat kita mengubah state awal (`initState`) atau struktur dependensi.

5. **Mengapa Flutter Mendekati Native (Rendering Engine):**
   - Flutter tidak menggunakan WebView ataupun jembatan penerjemah (bridge) ke widget bawaan OEM seperti framework cross-platform generasi lama. Flutter membawa mesin render grafis mandiri (**Skia** / **Impeller**) yang langsung menggambar setiap piksel antarmuka ke kanvas layar secara langsung melalui GPU pada 60-120 fps.

---

## Pertemuan 2: Dasar Dart & Model Data

### Jawaban Tugas Mandiri:
1. **Method `getStatusStok()` pada Class `Product`:**
   ```dart
   String getStatusStok() {
     if (stock <= 0) return "Habis";
     if (stock < 5) return "Stok Terbatas";
     return "Tersedia";
   }
   ```
2. **List 8 Produk Dummy TokoKita:**
   - Tersedia di file `Tugas_Pertemuan_2.dart` mencakup kategori Elektronik, Fashion, dan Makanan dengan variasi stok dan diskon.
3. **Function `hitungTotalBelanja`:**
   ```dart
   double hitungTotalBelanja(List<Product> keranjang) {
     double totalHargaSemua = 0.0;
     for (var barang in keranjang) {
       totalHargaSemua += barang.price;
     }
     return totalHargaSemua;
   }
   ```
4. **Alasan Pemilihan Tipe Data dan Modifier:**
   - `final`: Digunakan pada atribut class `Product` agar bersifat immutable (tidak dapat diubah sembarangan setelah diinisialisasi oleh constructor, menjamin integritas data).
   - `int`: Digunakan untuk `id` dan `stock` karena bernilai bilangan bulat cacah.
   - `double`: Digunakan untuk `price` dan diskon untuk mendukung nilai pecahan atau konversi mata uang.
   - `String?` (Nullable): Digunakan pada properti `description` karena deskripsi produk bersifat opsional (boleh tidak diisi / bernilai null).
5. **Pentingnya Merancang Model Data Sejak Awal:**
   - Model data berfungsi sebagai kontrak struktur data (cetak biru) aplikasi. Dengan menetapkan class `Product` di awal, kita mempermudah pembuatan UI (widget tree), mempermudah integrasi state management (CartController), dan mempercepat mapping data JSON dari REST API pada pertemuan berikutnya.

---

## Pertemuan 3: Widget Dasar (Stateless vs Stateful, Lifecycle)

### Jawaban Tugas Mandiri:
1. **Tabel Perbandingan `StatelessWidget` vs `StatefulWidget`:**
   | Aspek | StatelessWidget | StatefulWidget |
   |---|---|---|
   | **Sifat** | Statis / Immutable | Dinamis / Mutable |
   | **State Internal** | Tidak memiliki state internal | Memiliki objek `State` terpisah |
   | **Pemicu Render Ulang** | Hanya saat widget induk diperbarui | Dipicu oleh pemanggilan fungsi `setState()` |
   | **Contoh pada TokoKita** | `PriceLabel`, `StockBadge`, `CategoryTag` | `ProductCard` (status tombol favorit `isFavorite`) |

2. **Urutan Pemanggilan Lifecycle `StatefulWidget`:**
   - `initState()`: Dipanggil tepat satu kali saat widget pertama kali disisipkan ke dalam widget tree.
   - `build()`: Dipanggil setelah `initState()` dan dipanggil ulang setiap kali `setState()` dijalankan.
   - `dispose()`: Dipanggil saat widget dilepas secara permanen dari widget tree (misalnya saat berpindah layar atau dihapus).

3. **Mengapa Status Favorit Hilang Saat Aplikasi Ditutup:**
   - Karena variabel `isFavorite` disimpan di memori kerja (RAM) sementara di dalam objek State. Ketika aplikasi ditutup, sistem operasi membebaskan seluruh alokasi memori tersebut. Agar permanen, diperlukan penyimpanan lokal (Local Storage) seperti `shared_preferences`, SQLite, Hive, atau database server via REST API.

---

## Pertemuan 4: Layout & UI (Row, Column, Container, Stack, ListView)

### Jawaban Tugas Mandiri:
1. **Perbedaan `Expanded` dan `Flexible`:**
   - **Expanded:** Memaksa widget anak mengisi seluruh sisa ruang kosong yang tersedia pada sumbu utama (tight fit / `FlexFit.tight`).
   - **Flexible:** Mengizinkan widget anak menyesuaikan ukurannya dengan fleksibel hingga batas maksimum sisa ruang, namun tidak memaksanya memenuhi seluruh ruang jika kontennya kecil (loose fit / `FlexFit.loose`).
2. **Mengapa `ListView.builder` Lebih Disarankan (Lazy Loading):**
   - `ListView` biasa merender seluruh elemen daftar sekaligus ke memori saat widget dibuat, sehingga boros memori jika data berjumlah puluhan atau ratusan. `ListView.builder` menerapkan konsep **lazy loading / on-demand rendering**, yaitu hanya merender widget yang sedang terlihat di layar (viewport) ponsel saat digulir, sehingga performa scroll tetap ringan dan mulus.
3. **Penyebab Layout Overflow dan Cara Mengatasinya:**
   - Overflow sering terjadi jika teks nama produk terlalu panjang di dalam `Row`.
   - **Solusi:** Membungkus `Column` teks dengan `Expanded` dan menambahkan properti `maxLines` serta `overflow: TextOverflow.ellipsis` pada widget `Text`.

---

## Pertemuan 5: Navigasi & Routing

### Jawaban Tugas Mandiri:
1. **Perbedaan Metode Navigasi:**
   - `Navigator.push()`: Menumpuk halaman baru di atas tumpukan (stack) navigasi. Pengguna dapat menekan tombol kembali untuk menuju layar sebelumnya.
   - `Navigator.pushReplacement()`: Mengganti halaman aktif saat ini dengan halaman baru (menutup halaman lama sehingga tidak bisa di-back). Contoh: Navigasi dari Layar Login ke Beranda Utama.
   - `Navigator.pushAndRemoveUntil()`: Membersihkan seluruh tumpukan halaman lama hingga kondisi rute tertentu terpenuhi. Contoh: Alur setelah selesai Pembayaran/Logout agar pengguna tidak bisa kembali ke halaman transaksi sebelumnya.
2. **Keuntungan `go_router` untuk Pengembangan TokoKita:**
   - Mendukung **deep linking** secara deklaratif menggunakan path URI (contoh: `/produk/:id`), mempermudah pengelolaan rute di platform web, serta menyediakan fitur **ShellRoute** untuk navigasi tab `BottomNavigationBar` yang persisten tanpa mereset state halaman anak.

---

## Pertemuan 6: State Management dengan GetX

### Jawaban Tugas Mandiri:
1. **Perbandingan `setState` vs `GetX`:**
   | Aspek | setState | GetX (Obx & GetxController) |
   |---|---|---|
   | **Cakupan State** | Lokal pada satu widget | Global / Terpusat lintas halaman |
   | **Pemisahan Logika** | Logika bisnis bercampur dengan kode UI | Logika bisnis terpisah bersih di Controller |
   | **Re-render** | Membangun ulang seluruh subtree widget | Sangat efisien, hanya merender widget di dalam `Obx` |
   | **Kebutuhan Context** | Wajib menggunakan `BuildContext` | Tidak membutuhkan `BuildContext` (`Get.to()`, `Get.find()`) |

2. **Mengapa Keranjang TokoKita Memerlukan GetX:**
   - Data keranjang belanja adalah data bersama (*application state*) yang harus sinkron di banyak lokasi sekaligus: jumlah item di badge AppBar, daftar belanja di halaman keranjang, dan total pembayaran di halaman checkout. Menggunakan GetX membuat data tersimpan di satu Controller (`CartController`) dan otomatis memperbarui tampilan di mana saja secara reaktif tanpa perlu mengoper callback yang rumit.

---

## Pertemuan 7: HTTP Networking & Konsumsi REST API

### Jawaban Tugas Mandiri:
1. **Alur Request - Parsing - Tampilkan Data:**
   - **Request:** Memanggil `ProductService.fetchProducts()` yang menjalankan `http.get()` ke endpoint Fake Store API.
   - **Response:** Menerima respon HTTP dengan `statusCode == 200` dan `body` berupa string JSON.
   - **Parsing:** String JSON di-decode dengan `jsonDecode()` menjadi List Map, lalu dipetakan ke objek `Product` melalui constructor `Product.fromJson()`.
   - **Tampilkan:** Widget `FutureBuilder` memantau proses: menampilkan `CircularProgressIndicator` saat memuat, menampilkan tombol coba lagi jika gagal, dan merender `ListView.builder` saat data sukses didapatkan.
2. **Pengecekan `statusCode` Meskipun Tanpa Exception:**
   - Blok `try-catch` hanya menangkap kesalahan level jaringan (seperti koneksi terputus atau timeout). Jika server merespons dengan kode kesalahan HTTP seperti **404 (Not Found)** atau **500 (Internal Server Error)**, library `http` tetap menganggapnya sebagai respon yang valid dan tidak melempar exception! Maka pengecekan `if (response.statusCode == 200)` mutlak wajib dilakukan.
