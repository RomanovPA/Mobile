// =======================================================================
// UNIVERSITAS SULTAN AGENG TIRTAYASA
// FAKULTAS TEKNIK - JURUSAN INFORMATIKA
// UJIAN TENGAH SEMESTER (UTS) GANJIL 2026/2027
// Mata Kuliah: Pemrograman Mobile
// Dosen Pengampu: Royan Habibie Sukarna
// Studi Kasus: Aplikasi Pencatat Menu Kantin Sederhana
// VERSI: TEMA ARCHIVE OF OUR OWN / AO3 (Font: Crimson Pro & Header: Crimson Red)
// =======================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

// =======================================================================
// SOAL 1: CUSTOM WIDGET TEKS REUSABLE (Ketentuan A & C)
// =======================================================================

// Alasan Desain: Mengadopsi identitas visual Archive of Our Own (AO3) dengan warna utama
// Crimson Red (#990000) dan font Crimson Pro dari Google Fonts. Tipografi serif sastra ini
// sangat legibel, formal, dan memberikan kenyamanan membaca maksimal khas arsip karya literatur.
class CustomText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;

  const CustomText(
    this.text, {
    super.key,
    this.fontSize = 14.0,
    this.fontWeight = FontWeight.normal,
    this.color = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.crimsonPro(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
    );
  }
}

// =======================================================================
// ENTRY POINT APLIKASI (GetMaterialApp)
// =======================================================================

void main() {
  runApp(const KantinAppAO3());
}

class KantinAppAO3 extends StatelessWidget {
  const KantinAppAO3({super.key});

  @override
  Widget build(BuildContext context) {
    // Package get digunakan untuk navigasi: GetMaterialApp
    return GetMaterialApp(
      title: 'Pencatat Menu Kantin - Versi AO3',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Palet warna merah crimson khas Archive of Our Own (AO3) #990000
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF990000)),
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
        useMaterial3: true,
      ),
      home: const HalamanDaftarMenu(),
    );
  }
}

// =======================================================================
// SOAL 2: HALAMAN DAFTAR MENU (Sesuai Persis dengan Hierarki Gambar 1)
//
// Hierarki Gambar 1:
// Scaffold
// ├── appBar: AppBar
// │   └── title: Text (CustomText)
// ├── body: Column
// │   ├── Padding
// │   │   └── Text (CustomText)
// │   └── Expanded
// │       └── ListView.builder
// │           └── Card
// │               └── ListTile
// │                   ├── leading: Icon (dinner_dining: sendok garpu & piring di tengah)
// │                   ├── title: Text (CustomText)
// │                   ├── subtitle: Text (CustomText)
// │                   └── trailing: Icon
// └── floatingActionButton: FloatingActionButton
//     └── Icon
// =======================================================================

class HalamanDaftarMenu extends StatefulWidget {
  const HalamanDaftarMenu({super.key});

  @override
  State<HalamanDaftarMenu> createState() => _HalamanDaftarMenuState();
}

