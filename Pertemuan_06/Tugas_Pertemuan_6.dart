import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Model Produk TokoKita
class Product {
  final int id;
  final String name;
  final double price;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
  });
}

// Model Item Keranjang (dengan kuantitas)
class CartItem {
  final Product product;
  int jumlahBeli;

  CartItem({required this.product, this.jumlahBeli = 1});

  double get subtotalHargaPerItem => product.price * jumlahBeli;
}

// GETX CONTROLLER (State Management Terpusat)

class CartController extends GetxController {
  var daftarItemKeranjang = <CartItem>[].obs;

  // Menambah produk ke keranjang
  void tambahKeKeranjang(Product product, {int jumlahMasuk = 1}) {
    int posisi = daftarItemKeranjang.indexWhere((element) => element.product.id == product.id);
    if (posisi != -1) {
      daftarItemKeranjang[posisi].jumlahBeli += jumlahMasuk;
      daftarItemKeranjang.refresh();
    } else {
      daftarItemKeranjang.add(CartItem(product: product, jumlahBeli: jumlahMasuk));
    }
  }

  // Menambah kuantitas item
  void tambahSatuKuantitas(CartItem item) {
    item.jumlahBeli++;
    daftarItemKeranjang.refresh();
  }

  // Mengurangi kuantitas item
  void kurangSatuKuantitas(CartItem item) {
    if (item.jumlahBeli > 1) {
      item.jumlahBeli--;
      daftarItemKeranjang.refresh();
    } else {
      hapusDariKeranjang(item);
    }
  }

  // Menghapus item dari keranjang
  void hapusDariKeranjang(CartItem item) {
    daftarItemKeranjang.remove(item);
  }

  // Mengosongkan seluruh keranjang
  void kosongkanSemuaKeranjang() {
    daftarItemKeranjang.clear();
  }

  int get totalBanyakBarang => daftarItemKeranjang.fold(0, (sum, item) => sum + item.jumlahBeli);

  double get totalSemuaHarga => daftarItemKeranjang.fold(0.0, (sum, item) => sum + item.subtotalHargaPerItem);
}

// DATA DUMMY

final List<Product> catalogProducts = [
  Product(id: 1, name: "Headphone Bluetooth Pro", price: 350000, category: "Elektronik"),
  Product(id: 2, name: "Kaos Kasual Distro", price: 85000, category: "Fashion"),
  Product(id: 3, name: "Kopi Arabika Gayo 250g", price: 65000, category: "Makanan"),
  Product(id: 4, name: "Mouse Gaming RGB", price: 175000, category: "Elektronik"),
  Product(id: 5, name: "Tas Ransel Laptop", price: 290000, category: "Fashion"),
];

// TAMPILAN BERANDA (HomePage) DENGAN OBX BADGE KERANJANG

class HomePageGetX extends StatelessWidget {
  const HomePageGetX({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TokoKita - GetX Store'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          Obx(() {
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {
                    Get.to(() => const CartPageGetX());
                  },
                ),
                if (cartController.totalBanyakBarang > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Text(
                        '${cartController.totalBanyakBarang}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: catalogProducts.length,
        itemBuilder: (context, index) {
          final product = catalogProducts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.indigo.shade100,
                child: Icon(Icons.shopping_bag, color: Colors.indigo.shade800),
              ),
              title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Rp ${product.price.toStringAsFixed(0)} | ${product.category}'),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  cartController.tambahKeKeranjang(product);
                  Get.snackbar(
                    'Berhasil Ditambahkan',
                    '${product.name} telah masuk ke keranjang',
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 1),
                    backgroundColor: Colors.black87,
                    colorText: Colors.white,
                  );
                },
                child: const Text('Beli'),
              ),
            ),
          );
        },
      ),
    );
  }
}

// HALAMAN KERANJANG (CartPage) DENGAN OBX, KUANTITAS & KOSONGKAN

class CartPageGetX extends StatelessWidget {
  const CartPageGetX({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Kosongkan Keranjang',
            onPressed: () {
              if (cartController.daftarItemKeranjang.isEmpty) return;
              Get.defaultDialog(
                title: 'Konfirmasi',
                middleText: 'Apakah Anda yakin ingin mengosongkan seluruh isi keranjang?',
                textConfirm: 'Ya, Kosongkan',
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
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.remove_shopping_cart_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                const Text('Keranjang Anda kosong!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Mulai Belanja'),
                ),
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
                  final cartItem = cartController.daftarItemKeranjang[index];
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
                                Text(
                                  cartItem.product.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rp ${cartItem.product.price.toStringAsFixed(0)}',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Subtotal: Rp ${cartItem.subtotalHargaPerItem.toStringAsFixed(0)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                                onPressed: () => cartController.kurangSatuKuantitas(cartItem),
                              ),
                              Text(
                                '${cartItem.jumlahBeli}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle, color: Colors.indigo),
                                onPressed: () => cartController.tambahSatuKuantitas(cartItem),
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
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, -3)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Pembayaran', style: TextStyle(color: Colors.grey)),
                      Text(
                        'Rp ${cartController.totalSemuaHarga.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: () {
                      Get.off(() => CheckoutPageGetX(
                            totalBelanja: cartController.totalSemuaHarga,
                            totalItem: cartController.totalBanyakBarang,
                          ));
                    },
                    child: const Text('Checkout'),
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

// HALAMAN CHECKOUT

class CheckoutPageGetX extends StatelessWidget {
  final double totalBelanja;
  final int totalItem;

  const CheckoutPageGetX({
    super.key,
    required this.totalBelanja,
    required this.totalItem,
  });

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan Checkout'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
              const SizedBox(height: 16),
              const Text(
                'Pesanan Berhasil Disiapkan!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Jumlah Barang:'),
                          Text('$totalItem item', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Biaya:'),
                          Text(
                            'Rp ${totalBelanja.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Text('Kembali ke Katalog Utama'),
                onPressed: () {
                  cartController.kosongkanSemuaKeranjang();
                  Get.offAll(() => const HomePageGetX());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Entry Point GetX App
void main() {
  Get.put(CartController());

  runApp(const GetMaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'TokoKita - GetX',
    home: HomePageGetX(),
  ));
}
