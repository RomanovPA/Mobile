import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

enum StatusIzinPerangkat { granted, denied, permanentlyDenied }

// Penyimpanan persisten sementara lintas buka/tutup halaman untuk foto & riwayat koordinat
// Penyimpanan Lokal Foto Profil & Koordinat GPS
class DeviceFeatureStore {
  static String? avatarTerpilihLabel;
  static IconData? avatarTerpilihIcon;
  static Color? avatarTerpilihColor;

  static final List<Map<String, String>> riwayatOrderKoordinat = [
    {
      'id': 'ORD-1301',
      'item': 'Headset Wireless Bass (1x)',
      'koordinat': 'Lat: -6.0124, Lng: 106.0315 (Cilegon/Untirta)',
    },
  ];
}

// Halaman Fitur Perangkat (Kamera, GPS, Accelerometer, Izin)
class Pertemuan13DevicePage extends StatefulWidget {
  const Pertemuan13DevicePage({super.key});

  @override
  State<Pertemuan13DevicePage> createState() => _Pertemuan13DevicePageState();
}

class _Pertemuan13DevicePageState extends State<Pertemuan13DevicePage> {
  int _tabIndex = 0;

  StatusIzinPerangkat _izinKamera = StatusIzinPerangkat.denied;
  StatusIzinPerangkat _izinLokasi = StatusIzinPerangkat.denied;

  double? _lat;
  double? _lng;
  bool _loadingGps = false;

  final StreamController<List<double>> _sensorController = StreamController<List<double>>.broadcast();
  StreamSubscription<List<double>>? _sensorSub;
  double _ax = 0.2;
  double _ay = 9.8;
  double _az = 0.4;
  int _jumlahRefreshProduk = 1;
  bool _sedangMemuatProduk = false;
  DateTime? _waktuShakeTerakhir;

  final List<String> _produkKatalog = [
    'Kemeja Flanel Casual - Rp 185.000',
    'Headset Wireless Bass - Rp 320.000',
    'Sepatu Sneakers Putih - Rp 450.000',
    'Smartwatch Sport X2 - Rp 540.000',
  ];

  @override
  void initState() {
    super.initState();
    _sensorSub = _sensorController.stream.listen((xyz) {
      final mag = sqrt(xyz[0] * xyz[0] + xyz[1] * xyz[1] + xyz[2] * xyz[2]);
      if (mounted) {
        setState(() {
          _ax = xyz[0];
          _ay = xyz[1];
          _az = xyz[2];
        });
      }
      if (mag > 18.0) {
        final sekarang = DateTime.now();
        if (_waktuShakeTerakhir == null ||
            sekarang.difference(_waktuShakeTerakhir!).inSeconds >= 2) {
          _waktuShakeTerakhir = sekarang;
          _picuFetchProducts();
        }
      }
    });
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    _sensorController.close();
    super.dispose();
  }

