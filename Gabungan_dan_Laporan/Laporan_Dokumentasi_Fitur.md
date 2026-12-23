# 📱 LAPORAN & DOKUMENTASI FITUR APLIKASI PEMROGRAMAN MOBILE
> **Mata Kuliah**: Pemrograman Mobile  
> **Target Pembaca**: Mahasiswa Pemula / Orang Awam Coding  
> **Konsep Dasar**: Analogi Balok LEGO (*Widget Tree*), Bahasa Terbaca (*Literal Naming*), dan Alur Data Sederhana.

---

## 💡 PENGANTAR: BAGAIMANA CARA KERJA FLUTTER UNTUK ORANG AWAM?

Sebelum masuk ke rincian setiap fitur, mari kita bayangkan pembuatan aplikasi Flutter seperti **menyusun balok mainan LEGO**:
1. **Widget**: Semua hal yang tampil di layar (teks, tombol, gambar, kartu, spasi) adalah sebuah *Widget* (balok).
2. **Widget Tree (Pohon Balok)**: Balok disusun bertingkat. Ada balok induk (seperti rangka rumah `Scaffold`), di dalamnya ada ruangan (`Column`), dan di dalam ruangan ada perabotan (`Text`, `ElevatedButton`).
3. **State (Ingatan Aplikasi)**: Data yang bisa berubah-ubah, misalnya daftar makanan yang bertambah atau angka keranjang yang naik.
4. **`setState()`**: Tombol alarm yang kita tekan saat ada data berubah: *"Hei Flutter, datanya baru saja diubah, tolong cat/gambar ulang tampilan layarnya ya!"*.

---

## 🍽️ 1. DOKUMENTASI LENGKAP FITUR UTS (PENCATAT MENU KANTIN)

Aplikasi UTS ini dirancang sesuai **100% Persis** dengan naskah soal dan diagram **Gambar 1** & **Gambar 2**. Terdapat 2 variasi gaya font novel online: **Versi WuxiaWorld** (*Font Lora / Nuansa Hangat Klasik*) dan **Versi Webnovel** (*Font Literata / Nuansa Modern Navy*).

```mermaid
flowchart TD
    A["Halaman Daftar Menu (Gambar 1)"] -->|"Tekan Item Menu (Get.to)"| B["Halaman Detail Menu"]
    A -->|"Tekan Tombol + (Get.to)"| C["Halaman Tambah Menu (Gambar 2)"]
    C -->|"Simpan & Validasi Sukses (Get.back)"| A
```

---

### A. Soal 1: Custom Widget Teks Reusable (`CustomText`)
* **Kenapa fitur ini dibuat?**  
  Pada aplikasi biasa, jika kita ingin membuat teks berwarna cokelat dengan ukuran 15 dan font khusus, kita harus mengetikkan `TextStyle(fontFamily: ..., fontSize: 15, color: ...)` berulang-ulang di puluhan baris kode. Itu membuat kode panjang dan membingungkan pemula.
* **Solusi Syntax**:  
  Dibuat sebuah balok cetakan bernama `CustomText` turunan dari `StatelessWidget`.
* **Mengapa `StatelessWidget`?**  
  Karena teks tersebut tugasnya hanya "menerima tulisan lalu menampilkan". Teks tidak perlu mengingat atau merubah dirinya sendiri.
* **Mengapa Memilih Font Lora / Literata dari `google_fonts`?**
  * *Versi WuxiaWorld (`GoogleFonts.lora`)*: Font Lora adalah tipe *serif* kontemporer dengan lekukan elegan. Sangat khas dipakai pada situs bacaan web novel wuxia/fantasi karena tidak melelahkan mata saat membaca daftar menu yang panjang dan memberikan kesan klasik/hangat.
  * *Versi Webnovel (`GoogleFonts.literata`)*: Font Literata dirancang khusus oleh Google untuk kenyamanan membaca buku digital di berbagai resolusi layar. Garis hurufnya kokoh, bersih, dan modern.

---

### B. Soal 2: Halaman Daftar Menu Kantin (Hierarki Gambar 1)
Mengikuti hierarki wajib: `Scaffold` ➔ `AppBar` ➔ `Column` ➔ `Padding` ➔ `Expanded` ➔ `ListView.builder` ➔ `Card` ➔ `ListTile` ➔ `FloatingActionButton`.

#### 1. Penyimpanan Data Awal (`daftarMenuKantin`)
* **Syntax yang Dipakai**:
  ```dart
  final List<Map<String, dynamic>> daftarMenuKantin = [
    {'nama': 'Nasi Ayam Katsu', 'harga': 18000},
    {'nama': 'Nasi Ayam Celup', 'harga': 17000},
    ...
  ];
  ```
* **Alasan Algoritma**:  
  Bagi pemula, `List` (daftar urut) yang berisi `Map` (pasangan kunci-nilai seperti `nama` dan `harga`) adalah cara termudah menyimpan data di dalam memori HP tanpa perlu pusing menyambungkan database SQL atau Firebase terlebih dahulu.

