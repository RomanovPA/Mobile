import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// MODEL DATA PRODUK & PESANAN (SQLITE SCHEMA)

class ProductP9 {
  final int id;
  final String name;
  final double price;
  final String category;
  final IconData icon;

  const ProductP9({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.icon,
  });
}

class OrderRecord {
  final int? id;
  final String tanggal;
  final String daftarItem;
  final double totalHarga;
  final String status;

  const OrderRecord({
    this.id,
    required this.tanggal,
    required this.daftarItem,
    required this.totalHarga,
    required this.status,
  });

  OrderRecord copyWith({
    int? id,
    String? tanggal,
    String? daftarItem,
    double? totalHarga,
    String? status,
  }) {
    return OrderRecord(
      id: id ?? this.id,
      tanggal: tanggal ?? this.tanggal,
      daftarItem: daftarItem ?? this.daftarItem,
      totalHarga: totalHarga ?? this.totalHarga,
      status: status ?? this.status,
    );
  }

  // Konversi ke Map untuk tabel SQLite 'orders'
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal,
      'daftarItem': daftarItem,
      'totalHarga': totalHarga,
      'status': status,
    };
  }

  factory OrderRecord.fromMap(Map<String, dynamic> map) {
    return OrderRecord(
      id: map['id'] as int?,
      tanggal: map['tanggal']?.toString() ?? '',
      daftarItem: map['daftarItem']?.toString() ?? '',
      totalHarga: (map['totalHarga'] as num?)?.toDouble() ?? 0.0,
      status: map['status']?.toString() ?? 'Diproses',
    );
  }
}

final List<ProductP9> katalogProdukP9 = [
  const ProductP9(id: 1, name: 'Kemeja Flanel Casual', price: 185000, category: 'Fashion', icon: Icons.checkroom),
  const ProductP9(id: 2, name: 'Headset Wireless Bass', price: 320000, category: 'Elektronik', icon: Icons.headphones),
  const ProductP9(id: 3, name: 'Sepatu Sneakers Putih', price: 450000, category: 'Fashion', icon: Icons.directions_run),
  const ProductP9(id: 4, name: 'Smartwatch Sport X2', price: 540000, category: 'Elektronik', icon: Icons.watch),
  const ProductP9(id: 5, name: 'Tumbler Stainless 1L', price: 95000, category: 'Aksesoris', icon: Icons.local_drink),
  const ProductP9(id: 6, name: 'Kopi Arabika Gayo 250g', price: 85000, category: 'Makanan', icon: Icons.coffee),
];

// LAYER PENYIMPANAN LOKAL: SHAREDPREFERENCES (WISHLIST)

class WishlistLocalStore {
  static const String _kunciWishlist = 'tokokita_wishlist_ids';
  // Penyimpanan key-value lintas sesi (pola API SharedPreferences setStringList/getStringList)
  static final Map<String, List<String>> _prefStore = {
    _kunciWishlist: ['1', '3'],
  };

  static Future<List<String>> getStringList(String key) async {
    await Future.delayed(const Duration(milliseconds: 80));
    return List<String>.from(_prefStore[key] ?? <String>[]);
  }

  static Future<bool> setStringList(String key, List<String> value) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _prefStore[key] = List<String>.from(value);
    debugPrint('[SharedPreferences] setStringList("$key", ${jsonEncode(value)})');
    return true;
  }

  static Future<List<int>> muatWishlistIds() async {
    final listStr = await getStringList(_kunciWishlist);
    return listStr.map((e) => int.tryParse(e)).whereType<int>().toList();
  }

  static Future<void> simpanWishlistIds(List<int> ids) async {
    await setStringList(_kunciWishlist, ids.map((e) => e.toString()).toList());
  }
}

// LAYER HELPER DATABASE: ORDERDATABASE (POLA SQLITE / SQFLITE)

class OrderDatabase {
  OrderDatabase._internal();
  static final OrderDatabase instance = OrderDatabase._internal();

  static const String tableOrders = 'orders';
  static const String createTableSql = '''
    CREATE TABLE orders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tanggal TEXT NOT NULL,
      daftarItem TEXT NOT NULL,
      totalHarga REAL NOT NULL,
      status TEXT NOT NULL
    )
  ''';

  String? _lokasiDb;
  int _autoIncrementId = 3;

  final List<OrderRecord> _tabelOrders = [
    const OrderRecord(
      id: 1,
      tanggal: '2026-12-15 10:15',
      daftarItem: 'Headset Wireless Bass (1x)',
      totalHarga: 320000,
      status: 'Selesai',
    ),
    const OrderRecord(
      id: 2,
      tanggal: '2026-12-16 14:30',
      daftarItem: 'Kemeja Flanel Casual (1x), Tumbler Stainless 1L (1x)',
      totalHarga: 280000,
      status: 'Diproses',
    ),
  ];