  // Penanganan izin terpusat + dialog alasan sebelum request
  Future<bool> _mintaIzinDenganKonteks({
    required String namaFitur,
    required String alasan,
    required StatusIzinPerangkat statusSaatIni,
    required ValueChanged<StatusIzinPerangkat> onUpdateStatus,
  }) async {
    if (statusSaatIni == StatusIzinPerangkat.granted) return true;

    if (statusSaatIni == StatusIzinPerangkat.permanentlyDenied) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Izin $namaFitur Ditolak Permanen'),
          content: Text(
            'Akses $namaFitur sebelumnya ditolak permanen. Buka pengaturan aplikasi untuk mengaktifkannya (openAppSettings).',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
            ElevatedButton(
              onPressed: () {
                onUpdateStatus(StatusIzinPerangkat.granted);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Simulasi openAppSettings(): Izin $namaFitur diaktifkan!')),
                );
              },
              child: const Text('Buka Pengaturan'),
            ),
          ],
        ),
      );
      return false;
    }

    bool hasil = false;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Butuh Izin $namaFitur'),
        content: Text(alasan),
        actions: [
          TextButton(
            onPressed: () {
              onUpdateStatus(StatusIzinPerangkat.permanentlyDenied);
              Navigator.pop(ctx);
            },
            child: const Text('Tolak Permanen'),
          ),
          ElevatedButton(
            onPressed: () {
              onUpdateStatus(StatusIzinPerangkat.granted);
              hasil = true;
              Navigator.pop(ctx);
            },
            child: const Text('Izinkan'),
          ),
        ],
      ),
    );
    return hasil;
  }

  // Pilih foto profil (Kamera / Galeri)
  Future<void> _ubahFotoProfil() async {
    final boleh = await _mintaIzinDenganKonteks(
      namaFitur: 'Kamera / Galeri',
      alasan: 'TokoKita memerlukan akses kamera atau galeri untuk mengganti foto profil Anda.',
      statusSaatIni: _izinKamera,
      onUpdateStatus: (s) => setState(() => _izinKamera = s),
    );
    if (!boleh || !mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Sumber Foto (ImagePicker)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.camera_alt)),
              title: const Text('Ambil dari Kamera'),
              subtitle: const Text('ImageSource.camera'),
              onTap: () {
                setState(() {
                  DeviceFeatureStore.avatarTerpilihLabel = 'Foto dari Kamera (Tersimpan Lokal)';
                  DeviceFeatureStore.avatarTerpilihIcon = Icons.face_retouching_natural;
                  DeviceFeatureStore.avatarTerpilihColor = Colors.teal;
                });
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.photo_library)),
              title: const Text('Pilih dari Galeri'),
              subtitle: const Text('ImageSource.gallery'),
              onTap: () {
                setState(() {
                  DeviceFeatureStore.avatarTerpilihLabel = 'Foto dari Galeri (Tersimpan Lokal)';
                  DeviceFeatureStore.avatarTerpilihIcon = Icons.portrait;
                  DeviceFeatureStore.avatarTerpilihColor = Colors.indigo;
                });
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Ambil GPS Koordinat
  Future<void> _ambilLokasiGps() async {
    final boleh = await _mintaIzinDenganKonteks(
      namaFitur: 'Lokasi / GPS',
      alasan: 'Lokasi digunakan untuk mengisi alamat pengiriman checkout Anda secara otomatis.',
      statusSaatIni: _izinLokasi,
      onUpdateStatus: (s) => setState(() => _izinLokasi = s),
    );
    if (!boleh) return;

    setState(() => _loadingGps = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _lat = -6.0124;
      _lng = 106.0315;
      _loadingGps = false;
    });
  }

  // Fetch Products dipicu Shake Accelerometer
  Future<void> _picuFetchProducts() async {
    if (_sedangMemuatProduk) return;
    setState(() => _sedangMemuatProduk = true);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Memuat ulang produk... (Guncangan terdeteksi!)'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _jumlahRefreshProduk++;
      _sedangMemuatProduk = false;
    });
  }

  void _simulasikanGuncangan() {
    _sensorController.add([16.5, 14.2, 8.9]);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!_sensorController.isClosed) {
        _sensorController.add([0.2, 9.8, 0.4]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildTabProfilKamera(),
      _buildTabCheckoutGps(),
      _buildTabSensorShake(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertemuan 13: Fitur Perangkat'),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        selectedItemColor: Colors.green.shade800,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Profil Kamera'),
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Checkout GPS'),
          BottomNavigationBarItem(icon: Icon(Icons.sensors), label: 'Sensor Shake'),
        ],
      ),
    );
  }

  Widget _buildTabProfilKamera() {
    final avatarIcon = DeviceFeatureStore.avatarTerpilihIcon ?? Icons.person;
    final avatarColor = DeviceFeatureStore.avatarTerpilihColor ?? Colors.grey;
    final avatarLabel = DeviceFeatureStore.avatarTerpilihLabel ?? 'Avatar Default (Belum diubah)';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: avatarColor.withValues(alpha: 0.16),
                  child: Icon(avatarIcon, size: 48, color: avatarColor),
                ),
                const SizedBox(height: 12),
                const Text('Profil Mahasiswa TokoKita', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(avatarLabel, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Ubah Foto Profil (Kamera / Galeri)'),
                  onPressed: _ubahFotoProfil,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.security, color: Colors.blueGrey),
            title: const Text('Status Izin Kamera & Lokasi'),
            subtitle: Text('Kamera: ${_izinKamera.name} | Lokasi: ${_izinLokasi.name}'),
            trailing: TextButton(
              onPressed: () {
                setState(() {
                  _izinKamera = StatusIzinPerangkat.denied;
                  _izinLokasi = StatusIzinPerangkat.denied;
                });
              },
              child: const Text('Reset Izin'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabCheckoutGps() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Alamat Pengiriman GPS (Geolocator)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Text(
                  _lat != null
                      ? 'Koordinat Terambil:\nLatitude: $_lat\nLongitude: $_lng (Area Kampus Untirta, Cilegon)'
                      : 'Belum ada koordinat. Klik tombol di bawah untuk mengambil lokasi saat ini.',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade800,
                        foregroundColor: Colors.white,
                      ),
                      icon: _loadingGps
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: const Text('Gunakan Lokasi Saat Ini'),
                      onPressed: _loadingGps ? null : _ambilLokasiGps,
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.shopping_bag),
                      label: const Text('Simpan Pesanan + Koordinat'),
                      onPressed: _lat == null
                          ? null
                          : () {
                              setState(() {
                                DeviceFeatureStore.riwayatOrderKoordinat.insert(0, {
                                  'id': 'ORD-${1300 + DeviceFeatureStore.riwayatOrderKoordinat.length + 1}',
                                  'item': 'Smartwatch Sport X2 (1x)',
                                  'koordinat': 'Lat: $_lat, Lng: $_lng',
                                });
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Pesanan + koordinat GPS berhasil disimpan!')),
                              );
                            },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Riwayat Pesanan dengan Koordinat Pengiriman:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...DeviceFeatureStore.riwayatOrderKoordinat.map((o) => Card(
              child: ListTile(
                leading: const Icon(Icons.location_on, color: Colors.green),
                title: Text('${o['id']} • ${o['item']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(o['koordinat']!),
              ),
            )),
      ],
    );
  }

  Widget _buildTabSensorShake() {
    final magnitudo = sqrt(_ax * _ax + _ay * _ay + _az * _az);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Data Accelerometer Real-time (sensors_plus)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('X: ${_ax.toStringAsFixed(2)} | Y: ${_ay.toStringAsFixed(2)} | Z: ${_az.toStringAsFixed(2)}'),
                Text(
                  'Magnitudo: ${magnitudo.toStringAsFixed(2)} m/s^2 (Ambang Shake: > 18.0)',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.vibration),
                  label: const Text('Guncang Perangkat (Shake to Refresh)'),
                  onPressed: _simulasikanGuncangan,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Katalog Produk TokoKita', style: TextStyle(fontWeight: FontWeight.bold)),
            Chip(label: Text('Refresh ke-$_jumlahRefreshProduk')),
          ],
        ),
        const SizedBox(height: 6),
        ..._produkKatalog.map((item) => Card(
              child: ListTile(
                leading: const Icon(Icons.inventory),
                title: Text(item),
              ),
            )),
      ],
    );
  }
}