#### 2. Menampilkan Data dengan `ListView.builder`
* **Mengapa tidak pakai `SingleChildScrollView` + `Column` biasa?**  
  Jika kita punya 100 menu makanan dan merendernya sekaligus dengan `Column`, HP bisa menjadi lemot. `ListView.builder` bekerja cerdas: ia **hanya merender makanan yang saat itu terlihat di layar HP**. Saat layar digulir (scroll), barulah menu berikutnya dimuat ke layar.

#### 3. Komponen Kartu Menu (`Card` & `ListTile`)
* **`leading` (Ikon Piring Sendok Garpu)**:  
  Menggunakan `Icons.dinner_dining`. Ini adalah ikon gratis bawaan resmi Material Icons Flutter yang melambangkan piring makan dengan sendok dan garpu di sampingnya, sesuai permintaan instruksi tanpa perlu aset gambar luar.
* **`title` & `subtitle`**:  
  `title` diisi `CustomText(namaMenu)` dan `subtitle` diisi `CustomText('Rp $hargaMenu')` sesuai aturan soal.
* **`trailing` (Ikon Panah `>` / `Icons.arrow_forward_ios`)**:  
  Ikon ini memberi petunjuk visual kepada pengguna bahwa baris menu ini bisa disentuh untuk membuka halaman berikutnya (Detail).
* **Navigasi ke Detail**:  
  Menggunakan `Get.to(() => HalamanDetailMenu(...))`. Jalur ini dipilih karena sintaks GetX sangat simpel (hanya 1 baris), dibanding cara bawaan Flutter yang butuh `Navigator.push(context, MaterialPageRoute(...))`.

#### 4. Tombol Tambah Mengambang (`FloatingActionButton`)
* Diletakkan di pojok kanan bawah dengan ikon tambah (`Icons.add`). Saat dipencet, ia akan "berlayar" ke Halaman Tambah Menu dan siap menunggu kiriman menu baru.

---

### C. Soal 3: Halaman Tambah Menu (Hierarki Gambar 2)
Mengikuti hierarki: `Scaffold` ➔ `AppBar` ➔ `Padding` ➔ `Form` ➔ `Column` ➔ `TextFormField` ➔ `SizedBox` ➔ `TextFormField` ➔ `SizedBox` ➔ `ElevatedButton`.

#### 1. Mengapa Memakai `Form` dan `_formKey`?
* **Alasan Syntax**:  
  `GlobalKey<FormState>()` ibarat seorang "wasit" atau "satpam". Ketika tombol *Simpan Menu* ditekan, kita tidak perlu mengecek satu per satu kolom teks secara manual. Kita cukup panggil:
  ```dart
  if (_formKey.currentState!.validate()) { ... }
  ```
  Wasit akan otomatis memeriksa apakah kolom nama kosong atau apakah kolom harga salah ketik.

#### 2. Jalur Algoritma Validasi Kolom:
* **Kolom Nama**:
  ```dart
  validator: (isiKolom) {
    if (isiKolom == null || isiKolom.trim().isEmpty) {
      return 'Nama menu tidak boleh kosong ya!';
    }
    return null; // Artinya Lolos / Valid
  }
  ```
* **Kolom Harga (Validasi Angka)**:
  ```dart
  validator: (isiKolom) {
    if (isiKolom == null || isiKolom.trim().isEmpty) {
      return 'Harga menu wajib diisi!';
    }
    if (int.tryParse(isiKolom.trim()) == null) {
      return 'Harga harus berupa angka bulat!';
    }
    return null;
  }
  ```
  *Penjelasan*: `int.tryParse()` bertugas mencoba mengubah teks menjadi angka. Jika pengguna mengetik huruf (misal: "sepuluh ribu"), fungsi ini akan mengembalikan nilai kosong (`null`), sehingga sistem tahu bahwa input tersebut bukan angka!

#### 3. Jalur Algoritma Kirim Balik Data (`Get.back` & `setState`)
Ketika tombol ditekan dan lolos validasi:
1. Data dibungkus ke dalam Map: `{'nama': namaBaru, 'harga': hargaBaru}`.
2. Halaman ditutup sambil membawa paket data:  
   `Get.back(result: {'nama': ..., 'harga': ...});`
3. Halaman Daftar Menu menerima paket tersebut:
   ```dart
   final hasil = await Get.to(() => const HalamanTambahMenu());
   if (hasil != null) {
     setState(() {
       daftarMenuKantin.add(hasil); // Masukkan menu baru ke list
     });
   }
   ```
4. Dengan fungsi `setState()`, Flutter langsung menggambar ulang layar dan menu baru langsung tampil di urutan terbawah!

---

## 📚 2. DOKUMENTASI FITUR TUGAS PERTEMUAN (1 s.d. 7)

Tiap tugas dikerjakan dalam file terpisah agar mudah di-screenshot dan dipahami perkembangannya dari minggu ke minggu:

