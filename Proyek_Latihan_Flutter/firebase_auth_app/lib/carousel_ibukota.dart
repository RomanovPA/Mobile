import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:yaml/yaml.dart';

// =======================================================================
// FILE TERPISAH KHUSUS HALAMAN & CAROUSEL IBUKOTA DUNIA
// Dipanggil otomatis setelah pengguna berhasil login via Firebase Auth.
// - Data & URL gambar web diambil dari YAML: assets/data/ibukota.yaml
// - Carousel bersifat dinamis (auto-slide, indikator dot, bisa diklik & digeser)
// - Tampilan floating (memiliki jarak dari tepi layar + bayangan)
// - Tombol klik kiri & kanan transparan di atas carousel
// =======================================================================

// 1. MODEL DATA IBUKOTA DARI YAML
class IbukotaWeb {
  final String kota;
  final String negara;
  final String ikon;
  final String gambarUrl;
  final String deskripsi;

  const IbukotaWeb({
    required this.kota,
    required this.negara,
    required this.ikon,
    required this.gambarUrl,
    required this.deskripsi,
  });

  factory IbukotaWeb.fromYaml(YamlMap yaml) {
    return IbukotaWeb(
      kota: yaml['kota']?.toString() ?? '',
      negara: yaml['negara']?.toString() ?? '',
      ikon: yaml['ikon']?.toString() ?? '',
      gambarUrl: yaml['gambar']?.toString() ?? '',
      deskripsi: yaml['deskripsi']?.toString() ?? '',
    );
  }
}

// 2. HALAMAN TUJUAN SETELAH LOGIN FIREBASE (CAROUSEL PAGE)
class HalamanCarouselIbukota extends StatelessWidget {
  final User? user;
  final Future<void> Function()? onLogout;
  final VoidCallback? onBukaProfil;

  const HalamanCarouselIbukota({
    super.key,
    this.user,
    this.onLogout,
    this.onBukaProfil,
  });

  @override
  Widget build(BuildContext context) {
    final nama = user?.displayName;
    final email = user?.email ?? 'Pengguna Firebase';
    final fotoUrl = user?.photoURL;
    final sapaan = (nama != null && nama.isNotEmpty) ? nama : email;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F8),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white24,
            backgroundImage: fotoUrl != null ? NetworkImage(fotoUrl) : null,
            child: fotoUrl == null
                ? Text(
                    sapaan.isNotEmpty ? sapaan[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ibukota Dunia',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              'Halo, $sapaan',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          if (onBukaProfil != null)
            IconButton(
              icon: const Icon(Icons.account_circle_outlined),
              tooltip: 'Info Akun Firebase',
              onPressed: onBukaProfil,
            ),
          if (onLogout != null)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Keluar (Logout)',
              onPressed: () async {
                await onLogout!.call();
              },
            ),
        ],
      ),
      body: const CarouselIbukota(),
    );
  }
}

// 3. WIDGET UTAMA CAROUSEL FLOATING
class CarouselIbukota extends StatefulWidget {
  const CarouselIbukota({super.key});

  @override
  State<CarouselIbukota> createState() => _CarouselIbukotaState();
}

class _CarouselIbukotaState extends State<CarouselIbukota> {
  final CarouselController _controller = CarouselController(initialItem: 0);

  List<IbukotaWeb> _daftarIbukota = [];
  bool _sedangMemuat = true;
  String? _pesanError;

  int _indeksAktif = 0;
  bool _autoSlideAktif = true;
  Timer? _timerAutoSlide;

  @override
  void initState() {
    super.initState();
    _muatDataDariYaml();
  }