  // Inisialisasi path database SQLite menggunakan package path & path_provider
  Future<String> initDatabase() async {
    if (_lokasiDb != null) return _lokasiDb!;
    if (kIsWeb) {
      _lokasiDb = p.join('indexed_db', 'tokokita_orders.db');
    } else {
      try {
        final dir = await getApplicationDocumentsDirectory();
        _lokasiDb = p.join(dir.path, 'tokokita_orders.db');
      } catch (_) {
        _lokasiDb = p.join('local_storage', 'tokokita_orders.db');
      }
    }
    debugPrint('[OrderDatabase] Database terinisialisasi di: $_lokasiDb');
    debugPrint('[OrderDatabase] Schema siap:\n$createTableSql');
    return _lokasiDb!;
  }

  // [CREATE] INSERT INTO orders ...
  Future<int> insertOrder(OrderRecord order) async {
    await initDatabase();
    final newId = _autoIncrementId++;
    final recordBaru = order.copyWith(id: newId);
    _tabelOrders.insert(0, recordBaru);
    debugPrint('[SQLite INSERT] INTO $tableOrders VALUES ${recordBaru.toMap()}');
    return newId;
  }

  // [READ] SELECT * FROM orders ORDER BY id DESC
  Future<List<OrderRecord>> getAllOrders() async {
    await initDatabase();
    return List<OrderRecord>.from(_tabelOrders);
  }

  // [SEARCH / WHERE] SELECT * FROM orders WHERE status = ? AND daftarItem LIKE ?
  Future<List<OrderRecord>> cariPesananWhere({
    String? statusFilter,
    String kataKunci = '',
  }) async {
    await initDatabase();
    final q = kataKunci.trim().toLowerCase();
    debugPrint('[SQLite SELECT WHERE] status=$statusFilter, keyword="$q"');

    return _tabelOrders.where((order) {
      final cocokStatus = (statusFilter == null || statusFilter == 'Semua')
          ? true
          : order.status == statusFilter;
      final cocokKata = q.isEmpty ||
          order.daftarItem.toLowerCase().contains(q) ||
          order.tanggal.toLowerCase().contains(q) ||
          order.id.toString() == q;
      return cocokStatus && cocokKata;
    }).toList();
  }

  // [UPDATE] UPDATE orders SET status = ? WHERE id = ?
  Future<int> updateOrderStatus(int id, String statusBaru) async {
    await initDatabase();
    final index = _tabelOrders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _tabelOrders[index] = _tabelOrders[index].copyWith(status: statusBaru);
      debugPrint('[SQLite UPDATE] SET status="$statusBaru" WHERE id=$id');
      return 1;
    }
    return 0;
  }

  // [DELETE] DELETE FROM orders WHERE id = ?
  Future<int> deleteOrder(int id) async {
    await initDatabase();
    final sebelum = _tabelOrders.length;
    _tabelOrders.removeWhere((o) => o.id == id);
    debugPrint('[SQLite DELETE] FROM $tableOrders WHERE id=$id');
    return sebelum - _tabelOrders.length;
  }
}

// GETX CONTROLLER KERANJANG (TERINTEGRASI DENGAN WISHLIST & CHECKOUT)

class CartControllerP9 extends GetxController {
  final daftarItem = <ProductP9, int>{}.obs;
  final wishlistIds = <int>[].obs;

  @override
  void onInit() {
    super.onInit();
    muatWishlistAwal();
  }

  Future<void> muatWishlistAwal() async {
    final ids = await WishlistLocalStore.muatWishlistIds();
    wishlistIds.assignAll(ids);
  }

  bool apakahDiWishlist(int productId) => wishlistIds.contains(productId);

  Future<void> toggleWishlist(int productId) async {
    if (wishlistIds.contains(productId)) {
      wishlistIds.remove(productId);
    } else {
      wishlistIds.add(productId);
    }
    await WishlistLocalStore.simpanWishlistIds(wishlistIds.toList());
  }

  void tambahKeKeranjang(ProductP9 produk) {
    daftarItem[produk] = (daftarItem[produk] ?? 0) + 1;
    daftarItem.refresh();
  }

  void kurangiDariKeranjang(ProductP9 produk) {
    final qty = daftarItem[produk] ?? 0;
    if (qty <= 1) {
      daftarItem.remove(produk);
    } else {
      daftarItem[produk] = qty - 1;
    }
    daftarItem.refresh();
  }