class _HalamanDaftarMenuState extends State<HalamanDaftarMenu> {
  // 7 Menu Kantin sesuai permintaan
  final List<Map<String, dynamic>> daftarMenuKantin = [
    {'nama': 'Nasi Ayam Katsu', 'harga': 18000},
    {'nama': 'Nasi Ayam Celup', 'harga': 17000},
    {'nama': 'Nasi Ayam Sambel Ijo', 'harga': 16000},
    {'nama': 'Nasi Goreng + Telor', 'harga': 15000},
    {'nama': 'Bakso', 'harga': 14000},
    {'nama': 'Es Teh Manis', 'harga': 4000},
    {'nama': 'Good Day Freeze', 'harga': 5000},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(
          'Daftar Menu Kantin - AO3 Theme',
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        backgroundColor: const Color(0xFF990000), // Crimson Red AO3
        centerTitle: true,
        elevation: 2.0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: const CustomText(
              'Menu Tersedia Hari Ini (Kantin Mahasiswa):',
              fontSize: 15.0,
              fontWeight: FontWeight.w600,
              color: Color(0xFF990000),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: daftarMenuKantin.length,
              itemBuilder: (context, index) {
                final item = daftarMenuKantin[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  elevation: 1.5,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Color(0xFFE5E7EB), width: 1.0),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: ListTile(
                    // Ikon Sendok Garpu dengan Piring di tengah (Icons.dinner_dining - Free Material Icon)
                    leading: const Icon(
                      Icons.dinner_dining,
                      color: Color(0xFF990000),
                      size: 28.0,
                    ),
                    title: CustomText(
                      item['nama'].toString(),
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                    subtitle: CustomText(
                      'Rp ${item['harga']}',
                      fontSize: 14.0,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16.0,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      // Ketika item ditekan, buka halaman detail menggunakan Get.to()
                      Get.to(() => HalamanDetailMenu(
                            namaMenu: item['nama'].toString(),
                            hargaMenu: item['harga'] as int,
                          ));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // Tombol FloatingActionButton membuka halaman tambah menu menggunakan Get.to()
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF990000),
        foregroundColor: Colors.white,
        tooltip: 'Tambah Menu Kantin',
        child: const Icon(Icons.add),
        onPressed: () async {
          // Buka halaman tambah menu dan menunggu hasil kembalian (result)
          final dataBaru = await Get.to(() => const HalamanTambahMenu());

          // Jika ada hasil yang dikembalikan, tambahkan ke list dan update tampilan
          if (dataBaru != null && dataBaru is Map<String, dynamic>) {
            setState(() {
              daftarMenuKantin.add(dataBaru);
            });

            Get.snackbar(
              'Berhasil',
              'Menu "${dataBaru['nama']}" berhasil ditambahkan!',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFF990000),
              colorText: Colors.white,
              duration: const Duration(seconds: 2),
            );
          }
        },
      ),
    );
  }
}

// =======================================================================
// HALAMAN DETAIL MENU (Bisa kembali ke daftar)
// =======================================================================

class HalamanDetailMenu extends StatelessWidget {
  final String namaMenu;
  final int hargaMenu;

  const HalamanDetailMenu({
    super.key,
    required this.namaMenu,
    required this.hargaMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(
          'Detail Menu Kantin',
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        backgroundColor: const Color(0xFF990000),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(), // Navigasi kembali menggunakan Get.back()
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  shape: BoxShape.circle,
                ),
                // Ikon Sendok Garpu & Piring di tengah
                child: const Icon(
                  Icons.dinner_dining,
                  size: 55,
                  color: Color(0xFF990000),
                ),
              ),
              const SizedBox(height: 24.0),
              CustomText(
                namaMenu,
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              const SizedBox(height: 12.0),
              CustomText(
                'Harga: Rp $hargaMenu',
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF990000),
              ),
              const SizedBox(height: 32.0),
              SizedBox(
                width: 200,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF990000),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back),
                  label: const CustomText(
                    'Kembali ke Menu',
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    Get.back();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =======================================================================
// SOAL 3: HALAMAN TAMBAH MENU (Sesuai Persis dengan Hierarki Gambar 2)
//
// Hierarki Gambar 2:
// Scaffold
// ├── appBar: AppBar
// │   └── title: Text (CustomText)
// └── body: Padding
//     └── Form
//         └── Column
//             ├── TextFormField
//             ├── SizedBox
//             ├── TextFormField
//             ├── SizedBox
//             └── ElevatedButton
//                 └── Text (CustomText)
// =======================================================================

class HalamanTambahMenu extends StatefulWidget {
  const HalamanTambahMenu({super.key});

  @override
  State<HalamanTambahMenu> createState() => _HalamanTambahMenuState();
}

class _HalamanTambahMenuState extends State<HalamanTambahMenu> {
  // GlobalKey untuk validasi Form sesuai hierarki
  final _kunciFormulir = GlobalKey<FormState>();

  final _pengontrolNama = TextEditingController();
  final _pengontrolHarga = TextEditingController();

  @override
  void dispose() {
    _pengontrolNama.dispose();
    _pengontrolHarga.dispose();
    super.dispose();
  }

  void _simpanDataMenu() {
    // Validasi form: semua kolom wajib lolos validasi
    if (_kunciFormulir.currentState!.validate()) {
      final String namaMenu = _pengontrolNama.text.trim();
      final int hargaMenu = int.parse(_pengontrolHarga.text.trim());

      // Kirim data menu baru kembali ke halaman daftar menggunakan Get.back(result: ...)
      Get.back(result: {
        'nama': namaMenu,
        'harga': hargaMenu,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(
          'Tambah Menu Kantin Baru',
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        backgroundColor: const Color(0xFF990000),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _kunciFormulir,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. TextFormField Kolom Nama (tidak boleh kosong)
              TextFormField(
                controller: _pengontrolNama,
                decoration: InputDecoration(
                  labelText: 'Nama Menu Makanan / Minuman',
                  hintText: 'Contoh: Nasi Rendang Ayam',
                  prefixIcon: const Icon(Icons.restaurant_menu, color: Color(0xFF990000)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Color(0xFF990000), width: 2.0),
                  ),
                ),
                validator: (nilaiInput) {
                  if (nilaiInput == null || nilaiInput.trim().isEmpty) {
                    return 'Kolom nama menu tidak boleh kosong ya!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),

              // 2. TextFormField Kolom Harga (tidak boleh kosong dan harus angka)
              TextFormField(
                controller: _pengontrolHarga,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga Menu (Rp)',
                  hintText: 'Contoh: 15000',
                  prefixIcon: const Icon(Icons.monetization_on_outlined, color: Color(0xFF990000)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Color(0xFF990000), width: 2.0),
                  ),
                ),
                validator: (nilaiInput) {
                  if (nilaiInput == null || nilaiInput.trim().isEmpty) {
                    return 'Kolom harga tidak boleh kosong ya!';
                  }
                  // Cek apakah benar-benar format angka bulat
                  final cobaUbahAngka = int.tryParse(nilaiInput.trim());
                  if (cobaUbahAngka == null) {
                    return 'Harga harus berupa angka valid (tanpa huruf/titik)!';
                  }
                  if (cobaUbahAngka <= 0) {
                    return 'Harga harus lebih besar dari 0!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),

              // 3. ElevatedButton untuk simpan data
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF990000),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                onPressed: _simpanDataMenu,
                child: const CustomText(
                  'Simpan Menu ke Daftar',
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