  @override
  void dispose() {
    _timerAutoSlide?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // Membaca daftar URL gambar web dari assets/data/ibukota.yaml
  Future<void> _muatDataDariYaml() async {
    try {
      final isiYaml = await rootBundle.loadString('assets/data/ibukota.yaml');
      final dokumen = loadYaml(isiYaml) as YamlMap;
      final listYaml = dokumen['ibukota'] as YamlList;

      final hasil = listYaml
          .map((item) => IbukotaWeb.fromYaml(item as YamlMap))
          .toList();

      if (!mounted) return;
      setState(() {
        _daftarIbukota = hasil;
        _sedangMemuat = false;
      });
      _mulaiAutoSlide();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal membaca file YAML: $e';
        _sedangMemuat = false;
      });
    }
  }

  // Menjalankan animasi slide otomatis agar carousel tidak statis
  void _mulaiAutoSlide() {
    _timerAutoSlide?.cancel();
    if (!_autoSlideAktif || _daftarIbukota.isEmpty) return;

    _timerAutoSlide = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_autoSlideAktif || _daftarIbukota.isEmpty) return;
      _geserKe(_indeksAktif + 1, dariTimer: true);
    });
  }

  // Menggeser carousel ke indeks target (mendukung tombol kiri & kanan melingkar)
  void _geserKe(int targetIndex, {bool dariTimer = false}) {
    if (_daftarIbukota.isEmpty) return;

    final jumlah = _daftarIbukota.length;
    final indeksBaru = (targetIndex % jumlah + jumlah) % jumlah;

    setState(() {
      _indeksAktif = indeksBaru;
    });

    if (_controller.hasClients) {
      _controller.animateToItem(
        indeksBaru,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    }

    if (!dariTimer && _autoSlideAktif) {
      _mulaiAutoSlide();
    }
  }

  void _toggleAutoSlide() {
    setState(() {
      _autoSlideAktif = !_autoSlideAktif;
    });
    if (_autoSlideAktif) {
      _mulaiAutoSlide();
    } else {
      _timerAutoSlide?.cancel();
    }
  }

  void _tampilkanDetail(IbukotaWeb item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 200,
              child: _GambarWebIbukota(url: item.gambarUrl),
            ),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.kota,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.negara} • ${item.ikon}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.deepPurple.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.deskripsi,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(_pesanError!, style: const TextStyle(color: Colors.red)),
        ),
      );
    }

    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double tinggiCarousel = (screenHeight * 0.46).clamp(250.0, 400.0);

    return SingleChildScrollView(
      // Jarak dari batas layar (kiri, kanan, atas, bawah) agar Carousel terlihat FLOATING
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header status auto-slide & indikator posisi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Jelajah Ibukota Dunia',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Asset web dari YAML • Slide ${_indeksAktif + 1}/${_daftarIbukota.length}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              ActionChip(
                avatar: Icon(
                  _autoSlideAktif ? Icons.pause_circle : Icons.play_circle,
                  size: 18,
                  color: Colors.deepPurple.shade700,
                ),
                label: Text(_autoSlideAktif ? 'Auto' : 'Jeda'),
                onPressed: _toggleAutoSlide,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ===============================================================
          // KONTAINER CAROUSEL FLOATING (BERJARAK DARI TEPI + BAYANGAN)
          // ===============================================================
          Container(
            height: tinggiCarousel,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.deepPurple.shade900,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // 1. CarouselView Dinamis
                  CarouselView.weighted(
                    controller: _controller,
                    itemSnapping: true,
                    flexWeights: const <int>[1, 7, 1],
                    padding: const EdgeInsets.all(6),
                    onIndexChanged: (int index) {
                      if (_indeksAktif != index) {
                        setState(() {
                          _indeksAktif = index;
                        });
                      }
                    },
                    onTap: (int index) {
                      _tampilkanDetail(_daftarIbukota[index]);
                    },
                    children: _daftarIbukota.map((item) {
                      return _KartuHeroWeb(item: item);
                    }).toList(),
                  ),

                  // 2. Tombol Klik Kiri (Transparan)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12.0),
                      child: _TombolPanahTransparan(
                        ikon: Icons.chevron_left_rounded,
                        tooltip: 'Geser ke Kiri',
                        onPressed: () => _geserKe(_indeksAktif - 1),
                      ),
                    ),
                  ),

                  // 3. Tombol Klik Kanan (Transparan)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: _TombolPanahTransparan(
                        ikon: Icons.chevron_right_rounded,
                        tooltip: 'Geser ke Kanan',
                        onPressed: () => _geserKe(_indeksAktif + 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ===============================================================
          // INDIKATOR DOT DINAMIS (BISA DIKLIK LANGSUNG)
          // ===============================================================
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_daftarIbukota.length, (index) {
              final aktif = index == _indeksAktif;
              return GestureDetector(
                onTap: () => _geserKe(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: aktif ? 28 : 8,
                  decoration: BoxDecoration(
                    color: aktif
                        ? Colors.deepPurple
                        : Colors.deepPurple.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 24),

          // ===============================================================
          // KARTU INFO IBUKOTA YANG SEDANG AKTIF (FLOATING CARD)
          // ===============================================================
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Card(
              key: ValueKey(_daftarIbukota[_indeksAktif].kota),
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                leading: CircleAvatar(
                  backgroundColor: Colors.deepPurple.shade50,
                  foregroundColor: Colors.deepPurple.shade800,
                  child: const Icon(Icons.location_on),
                ),
                title: Text(
                  '${_daftarIbukota[_indeksAktif].kota}, ${_daftarIbukota[_indeksAktif].negara}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  _daftarIbukota[_indeksAktif].deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.open_in_full, color: Colors.deepPurple),
                  tooltip: 'Lihat Detail',
                  onPressed: () => _tampilkanDetail(_daftarIbukota[_indeksAktif]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
// TOMBOL PANAH KIRI / KANAN TRANSPARAN
// -----------------------------------------------------------------------
class _TombolPanahTransparan extends StatelessWidget {
  final IconData ikon;
  final String tooltip;
  final VoidCallback onPressed;

  const _TombolPanahTransparan({
    required this.ikon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.22),
        shape: CircleBorder(
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.40),
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          splashColor: Colors.white.withValues(alpha: 0.25),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              ikon,
              color: Colors.white.withValues(alpha: 0.88),
              size: 30,
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------
// KARTU ITEM CAROUSEL (GAMBAR DARI URL WEB + TEKS JUDUL)
// -----------------------------------------------------------------------
class _KartuHeroWeb extends StatelessWidget {
  final IbukotaWeb item;

  const _KartuHeroWeb({required this.item});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    return Stack(
      alignment: AlignmentDirectional.bottomStart,
      children: <Widget>[
        ClipRect(
          child: OverflowBox(
            maxWidth: width * 7 / 8,
            minWidth: width * 7 / 8,
            child: _GambarWebIbukota(url: item.gambarUrl),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.75),
                ],
                stops: const [0.45, 1.0],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                item.kota,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.negara} | ${item.ikon}',
                overflow: TextOverflow.clip,
                softWrap: false,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------
// WIDGET GAMBAR NETWORK DENGAN LOADING & FALLBACK
// -----------------------------------------------------------------------
class _GambarWebIbukota extends StatelessWidget {
  final String url;

  const _GambarWebIbukota({required this.url});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.deepPurple.shade900,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white70),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.deepPurple.shade800,
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image_outlined, color: Colors.white70, size: 40),
                SizedBox(height: 6),
                Text(
                  'Gagal memuat gambar web',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
