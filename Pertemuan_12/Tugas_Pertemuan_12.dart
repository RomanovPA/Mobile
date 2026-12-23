import 'package:flutter/material.dart';

// Model Data Notifikasi Order
class NotifikasiOrderModel {
  final String idOrder;
  final String status;
  final String judul;
  final String pesan;
  final String waktu;

  const NotifikasiOrderModel({
    required this.idOrder,
    required this.status,
    required this.judul,
    required this.pesan,
    required this.waktu,
  });
}

// Halaman Simulasi Push Notification & Maps API
class Pertemuan12NotifikasiPage extends StatefulWidget {
  const Pertemuan12NotifikasiPage({super.key});

  @override
  State<Pertemuan12NotifikasiPage> createState() => _Pertemuan12NotifikasiPageState();
}

class _Pertemuan12NotifikasiPageState extends State<Pertemuan12NotifikasiPage> {
  bool _izinDiberikan = false;
  String? _fcmToken;
  String _kondisiAplikasi = 'Foreground';
  int _tabIndex = 0;
  String? _orderDisorot;

  final List<NotifikasiOrderModel> _riwayatNotifikasi = [];
  NotifikasiOrderModel? _bannerForegroundAktif;

  final List<Map<String, String>> _daftarPesanan = [
    {'id': 'ORD-901', 'item': 'Kemeja Flanel + Tumbler', 'status': 'Diproses'},
    {'id': 'ORD-902', 'item': 'Headset Wireless Bass', 'status': 'Dikirim'},
    {'id': 'ORD-903', 'item': 'Sepatu Sneakers Putih', 'status': 'Selesai'},
  ];

  // Minta izin & ambil Token FCM untuk disimpan di Firestore users/{uid}
  Future<void> _mintaIzinDanAmbilToken() async {
    setState(() {
      _izinDiberikan = true;
      _fcmToken = 'fcm_tokokita_d7k9x2p4m8q1_untirta_mobile';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Izin notifikasi diizinkan! Token FCM berhasil disimpan ke Firestore.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Simulasi terima pesan FCM -> Tampilkan Notifikasi Lokal saat Foreground
  void _kirimUjiNotifikasi(String status) {
    if (!_izinDiberikan) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Klik "Minta Izin & Ambil Token FCM" terlebih dahulu!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final targetOrderId = status == 'Diproses'
        ? 'ORD-901'
        : status == 'Dikirim'
            ? 'ORD-902'
            : 'ORD-903';

    final pesan = status == 'Diproses'
        ? 'Pesanan $targetOrderId sedang disiapkan di gudang TokoKita.'
        : status == 'Dikirim'
            ? 'Kurir sedang mengantar pesanan $targetOrderId ke alamat Anda!'
            : 'Pesanan $targetOrderId telah selesai dan diterima. Beri ulasan yuk!';

    final now = DateTime.now();
    final jam =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    final notif = NotifikasiOrderModel(
      idOrder: targetOrderId,
      status: status,
      judul: 'Status Pesanan: $status ($targetOrderId)',
      pesan: pesan,
      waktu: jam,
    );

    setState(() {
      _riwayatNotifikasi.insert(0, notif);
      for (final ord in _daftarPesanan) {
        if (ord['id'] == targetOrderId) {
          ord['status'] = status;
        }
      }
      _bannerForegroundAktif = notif;
    });
  }

  void _bukaRiwayatDariNotifikasi(NotifikasiOrderModel notif) {
    setState(() {
      _bannerForegroundAktif = null;
      _orderDisorot = notif.idOrder;
      _tabIndex = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Menuju Riwayat Pesanan: ${notif.idOrder} (${notif.status})')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertemuan 12: Push Notification'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          if (_bannerForegroundAktif != null)
            Material(
              color: Colors.blue.shade900,
              elevation: 4,
              child: InkWell(
                onTap: () => _bukaRiwayatDariNotifikasi(_bannerForegroundAktif!),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active, color: Colors.amber, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '[${_kondisiAplikasi.toUpperCase()}] ${_bannerForegroundAktif!.judul}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              '${_bannerForegroundAktif!.pesan} (Ketuk untuk buka Riwayat)',
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70, size: 18),
                        onPressed: () => setState(() => _bannerForegroundAktif = null),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          Expanded(
            child: _tabIndex == 0
                ? _buildTabFcmControl()
                : _tabIndex == 1
                    ? _buildTabRiwayatPesanan()
                    : _buildTabMapsOverview(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        selectedItemColor: Colors.blue.shade800,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Uji FCM'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Riwayat Order'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Info Maps API'),
        ],
      ),
    );
  }

  Widget _buildTabFcmControl() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Langkah 1: Setup FCM & Permission',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Text(
                  _izinDiberikan
                      ? 'Status: Authorized\nToken FCM: $_fcmToken'
                      : 'Izin notifikasi belum diminta. Klik tombol di bawah untuk requestPermission() & getToken().',
                  style: TextStyle(
                    fontSize: 12,
                    color: _izinDiberikan ? Colors.green.shade800 : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade800,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.vpn_key),
                  label: Text(_izinDiberikan ? 'Perbarui Token FCM' : 'Minta Izin & Ambil Token FCM'),
                  onPressed: _mintaIzinDanAmbilToken,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Langkah 2 & 3: Kirim 3 Notifikasi Status Pesanan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _kondisiAplikasi,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kondisi Aplikasi Saat Pesan Masuk',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Foreground',
                      child: Text(
                        'Foreground (via flutter_local_notifications)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'Background',
                      child: Text(
                        'Background (via System Tray OS)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'Terminated',
                      child: Text(
                        'Terminated (Aplikasi Tertutup)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _kondisiAplikasi = v);
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.inventory_2, size: 16),
                      label: const Text('1. Diproses'),
                      onPressed: () => _kirimUjiNotifikasi('Diproses'),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.local_shipping, size: 16),
                      label: const Text('2. Dikirim'),
                      onPressed: () => _kirimUjiNotifikasi('Dikirim'),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.check_circle, size: 16),
                      label: const Text('3. Selesai'),
                      onPressed: () => _kirimUjiNotifikasi('Selesai'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        const Text('Log Notifikasi Masuk (Ketuk untuk buka Riwayat):', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (_riwayatNotifikasi.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.inbox),
              title: Text('Belum ada notifikasi uji coba'),
              subtitle: Text('Tekan salah satu tombol status di atas.'),
            ),
          ),
        ..._riwayatNotifikasi.map((n) => Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.notifications)),
                title: Text(n.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('${n.pesan} (${n.waktu})'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () => _bukaRiwayatDariNotifikasi(n),
              ),
            )),
      ],
    );
  }