| File Tugas | Materi Pokok | Mengapa Syntax Ini Dipakai? (Penjelasan Awam) |
| :--- | :--- | :--- |
| **`Tugas_Pertemuan_1.dart`** | Starter & Counter | Memahami struktur dasar aplikasi Flutter dan melihat langsung bagaimana logika `_counter++` mengubah angka di layar melalui tombol tambah. |
| **`Tugas_Pertemuan_2.dart`** | Dart Dasar & OOP | Menggunakan class `Product` dan turunan `DiscountedProduct`. Memisahkan logika perhitungan (diskon, status ketersediaan stok) dari tampilan, lalu mencetak hasilnya di terminal. |
| **`Tugas_Pertemuan_3.dart`** | Widget Modular & Love | Membuat widget `ProductCard` mandiri. Fitur Love dibuat dengan `StatefulWidget` tersendiri agar saat di-klik, hanya tombol Love itu saja yang berubah warna (efisien baterai dan RAM HP). |
| **`Tugas_Pertemuan_4.dart`** | Layout Stack & Positioned | Menggunakan `Stack` agar stiker diskon `-20%` dan badge stok bisa "menempel/menumpuk" tepat di pojok foto produk (mirip Shopee/Tokopedia). |
| **`Tugas_Pertemuan_5.dart`** | Navigasi & Named Routes | Menggunakan `Navigator.pushNamed` dan `BottomNavigationBar` 3 tab (Katalog, Keranjang, Profil) agar pengguna bisa berpindah layar secara teratur. |
| **`Tugas_Pertemuan_6.dart`** | State Management GetX | Menggantikan `setState` dengan `CartController` dan `Obx`. Nilai keranjang belanja di pojok atas otomatis bertambah dari halaman mana pun tanpa perlu oper data lewat parameter panjang. |
| **`Tugas_Pertemuan_7.dart`** | REST API & Internet | Menggunakan `http.get` dari Fakestore API dan `FutureBuilder`. Layar secara cerdas menampilkan lingkaran berputar saat internet lambat dan menampilkan tombol "Coba Lagi" jika koneksi terputus. |

---

## ☕ 3. DOKUMENTASI FITUR QUIZ MOBILE (KOPIKITA)

* **Tujuan**: Membangun prototipe aplikasi pemesanan coffee shop lengkap 3 layar:
  1. **Layar 1 (Katalog Kopi)**: Menampilkan menu kopi dengan kategori, harga, dan rating.
  2. **Layar 2 (Detail Pesanan)**: Pengguna bisa memilih ukuran cup (Regular / Large), level gula (Normal / Less), dan mengatur kuantitas pesanan (+ / -).
  3. **Layar 3 (Konfirmasi Sukses)**: Struk pemesanan digital dengan rincian total biaya yang dihitung otomatis.
* **Alasan Algoritma Perhitungan**:  
  `Total = (Harga Dasar + Tambahan Ukuran) x Jumlah Pesanan`. Logika ini dikapsulkan dalam state sehingga saat tombol `+` ditekan, angka total langsung terhitung seketika di layar.

---

## 🚀 4. DOKUMENTASI PROYEK GABUNGAN (PROGRESS 1 s.d. 7)

File `Gabungan_Progress_Tugas_1_sampai_7.dart` adalah **karya puncak integrasi**. 
Seluruh komponen dari Pertemuan 1 hingga 7 digabungkan:
1. **Model OOP Pertemuan 2**: Mengatur aturan harga dan diskon produk.
2. **Widget Modular Pertemuan 3**: `PriceLabel`, `StockBadge`, `CategoryTag`.
3. **Layout Stack Pertemuan 4**: Tampilan kartu produk modern dengan foto dan badge menumpuk.
4. **Navigasi Pertemuan 5**: Perpindahan mulus dari katalog menuju layar detail produk.
5. **GetX State Management Pertemuan 6**: Pengelolaan keranjang belanja terpusat (tambah kuantitas, kurangi, checkout).
6. **Integrasi REST API Pertemuan 7**: Mengambil data produk langsung dari server publik internet dengan penanganan status loading dan error.

---

## 📖 5. KAMUS ISTILAH CODING FLUTTER UNTUK PEMULA

* **Widget**: Setiap komponen penyusun tampilan aplikasi (ibarat balok LEGO).
* **StatelessWidget**: Balok tampilan mati/pasif yang tidak bisa berubah sendiri setelah digambar (contoh: teks judul biasa, ikon statis).
* **StatefulWidget**: Balok tampilan hidup yang bisa berubah bentuk atau warna saat ada interaksi pengguna (contoh: saklar on/off, formulir ketik, tombol love).
* **`setState()`**: Perintah untuk meminta sistem Flutter menggambar ulang layar karena datanya telah diperbarui.
* **GetX**: Alat bantu (library) agar perpindahan halaman dan pengelolaan data keranjang antar halaman menjadi sangat ringkas hanya dalam 1 baris kode.
* **Validation**: Proses pemeriksaan keamanan data sebelum disimpan (misal: memastikan harga tidak boleh diketik huruf).
* **FutureBuilder**: Widget cerdas yang bertugas menunggu kiriman data dari internet sambil menampilkan roda animasi berputar.