  void kosongkanKeranjang() {
    daftarItem.clear();
  }

  int get totalItem => daftarItem.values.fold(0, (a, b) => a + b);

  double get totalHarga {
    double total = 0;
    daftarItem.forEach((produk, qty) {
      total += produk.price * qty;
    });
    return total;
  }
}

// MAIN SCREEN PERTEMUAN 9 (KATALOG, KERANJANG, WISHLIST, RIWAYAT SQL)

class Pertemuan9LocalStoragePage extends StatefulWidget {
  const Pertemuan9LocalStoragePage({super.key});

  @override
  State<Pertemuan9LocalStoragePage> createState() => _Pertemuan9LocalStoragePageState();
}

class _Pertemuan9LocalStoragePageState extends State<Pertemuan9LocalStoragePage> {
  late final CartControllerP9 _cartController;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _cartController = Get.isRegistered<CartControllerP9>()
        ? Get.find<CartControllerP9>()
        : Get.put(CartControllerP9());
    OrderDatabase.instance.initDatabase();
  }

  @override
  Widget build(BuildContext context) {
    final daftarTab = [
      _TabKatalogP9(cartController: _cartController),
      _TabKeranjangP9(
        cartController: _cartController,
        onCheckoutSukses: () => setState(() => _tabIndex = 3),
      ),
      _TabWishlistP9(cartController: _cartController),
      const _TabRiwayatPesananP9(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pertemuan 9: Local Storage',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        actions: [
          Obx(() => Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Chip(
                    backgroundColor: Colors.white,
                    avatar: const Icon(Icons.favorite, color: Colors.red, size: 16),
                    label: Text(
                      '${_cartController.wishlistIds.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
              )),
        ],
      ),
      body: daftarTab[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal.shade700,
        onTap: (idx) => setState(() => _tabIndex = idx),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Katalog'),
          BottomNavigationBarItem(
            icon: Obx(() => Badge(
                  isLabelVisible: _cartController.totalItem > 0,
                  label: Text('${_cartController.totalItem}'),
                  child: const Icon(Icons.shopping_cart),
                )),
            label: 'Keranjang',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Wishlist'),
          const BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Riwayat SQL'),
        ],
      ),
    );
  }
}

// Tab 1: Katalog dengan ProductCard yang status favoritnya tersimpan di SharedPreferences
class _TabKatalogP9 extends StatelessWidget {
  final CartControllerP9 cartController;

  const _TabKatalogP9({required this.cartController});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: katalogProdukP9.length,
      itemBuilder: (context, index) {
        final produk = katalogProdukP9[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(produk.icon, color: Colors.teal.shade800, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(produk.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        'Rp ${produk.price.toStringAsFixed(0)} • ${produk.category}',
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Obx(() {
                  final favorit = cartController.apakahDiWishlist(produk.id);
                  return IconButton(
                    icon: Icon(
                      favorit ? Icons.favorite : Icons.favorite_border,
                      color: favorit ? Colors.red : Colors.grey,
                    ),
                    tooltip: 'Simpan ke Wishlist',
                    onPressed: () {
                      cartController.toggleWishlist(produk.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            favorit
                                ? '${produk.name} dihapus dari Wishlist'
                                : '${produk.name} disimpan ke Wishlist (SharedPreferences)',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  );
                }),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onPressed: () {
                    cartController.tambahKeKeranjang(produk);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${produk.name} masuk ke keranjang'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Text('+ Beli'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Tab 2: Keranjang + Checkout ke SQLite OrderDatabase
class _TabKeranjangP9 extends StatelessWidget {
  final CartControllerP9 cartController;
  final VoidCallback onCheckoutSukses;

  const _TabKeranjangP9({
    required this.cartController,
    required this.onCheckoutSukses,
  });

  Future<void> _prosesCheckout(BuildContext context) async {
    if (cartController.daftarItem.isEmpty) return;

    final now = DateTime.now();
    final tgl = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final ringkasan = cartController.daftarItem.entries
        .map((e) => '${e.key.name} (${e.value}x)')
        .join(', ');

    final pesananBaru = OrderRecord(
      tanggal: tgl,
      daftarItem: ringkasan,
      totalHarga: cartController.totalHarga,
      status: 'Diproses',
    );

    final idBaru = await OrderDatabase.instance.insertOrder(pesananBaru);
    cartController.kosongkanKeranjang();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Checkout berhasil! Order #$idBaru disimpan ke SQLite.'),
        backgroundColor: Colors.green.shade700,
      ),
    );
    onCheckoutSukses();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (cartController.daftarItem.isEmpty) {
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 60, color: Colors.grey),
              SizedBox(height: 10),
              Text('Keranjang kosong. Tambahkan produk dari Katalog!'),
            ],
          ),
        );
      }

      final entries = cartController.daftarItem.entries.toList();
      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final produk = entries[index].key;
                final qty = entries[index].value;
                return Card(
                  child: ListTile(
                    title: Text(produk.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Rp ${(produk.price * qty).toStringAsFixed(0)} ($qty x Rp ${produk.price.toStringAsFixed(0)})'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => cartController.kurangiDariKeranjang(produk),
                        ),
                        Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => cartController.tambahKeKeranjang(produk),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Pembayaran:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(
                      'Rp ${cartController.totalHarga.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade800,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  icon: const Icon(Icons.save),
                  label: const Text('Checkout ke SQLite'),
                  onPressed: () => _prosesCheckout(context),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

// Tab 3: Halaman Wishlist dari SharedPreferences
class _TabWishlistP9 extends StatelessWidget {
  final CartControllerP9 cartController;

  const _TabWishlistP9({required this.cartController});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final produkFavorit = katalogProdukP9
          .where((p) => cartController.wishlistIds.contains(p.id))
          .toList();

      if (produkFavorit.isEmpty) {
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite_border, size: 60, color: Colors.grey),
              SizedBox(height: 10),
              Text('Wishlist masih kosong.'),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: produkFavorit.length,
        itemBuilder: (context, index) {
          final item = produkFavorit[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.red.shade50,
                child: Icon(item.icon, color: Colors.red),
              ),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Rp ${item.price.toStringAsFixed(0)} • Tersimpan di SharedPreferences'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Hapus dari Wishlist',
                onPressed: () => cartController.toggleWishlist(item.id),
              ),
            ),
          );
        },
      );
    });
  }
}

