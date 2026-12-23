import 'package:flutter/material.dart';

// Model Produk Sederhana dari Pertemuan 2
class Product {
  final int id;
  final String name;
  final double price;
  final String category;
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.stock,
  });

  String getStatusStok() {
    if (stock <= 0) return "Habis";
    if (stock < 5) return "Stok Terbatas";
    return "Tersedia";
  }
}

// CUSTOM WIDGET PENDUKUNG (StatelessWidget Reusable)

// Custom Widget PriceLabel untuk menampilkan harga berformat Rupiah
class PriceLabel extends StatelessWidget {
  final double price;
  final double fontSize;

  const PriceLabel({
    super.key,
    required this.price,
    this.fontSize = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      'Rp ${price.toStringAsFixed(0)}',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Colors.green.shade700,
      ),
    );
  }
}

// Custom Widget StockBadge dengan warna dinamis sesuai status stok
class StockBadge extends StatelessWidget {
  final String status;

  const StockBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color warnaBadgeStok;
    if (status == 'Habis') {
      warnaBadgeStok = Colors.red;
    } else if (status == 'Stok Terbatas') {
      warnaBadgeStok = Colors.orange;
    } else {
      warnaBadgeStok = Colors.teal;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warnaBadgeStok.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: warnaBadgeStok, width: 0.8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: warnaBadgeStok,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// Custom Widget CategoryTag untuk menampilkan kategori
class CategoryTag extends StatelessWidget {
  final String category;

  const CategoryTag({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        category,
        style: TextStyle(
          color: Colors.blueGrey.shade800,
          fontSize: 11,
        ),
      ),
    );
  }
}

// PRODUCT CARD (StatefulWidget dengan Lifecycle & Favorit)

class ProductCard extends StatefulWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool apakahFavorit = false;

  @override
  void initState() {
    super.initState();
    print("[Lifecycle] initState() dipanggil untuk produk: ${widget.product.name}");
  }

  @override
  void dispose() {
    print("[Lifecycle] dispose() dipanggil untuk produk: ${widget.product.name}");
    super.dispose();
  }

  void ubahStatusFavorit() {
    setState(() {
      apakahFavorit = !apakahFavorit;
    });
    print("[Interaksi] Status favorit ${widget.product.name} sekarang: $apakahFavorit");
  }

  @override
  Widget build(BuildContext context) {
    print("[Lifecycle] build() dipanggil untuk produk: ${widget.product.name}");

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.image, size: 36, color: Colors.blueGrey),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.product.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          apakahFavorit ? Icons.favorite : Icons.favorite_border,
                          color: apakahFavorit ? Colors.red : Colors.grey,
                        ),
                        onPressed: ubahStatusFavorit,
                      ),
                    ],
                  ),

                  Row(
                    children: [
                      CategoryTag(category: widget.product.category),
                      const SizedBox(width: 8),
                      StockBadge(status: widget.product.getStatusStok()),
                    ],
                  ),
                  const SizedBox(height: 8),

                  PriceLabel(price: widget.product.price),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// MAIN RUNNER APLIKASI PERTEMUAN 3

void main() {
  runApp(const Pertemuan3App());
}

class Pertemuan3App extends StatelessWidget {
  const Pertemuan3App({super.key});

  @override
  Widget build(BuildContext context) {
    final sampleProducts = [
      Product(
        id: 1,
        name: "Headphone Bluetooth Wireless",
        price: 350000,
        category: "Elektronik",
        stock: 12,
      ),
      Product(
        id: 2,
        name: "Kopi Arabika Gayo 250g",
        price: 65000,
        category: "Makanan",
        stock: 3,
      ),
      Product(
        id: 3,
        name: "Keripik Singkong Balado",
        price: 20000,
        category: "Makanan",
        stock: 0,
      ),
    ];

    return MaterialApp(
      title: 'TokoKita - Pertemuan 3',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('TokoKita - ProductCard & Lifecycle'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(vertical: 10),
          children: sampleProducts
              .map((prod) => ProductCard(product: prod))
              .toList(),
        ),
      ),
    );
  }
}
