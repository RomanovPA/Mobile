import 'package:flutter/material.dart';

// Model Produk TokoKita
class Product {
  final int id;
  final String name;
  final double price;
  final String category;
  final int stock;
  final String description;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.stock,
    required this.description,
  });
}

// Data Dummy Sederhana untuk Navigasi
final List<Product> sampleProducts = [
  Product(
    id: 1,
    name: "Headphone Bluetooth Pro",
    price: 350000,
    category: "Elektronik",
    stock: 10,
    description: "Kualitas audio fidelitas tinggi dengan peredam bising aktif (ANC) dan baterai tahan hingga 30 jam pemakaian.",
  ),
  Product(
    id: 2,
    name: "Kaos Kasual Distro",
    price: 85000,
    category: "Fashion",
    stock: 20,
    description: "Kaos berbahan 100% katun combed 30s premium yang sangat lembut, adem, dan menyerap keringat.",
  ),
  Product(
    id: 3,
    name: "Kopi Arabika Single Origin",
    price: 65000,
    category: "Makanan",
    stock: 8,
    description: "Biji kopi pilihan yang dipanggang dengan profil medium roast, menghasilkan aroma buah dan rasa manis alami.",
  ),
];

// HALAMAN DETAIL PRODUK (Menerima Data & Mengembalikan Nilai)

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int jumlahBeliSekarang = 1;

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.shopping_bag, size: 80, color: Colors.blue),
            ),
            const SizedBox(height: 20),

            Text(
              product.category.toUpperCase(),
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              product.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rp ${product.price.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.teal),
                  ),
                  child: Text(
                    'Stok: ${product.stock}',
                    style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),

            const Text(
              'Deskripsi Produk',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
            ),
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    if (jumlahBeliSekarang > 1) {
                      setState(() => jumlahBeliSekarang--);
                    }
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                  color: Colors.blue,
                  iconSize: 32,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '$jumlahBeliSekarang',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (jumlahBeliSekarang < product.stock) {
                      setState(() => jumlahBeliSekarang++);
                    }
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  color: Colors.blue,
                  iconSize: 32,
                ),
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.add_shopping_cart),
                label: Text('Tambah $jumlahBeliSekarang ke Keranjang'),
                onPressed: () {
                  Navigator.pop(context, jumlahBeliSekarang);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// HALAMAN KATALOG (HomePage) DENGAN PUSHNAMED & MENERIMA KEMBALIAN

class HomePageTab extends StatelessWidget {
  const HomePageTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TokoKita - Beranda'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: sampleProducts.length,
        itemBuilder: (context, index) {
          final item = sampleProducts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.blue,
                child: Icon(Icons.shopping_bag, color: Colors.white),
              ),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Rp ${item.price.toStringAsFixed(0)} | ${item.category}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                final hasilDariDetail = await Navigator.pushNamed(
                  context,
                  '/detail',
                  arguments: item,
                );

                if (hasilDariDetail != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Berhasil menambahkan $hasilDariDetail item "${item.name}" ke keranjang!'),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}

// PLACEHOLDER KERANJANG & PROFIL

class CartPlaceholderTab extends StatelessWidget {
  const CartPlaceholderTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Keranjang Belanja Anda Masih Kosong',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Pilih produk di Beranda untuk mulai berbelanja!',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfilePlaceholderTab extends StatelessWidget {
  const ProfilePlaceholderTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Text(
              'Mahasiswa Pemrograman Mobile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('NIM: 123456789 | Informatika', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

// MAIN PAGE DENGAN BOTTOM NAVIGATION BAR

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tabHalamanAktif = 0;

  final List<Widget> daftarHalamanTab = const [
    HomePageTab(),
    CartPlaceholderTab(),
    ProfilePlaceholderTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: daftarHalamanTab[tabHalamanAktif],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabHalamanAktif,
        onTap: (nomorTabDipilih) {
          setState(() {
            tabHalamanAktif = nomorTabDipilih;
          });
        },
        selectedItemColor: Colors.blue,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// Entry Point
void main() {
  runApp(MaterialApp(
    title: 'TokoKita - Navigasi',
    debugShowCheckedModeBanner: false,
    initialRoute: '/',
    routes: {
      '/': (context) => const MainPage(),
      '/detail': (context) => const ProductDetailPage(),
    },
  ));
}