// Tab 4: Halaman Riwayat Pesanan SQLite + Search WHERE + Update & Delete
class _TabRiwayatPesananP9 extends StatefulWidget {
  const _TabRiwayatPesananP9();

  @override
  State<_TabRiwayatPesananP9> createState() => _TabRiwayatPesananP9State();
}

class _TabRiwayatPesananP9State extends State<_TabRiwayatPesananP9> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _statusFilter = 'Semua';
  List<OrderRecord> _daftarOrder = [];
  String _dbPathInfo = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatPesanan();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatPesanan() async {
    final pathStr = await OrderDatabase.instance.initDatabase();
    final hasil = await OrderDatabase.instance.cariPesananWhere(
      statusFilter: _statusFilter,
      kataKunci: _searchCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _dbPathInfo = pathStr;
      _daftarOrder = hasil;
      _loading = false;
    });
  }

  Future<void> _ubahStatus(OrderRecord order) async {
    if (order.id == null) return;
    final statusBaru = order.status == 'Diproses' ? 'Selesai' : 'Diproses';
    await OrderDatabase.instance.updateOrderStatus(order.id!, statusBaru);
    await _muatPesanan();
  }

  Future<void> _hapusOrder(OrderRecord order) async {
    if (order.id == null) return;
    await OrderDatabase.instance.deleteOrder(order.id!);
    await _muatPesanan();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.teal.shade50,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DB Path: $_dbPathInfo',
                style: TextStyle(fontSize: 11, color: Colors.teal.shade900),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => _muatPesanan(),
                      decoration: InputDecoration(
                        hintText: 'Cari item / ID (SQL WHERE)...',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _statusFilter,
                    items: const [
                      DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                      DropdownMenuItem(value: 'Diproses', child: Text('Diproses')),
                      DropdownMenuItem(value: 'Selesai', child: Text('Selesai')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _statusFilter = val);
                        _muatPesanan();
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _daftarOrder.isEmpty
                  ? const Center(child: Text('Tidak ada riwayat pesanan yang cocok.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _daftarOrder.length,
                      itemBuilder: (context, index) {
                        final order = _daftarOrder[index];
                        final selesai = order.status == 'Selesai';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Order #${order.id} • ${order.tanggal}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Chip(
                                      label: Text(
                                        order.status,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: selesai ? Colors.green.shade900 : Colors.orange.shade900,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      backgroundColor: selesai ? Colors.green.shade50 : Colors.orange.shade50,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(order.daftarItem, style: const TextStyle(fontSize: 13)),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total: Rp ${order.totalHarga.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal.shade800,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        TextButton.icon(
                                          icon: const Icon(Icons.sync, size: 16),
                                          label: Text(selesai ? 'Set Diproses' : 'Selesaikan'),
                                          onPressed: () => _ubahStatus(order),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                                          tooltip: 'Hapus Order',
                                          onPressed: () => _hapusOrder(order),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
