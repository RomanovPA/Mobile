// =======================================================================
// GABUNGAN PROGRESS LENGKAP: TUGAS 1 SAMPAI TUGAS 7
// STUDI KASUS: Aplikasi E-Commerce "TokoKita"
// Pemrograman Mobile - Framework Flutter (Dart) & GetX
// =======================================================================

/*
RINGKASAN INTEGRASI PERTEMUAN 1 - 7:
- Pertemuan 1: Pondasi arsitektur proyek TokoKita & Material 3.
- Pertemuan 2: Model data Product, OOP, null safety, dan kalkulasi harga/diskon.
- Pertemuan 3: Custom widget reusable (PriceLabel, StockBadge, CategoryTag) & status favorit.
- Pertemuan 4: Layout UI (Row, Column, Container + BoxShadow, Stack & Positioned untuk badge).
- Pertemuan 5: Navigasi multi-halaman & BottomNavigationBar (Beranda, Keranjang, Profil).
- Pertemuan 6: State Management GetX (CartController, RxList, Obx, update kuantitas, Checkout).
- Pertemuan 7: HTTP REST API (ProductService, jsonDecode, FutureBuilder, error handling & RefreshIndicator).
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// =======================================================================
// 1. MODEL DATA (Pertemuan 2 & 7)
// =======================================================================

class Product {
  final int id;
  final String name;
  final double price;
  final String category;
  final int stock;
  final String description;
  final String imageUrl;
  // Variabel literal penanda diskon
  final double? iniBuatDiskon;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.stock,
    required this.description,
    required this.imageUrl,
    this.iniBuatDiskon,
  });

  // Logika diskon (Pertemuan 2)
  bool get apakahAdaDiskon => iniBuatDiskon != null && iniBuatDiskon! > 0;

  double get hargaSetelahDiskon {
    if (apakahAdaDiskon) {
      return price - (price * (iniBuatDiskon! / 100));
    }
    return price;
  }

  // Status stok (Pertemuan 2)
  String get statusStokBarang {
    if (stock <= 0) return "Habis";
    if (stock < 5) return "Stok Terbatas";
    return "Tersedia";
  }

  // Parsing JSON REST API (Pertemuan 7)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['title'] ?? 'Produk TokoKita',
      price: ((json['price'] as num?)?.toDouble() ?? 10.0) * 15000, // Konversi USD ke IDR
      category: json['category'] ?? 'Umum',
      stock: 12,
      description: json['description'] ?? 'Deskripsi produk berkualitas tinggi.',
      imageUrl: json['image'] ?? 'https://via.placeholder.com/150',
      iniBuatDiskon: ((json['id'] as int? ?? 1) % 2 == 1) ? 10.0 : null,
    );
  }
}

// Model Item Keranjang (Pertemuan 6)
class CartItem {
  final Product product;
  int jumlahBeli;

  CartItem({required this.product, this.jumlahBeli = 1});

  double get subtotalHargaPerItem => product.hargaSetelahDiskon * jumlahBeli;
}

// Data Dummy Cadangan (Fallback jika offline)
final List<Product> fallbackProducts = [
  Product(
    id: 101,
    name: "Headphone Bluetooth Wireless Pro",
    price: 350000,
    category: "Elektronik",
    stock: 15,
    description: "Headphone over-ear dengan suara bass mendalam dan daya tahan baterai 30 jam.",
    imageUrl: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=300",
    iniBuatDiskon: 10,
  ),
  Product(
    id: 102,
    name: "Kaos Kasual Pria Katun Combed",
    price: 85000,
    category: "Fashion",
    stock: 25,
    description: "Bahan katun 30s premium yang adem dan menyerap keringat seharian.",
    imageUrl: "https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=300",
    iniBuatDiskon: 15,
  ),
  Product(
    id: 103,
    name: "Kopi Arabika Gayo Specialty 250g",
    price: 65000,
    category: "Makanan",
    stock: 4, // Stok Terbatas
    description: "Biji kopi sangrai medium khas dataran tinggi Gayo Aceh dengan cita rasa unik.",
    imageUrl: "https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=300",
  ),
  Product(
    id: 104,
    name: "Mouse Gaming RGB Ergonomis",
    price: 180000,
    category: "Elektronik",
    stock: 0, // Habis
    description: "Sensor optik presisi tinggi hingga 6400 DPI dengan lampu RGB spektakuler.",
    imageUrl: "https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=300",
  ),
];

// =======================================================================
// 2. HTTP SERVICE REST API (Pertemuan 7)
// =======================================================================

class ProductService {
  static const String linkAlamatApi = 'https://fakestoreapi.com/products';

  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse(linkAlamatApi)).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        // Fallback jika API bermasalah
        return fallbackProducts;
      }
    } catch (_) {
      // Fallback jika tidak ada internet
      return fallbackProducts;
    }
  }
}

// =======================================================================
// 3. GETX CONTROLLER (Pertemuan 6)
// =======================================================================

class CartController extends GetxController {
  var daftarItemKeranjang = <CartItem>[].obs;
  var daftarIdFavorit = <int>{}.obs;

  // Toggle Favorit (Pertemuan 3 & 6)
  void ubahStatusFavorit(int idProduk) {
    if (daftarIdFavorit.contains(idProduk)) {
      daftarIdFavorit.remove(idProduk);
    } else {
      daftarIdFavorit.add(idProduk);
    }
  }

  bool apakahProdukFavorit(int idProduk) => daftarIdFavorit.contains(idProduk);

  // Tambah item ke keranjang
  void tambahKeKeranjang(Product product, {int jumlahMasuk = 1}) {
    int posisi = daftarItemKeranjang.indexWhere((element) => element.product.id == product.id);
    if (posisi != -1) {
      daftarItemKeranjang[posisi].jumlahBeli += jumlahMasuk;
      daftarItemKeranjang.refresh();
    } else {
      daftarItemKeranjang.add(CartItem(product: product, jumlahBeli: jumlahMasuk));
    }
  }

  void tambahSatuKuantitas(CartItem item) {
    item.jumlahBeli++;
    daftarItemKeranjang.refresh();
  }

  void kurangSatuKuantitas(CartItem item) {
    if (item.jumlahBeli > 1) {
      item.jumlahBeli--;
      daftarItemKeranjang.refresh();
    } else {
      daftarItemKeranjang.remove(item);
    }
  }

  void hapusDariKeranjang(CartItem item) {
    daftarItemKeranjang.remove(item);
  }

  void kosongkanSemuaKeranjang() {
    daftarItemKeranjang.clear();
  }

  int get totalBanyakBarang => daftarItemKeranjang.fold(0, (sum, item) => sum + item.jumlahBeli);
  double get totalSemuaHarga => daftarItemKeranjang.fold(0.0, (sum, item) => sum + item.subtotalHargaPerItem);
}

// =======================================================================
// 4. CUSTOM WIDGETS REUSABLE (Pertemuan 3 & 4)
// =======================================================================

class PriceLabel extends StatelessWidget {
  final double price;
  final double fontSize;

  const PriceLabel({super.key, required this.price, this.fontSize = 15.0});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Rp ${price.toStringAsFixed(0)}',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Colors.indigo.shade800,
      ),
    );
  }
}

class StockBadge extends StatelessWidget {
  final String status;
  const StockBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.teal;
    if (status == "Habis") color = Colors.red.shade700;
    if (status == "Stok Terbatas") color = Colors.orange.shade800;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 0.8),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class CategoryTag extends StatelessWidget {
  final String category;
  const CategoryTag({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        category.toUpperCase(),
        style: TextStyle(fontSize: 9, color: Colors.grey.shade700, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// ProductCard Gabungan Pertemuan 3, 4, 6
class ProductCardGabungan extends StatelessWidget {
  final Product product;

  const ProductCardGabungan({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          // Navigasi ke Detail via Get.to
          Get.to(() => ProductDetailPage(product: product));
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stack & Positioned untuk Gambar dan Badge Diskon/Stok (Pertemuan 4)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 85,
                      height: 85,
                      color: Colors.grey.shade100,
                      child: Image.network(
                        product.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.shopping_bag, size: 40, color: Colors.indigo),
                      ),
                    ),
                  ),
                  if (product.apakahAdaDiskon)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-${product.iniBuatDiskon!.toStringAsFixed(0)}%',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),

              // Info Produk (Expanded & Flexible)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryTag(category: product.category),
                        const SizedBox(width: 6),
                        StockBadge(status: product.statusStokBarang),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    PriceLabel(price: product.hargaSetelahDiskon),
                  ],
                ),
              ),

              // Tombol Favorit (Obx) & Beli
              Column(
                children: [
                  // ===============================================================
                  // [FITUR: TOMBOL LOVE / FAVORIT REAKTIF GETX (Obx & CartController)]
                  // ===============================================================
                  Obx(() {
                    final isFav = cartController.apakahProdukFavorit(product.id);
                    return IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.grey,
                      ),
                      onPressed: () => cartController.ubahStatusFavorit(product.id),
                    );
                  }),
                  IconButton(
                    icon: const Icon(Icons.add_shopping_cart, color: Colors.indigo),
                    onPressed: () {
                      cartController.tambahKeKeranjang(product);
                      Get.snackbar(
                        'Keranjang Diperbarui',
                        '${product.name} dimasukkan ke keranjang',
                        snackPosition: SnackPosition.BOTTOM,
                        duration: const Duration(seconds: 1),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}

// =======================================================================
// 5. HALAMAN DETAIL PRODUK (Pertemuan 5 & 6)
// =======================================================================

class ProductDetailPage extends StatefulWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  // Variabel literal sederhana pencatat jumlah barang yang ingin dibeli
  int jumlahBeliSekarang = 1;

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk TokoKita'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 220,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Image.network(p.imageUrl, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                CategoryTag(category: p.category),
                const SizedBox(width: 8),
                StockBadge(status: p.statusStokBarang),
              ],
            ),
            const SizedBox(height: 8),
            Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            PriceLabel(price: p.hargaSetelahDiskon, fontSize: 22),
            const Divider(height: 32),
            const Text('Deskripsi:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(p.description, style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87)),
            const SizedBox(height: 24),

            // Selector Jumlah (Pertemuan 5)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    if (jumlahBeliSekarang > 1) setState(() => jumlahBeliSekarang--);
                  },
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.indigo, size: 30),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('$jumlahBeliSekarang', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  onPressed: () {
                    if (jumlahBeliSekarang < p.stock) setState(() => jumlahBeliSekarang++);
                  },
                  icon: const Icon(Icons.add_circle_outline, color: Colors.indigo, size: 30),
                ),
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.add_shopping_cart),
                label: Text('Tambah $jumlahBeliSekarang ke Keranjang'),
                onPressed: () {
                  cartController.tambahKeKeranjang(p, jumlahMasuk: jumlahBeliSekarang);
                  Get.back(); // Kembali via Get.back
                  Get.snackbar('Sukses', '$jumlahBeliSekarang item ${p.name} ditambahkan!');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =======================================================================
// 6. HALAMAN KERANJANG (Pertemuan 6)
// =======================================================================

class CartViewTab extends StatelessWidget {
  const CartViewTab({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja TokoKita'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              if (cartController.daftarItemKeranjang.isEmpty) return;
              Get.defaultDialog(
                title: 'Kosongkan Keranjang?',
                middleText: 'Seluruh isi belanjaan Anda akan dihapus.',
                textConfirm: 'Kosongkan',
                textCancel: 'Batal',
                confirmTextColor: Colors.white,
                buttonColor: Colors.red,
                onConfirm: () {
                  cartController.kosongkanSemuaKeranjang();
                  Get.back();
                },
              );
            },
          ),
        ],
      ),
      body: Obx(() {
        if (cartController.daftarItemKeranjang.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                SizedBox(height: 14),
                Text('Keranjang belanja masih kosong', style: TextStyle(fontSize: 16)),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: cartController.daftarItemKeranjang.length,
                itemBuilder: (context, index) {
                  final item = cartController.daftarItemKeranjang[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text('Subtotal: Rp ${item.subtotalHargaPerItem.toStringAsFixed(0)}',
                                    style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                                onPressed: () => cartController.kurangSatuKuantitas(item),
                              ),
                              Text('${item.jumlahBeli}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add_circle, color: Colors.indigo),
                                onPressed: () => cartController.tambahSatuKuantitas(item),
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
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Belanja:'),
                      Text('Rp ${cartController.totalSemuaHarga.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                    onPressed: () {
                      Get.off(() => Scaffold(
                            appBar: AppBar(title: const Text('Checkout Berhasil'), backgroundColor: Colors.indigo),
                            body: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle, size: 80, color: Colors.green),
                                  const SizedBox(height: 14),
                                  const Text('Terima Kasih Atas Pesanan Anda!', style: TextStyle(fontSize: 18)),
                                  const SizedBox(height: 14),
                                  ElevatedButton(
                                    onPressed: () {
                                      cartController.kosongkanSemuaKeranjang();
                                      Get.offAll(() => const TokoKitaMainScreen());
                                    },
                                    child: const Text('Kembali Belanja'),
                                  ),
                                ],
                              ),
                            ),
                          ));
                    },
                    child: const Text('Bayar Sekarang'),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

// =======================================================================
// 7. HALAMAN UTAMA APLIKASI (BottomNavigation, FutureBuilder & Obx)
// =======================================================================

class TokoKitaMainScreen extends StatefulWidget {
  const TokoKitaMainScreen({super.key});

  @override
  State<TokoKitaMainScreen> createState() => _TokoKitaMainScreenState();
}

class _TokoKitaMainScreenState extends State<TokoKitaMainScreen> {
  int tabHalamanAktif = 0;
  late Future<List<Product>> hasilAmbilProduk;

  @override
  void initState() {
    super.initState();
    hasilAmbilProduk = ProductService.fetchProducts();
  }

  void muatUlangProduk() {
    setState(() {
      hasilAmbilProduk = ProductService.fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();

    final List<Widget> pages = [
      // Tab 1: Beranda Katalog Produk (FutureBuilder + RefreshIndicator)
      Scaffold(
        appBar: AppBar(
          title: const Text('TokoKita E-Commerce'),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          actions: [
            Obx(() => Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart),
                      onPressed: () => setState(() => tabHalamanAktif = 1),
                    ),
                    if (cartController.totalBanyakBarang > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: Text(
                            '${cartController.totalBanyakBarang}',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                )),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async => muatUlangProduk(),
          child: FutureBuilder<List<Product>>(
            future: hasilAmbilProduk,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.indigo));
              }
              final list = snapshot.data ?? fallbackProducts;
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: list.length,
                itemBuilder: (context, index) => ProductCardGabungan(product: list[index]),
              );
            },
          ),
        ),
      ),

      // Tab 2: Keranjang Belanja
      const CartViewTab(),

      // Tab 3: Profil Mahasiswa
      Scaffold(
        appBar: AppBar(title: const Text('Profil Pengguna'), backgroundColor: Colors.indigo, foregroundColor: Colors.white),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(radius: 40, backgroundColor: Colors.indigo, child: Icon(Icons.person, size: 45, color: Colors.white)),
              SizedBox(height: 14),
              Text('Mahasiswa Pemrograman Mobile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text('Aplikasi TokoKita Terintegrasi (Pertemuan 1 - 7)', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    ];

    return Scaffold(
      body: pages[tabHalamanAktif],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabHalamanAktif,
        selectedItemColor: Colors.indigo,
        onTap: (index) => setState(() => tabHalamanAktif = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Keranjang'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// =======================================================================
// ENTRY POINT APLIKASI
// =======================================================================

void main() {
  Get.put(CartController());
  runApp(const GetMaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'TokoKita - Gabungan Tugas 1-7',
    home: TokoKitaMainScreen(),
  ));
}
