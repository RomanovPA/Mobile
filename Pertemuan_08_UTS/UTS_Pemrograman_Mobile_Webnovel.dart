// =======================================================================
// UNIVERSITAS SULTAN AGENG TIRTAYASA
// FAKULTAS TEKNIK - JURUSAN INFORMATIKA
// UJIAN TENGAH SEMESTER (UTS) GANJIL 2026/2027
// Mata Kuliah: Pemrograman Mobile
// Dosen Pengampu: Royan Habibie Sukarna
// Studi Kasus: Aplikasi Pencatat Menu Kantin Sederhana
// VERSI: TEMA WEBNOVEL (Font: Literata E-Reader Modern)
// =======================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

// =======================================================================
// SOAL 1: CUSTOM WIDGET TEKS REUSABLE (Ketentuan A & C)
// =======================================================================

// Alasan Desain: Memilih font Literata dari Google Fonts yang merupakan tipografi khusus e-reader
// standar pada aplikasi Webnovel. Anatomi hurufnya dirancang presisi dengan tingkat keterbacaan tinggi,
// sehingga tampilan menu terlihat rapi, modern, dan sangat nyaman dipandang di layar ponsel.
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
      style: GoogleFonts.literata(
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
  runApp(const KantinWebnovelApp());
}

class KantinWebnovelApp extends StatelessWidget {
  const KantinWebnovelApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Package get digunakan untuk navigasi: GetMaterialApp
    return GetMaterialApp(
      title: 'Pencatat Menu Kantin - Edisi Webnovel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Palet warna biru malam / deep navy khas aplikasi Webnovel
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A8A)),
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
  // 7 Menu Kantin sesuai permintaan user (disimpan dalam List biasa di dalam State)
  final List<Map<String, dynamic>> daftarMenuKantin = [
    {'nama': 'Nasi Ayam Katsu', 'harga': 18000},
    {'nama': 'Nasi Ayam Celup', 'harga': 17000},
    {'nama': 'Nasi Ayam Sambel Ijo', 'harga': 16000},
    {'nama': 'Nasi Goreng + Telor', 'harga': 15000},
    {'nama': 'Bakso', 'harga': 13000},
    {'nama': 'Es Teh Manis', 'harga': 4000},
    {'nama': 'Good Day Freeze', 'harga': 6000},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(
          'Daftar Menu Kantin',
          fontSize: 19.0,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        backgroundColor: const Color(0xFF1E3A8A), // Deep Navy Webnovel
        centerTitle: true,
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: CustomText(
              'Pilihan Menu Makanan & Minuman Hari Ini:',
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: daftarMenuKantin.length,
              itemBuilder: (context, index) {
                final item = daftarMenuKantin[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: ListTile(
                    // Ikon Sendok Garpu dengan Piring di tengah (Icons.dinner_dining - Free Material Icon)
                    leading: const Icon(
                      Icons.dinner_dining,
                      color: Color(0xFF1E3A8A),
                      size: 28.0,
                    ),
                    title: CustomText(
                      item['nama'].toString(),
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                    ),
                    subtitle: CustomText(
                      'Rp ${item['harga']}',
                      fontSize: 13.0,
                      fontWeight: FontWeight.w400,
                      color: Colors.blueGrey.shade700,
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        onPressed: () async {
          // FloatingActionButton membuka halaman tambah menu menggunakan Get.to()
          final hasilMenuBaru = await Get.to(() => const HalamanTambahMenu());

          // Halaman daftar menerima hasil tersebut, menambahkannya ke List, dan setState
          if (hasilMenuBaru != null && hasilMenuBaru is Map<String, dynamic>) {
            setState(() {
              daftarMenuKantin.add(hasilMenuBaru);
            });
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// =======================================================================
// HALAMAN DETAIL MENU (Struktur Bebas, Menampilkan Nama & Harga, Kembali via Get.back)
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
        backgroundColor: const Color(0xFF1E3A8A),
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
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                // Ikon Sendok Garpu & Piring di tengah
                child: const Icon(
                  Icons.dinner_dining,
                  size: 55,
                  color: Color(0xFF1E3A8A),
                ),
              ),
              const SizedBox(height: 24.0),
              CustomText(
                namaMenu,
                fontSize: 22.0,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              const SizedBox(height: 12.0),
              CustomText(
                'Harga: Rp $hargaMenu',
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E3A8A),
              ),
              const SizedBox(height: 32.0),
              SizedBox(
                width: 200,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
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
  // GlobalKey literal untuk validasi form
  final kunciValidasiForm = GlobalKey<FormState>();

  // TextEditingController dengan nama literal input nama dan harga
  final TextEditingController kolomInputNama = TextEditingController();
  final TextEditingController kolomInputHarga = TextEditingController();

  @override
  void dispose() {
    kolomInputNama.dispose();
    kolomInputHarga.dispose();
    super.dispose();
  }

  void tombolSimpanDitekan() {
    // Validasi form: nama dan harga tidak boleh kosong, harga berupa angka
    if (kunciValidasiForm.currentState!.validate()) {
      final String namaMenuBaru = kolomInputNama.text.trim();
      final int hargaMenuBaru = int.parse(kolomInputHarga.text.trim());

      // Jika semua valid, data menu baru dikirim kembali menggunakan Get.back(result: ...)
      Get.back(result: {
        'nama': namaMenuBaru,
        'harga': hargaMenuBaru,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(
          'Tambah Menu Kantin',
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: kunciValidasiForm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: kolomInputNama,
                decoration: const InputDecoration(
                  labelText: 'Nama Menu',
                  hintText: 'Contoh: Nasi Ayam Geprek',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.dinner_dining),
                ),
                validator: (value) {
                  // Kolom nama tidak boleh kosong
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama menu tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: kolomInputHarga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga Menu (Rp)',
                  hintText: 'Contoh: 15000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  // Kolom harga tidak boleh kosong dan hanya menerima angka
                  if (value == null || value.trim().isEmpty) {
                    return 'Harga menu tidak boleh kosong';
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Harga harus berupa angka positif yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                onPressed: tombolSimpanDitekan,
                child: const CustomText(
                  'Simpan Menu Baru',
                  fontSize: 15.0,
                  fontWeight: FontWeight.w600,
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
