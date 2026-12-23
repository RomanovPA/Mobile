import 'package:flutter/material.dart';

// Halaman Persiapan Project Akhir, Testing & Build APK
class Pertemuan14PersiapanPage extends StatefulWidget {
  const Pertemuan14PersiapanPage({super.key});

  @override
  State<Pertemuan14PersiapanPage> createState() => _Pertemuan14PersiapanPageState();
}

class _Pertemuan14PersiapanPageState extends State<Pertemuan14PersiapanPage> {
  final Map<String, bool> _checklistKesiapan = {
    'Dokumen requirement & ruang lingkup project selesai': true,
    'Daftar fitur Must-Have & Nice-to-Have tersusun': true,
    'Desain arsitektur (models, widgets, screens, services) siap': true,
    'Unit test (hitungHargaSetelahDiskon & hitungTotalBelanja) lulus': true,
    'Widget test (ProductCard & Portal) lulus via flutter test': true,
    'Review materi Pertemuan 2-13 & pemahaman APK release/signing': true,
    'Pembagian tugas & jadwal target selesai disepakati': false,
  };

  @override
  Widget build(BuildContext context) {
    final jumlahSelesai = _checklistKesiapan.values.where((v) => v).length;
    final totalChecklist = _checklistKesiapan.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertemuan 14: Persiapan Project'),
        backgroundColor: Colors.blueGrey.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _kartuBagian(
            judul: '1. Perencanaan Project Akhir (Referensi TokoKita)',
            ikon: Icons.architecture,
            warna: Colors.indigo,
            isi: 'Ide: TokoKita Smart Commerce — Aplikasi belanja campus & UMKM dengan sinkronisasi lokal & cloud.\n\n'
                '• Must-Have: Autentikasi Firebase, Katalog REST API, Keranjang GetX, Checkout (SQLite + Firestore), Riwayat Pesanan.\n'
                '• Nice-to-Have: Shake-to-Refresh, Foto Profil Kamera/Galeri, GPS Koordinat Pengiriman, Notifikasi Push.\n'
                '• Arsitektur: UI (Screens & Widgets) <-> GetX Controller <-> Services (HTTP, SQLite, Firebase) <-> Models.',
          ),

          _kartuBagian(
            judul: '2. Unit Test & Widget Test (test/widget_test.dart)',
            ikon: Icons.verified_outlined,
            warna: Colors.teal,
            isi: '• Unit Test 1: hitungHargaSetelahDiskon(100000, iniBuatDiskon: 20) == 80000.\n'
                '• Unit Test 2: hitungTotalBelanja(daftarProduk) menjumlahkan harga dengan tepat.\n'
                '• Widget Test 1: ProductCard merender nama produk & format harga Rp.\n'
                '• Perintah: flutter test (semua test diverifikasi lulus).',
          ),

          _kartuBagian(
            judul: '3. Build & Signing APK (--release vs --debug)',
            ikon: Icons.android,
            warna: Colors.green,
            isi: '• Perintah build rilis: flutter build apk --release\n'
                '• Output berkas: build/app/outputs/flutter-apk/app-release.apk\n'
                '• Perbedaan Debug vs Release:\n'
                '  - Debug: Berukuran besar (~60-90MB), kompilasi JIT agar mendukung Hot Reload.\n'
                '  - Release: Ramping (~18-25MB), kompilasi AOT + tree-shaking ikon, performa maksimal, wajib signing keystore untuk Play Store.',
          ),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          '4. Checklist Kesiapan Project',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      Chip(
                        label: Text('$jumlahSelesai / $totalChecklist Siap'),
                        backgroundColor: Colors.blueGrey.shade50,
                      ),
                    ],
                  ),
                  const Divider(),
                  ..._checklistKesiapan.entries.map((entry) => CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(entry.key, style: const TextStyle(fontSize: 13)),
                        value: entry.value,
                        onChanged: (val) {
                          setState(() {
                            _checklistKesiapan[entry.key] = val ?? false;
                          });
                        },
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _kartuBagian({
    required String judul,
    required IconData ikon,
    required Color warna,
    required String isi,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ikon, color: warna),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    judul,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: warna),
                  ),
                ),
              ],
            ),
            const Divider(),
            Text(isi, style: const TextStyle(fontSize: 13, height: 1.45)),
          ],
        ),
      ),
    );
  }
}