  Widget _buildTabRiwayatPesanan() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _daftarPesanan.length,
      itemBuilder: (context, index) {
        final ord = _daftarPesanan[index];
        final disorot = ord['id'] == _orderDisorot;
        return Card(
          color: disorot ? Colors.blue.shade50 : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: disorot
                ? BorderSide(color: Colors.blue.shade700, width: 1.5)
                : BorderSide.none,
          ),
          child: ListTile(
            leading: Icon(
              Icons.shopping_bag,
              color: disorot ? Colors.blue.shade800 : Colors.grey,
            ),
            title: Text('${ord['id']} • ${ord['item']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Status Saat Ini: ${ord['status']}'),
            trailing: disorot ? const Chip(label: Text('Dari Notifikasi')) : null,
          ),
        );
      },
    );
  }

  Widget _buildTabMapsOverview() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Langkah 4: Gambaran Integrasi Maps API (google_maps_flutter)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 8),
                Text(
                  '1. Buat API Key di Google Cloud Console & aktifkan Maps SDK.\n'
                  '2. Tambahkan google_maps_flutter ke pubspec.yaml.\n'
                  '3. Konfigurasi API Key di AndroidManifest.xml & AppDelegate.swift.\n'
                  '4. Gunakan widget GoogleMap + Marker untuk peta pengiriman.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12),
        Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kesamaan Pola Integrasi FCM & Maps API',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 8),
                Text(
                  '- Keduanya memerlukan registrasi proyek/kredensial di Google Cloud/Firebase.\n'
                  '- Keduanya wajib melakukan konfigurasi platform native (AndroidManifest / Info.plist).\n'
                  '- Keduanya meminta izin akses runtime atau API key sebelum widget/service aktif.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
