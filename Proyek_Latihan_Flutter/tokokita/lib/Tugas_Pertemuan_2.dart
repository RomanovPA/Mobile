const String NAMA_TOKO = "TokoKita Official";

// CLASS MODEL DATA PRODUK (OOP & Null Safety)

class Product {
  final int id;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final int stock;
  final String? description;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.stock,
    this.description,
  });

  // Method untuk menentukan status stok
  String getStatusStok() {
    if (stock <= 0) {
      return "Habis";
    } else if (stock < 5) {
      return "Stok Terbatas";
    } else {
      return "Tersedia";
    }
  }

  // Method untuk menampilkan ringkasan informasi produk
  void printInfo() {
    print("[$id] $name - Rp ${price.toStringAsFixed(0)} | Stok: $stock (${getStatusStok()})");
    if (description != null) {
      print("    Deskripsi: $description");
    }
  }
}

// Inheritance: Class turunan untuk produk dengan diskon khusus
class DiscountedProduct extends Product {
  final double iniBuatDiskon;

  DiscountedProduct({
    required super.id,
    required super.name,
    required super.price,
    required super.imageUrl,
    required super.category,
    required super.stock,
    super.description,
    required this.iniBuatDiskon,
  });

  // Method menghitung harga akhir setelah diskon
  double getFinalPrice() {
    return price - (price * (iniBuatDiskon / 100));
  }

  @override
  void printInfo() {
    super.printInfo();
    print("    Diskon: ${iniBuatDiskon.toStringAsFixed(0)}% -> Harga Final: Rp ${getFinalPrice().toStringAsFixed(0)}");
  }
}

// LOGIKA FUNGSI (Function, Optional Named Parameter, Arrow Function)

// Function dengan named & optional parameter beserta default value
double hitungHargaSetelahDiskon(double hargaAsli, {double iniBuatDiskon = 0.0}) {
  return hargaAsli - (hargaAsli * (iniBuatDiskon / 100));
}

// Arrow function untuk format mata uang Rupiah sederhana
String formatRupiah(double nominal) => "Rp ${nominal.toStringAsFixed(0)}";

// Function menghitung total belanja dari sekumpulan produk
double hitungTotalBelanja(List<Product> keranjang) {
  double totalHargaSemua = 0.0;
  for (var barang in keranjang) {
    totalHargaSemua += barang.price;
  }
  return totalHargaSemua;
}

// Function menentukan persentase diskon berdasarkan kategori (switch-case)
double getDiskonKategori(String kategori) {
  switch (kategori.toLowerCase()) {
    case 'elektronik':
      return 10.0;
    case 'fashion':
      return 15.0;
    case 'makanan':
      return 5.0;
    default:
      return 0.0;
  }
}

// TUGAS MANDIRI 2: DAFTAR 8 DATA DUMMY PRODUK TOKOKITA

List<Product> dummyProducts = [
  Product(
    id: 1,
    name: "Headphone Bluetooth Wireless",
    price: 350000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Elektronik",
    stock: 12,
    description: "Headphone nyaman dengan suara bass yang jernih.",
  ),
  DiscountedProduct(
    id: 2,
    name: "Kaos Polos Cotton Combed",
    price: 75000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Fashion",
    stock: 25,
    description: "Bahan katun adem ukuran regular fit.",
    iniBuatDiskon: 15.0,
  ),
  Product(
    id: 3,
    name: "Kopi Arabika Gayo 250g",
    price: 65000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Makanan",
    stock: 4,
    description: "Biji kopi sangrai khas dataran tinggi Gayo.",
  ),
  Product(
    id: 4,
    name: "Mouse Gaming RGB Ergonomis",
    price: 180000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Elektronik",
    stock: 8,
    description: "DPI switchable hingga 7200 DPI.",
  ),
  DiscountedProduct(
    id: 5,
    name: "Jaket Hoodie Casual Pria",
    price: 220000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Fashion",
    stock: 3,
    description: "Bahan fleece tebal cocok untuk udara dingin.",
    iniBuatDiskon: 10.0,
  ),
  Product(
    id: 6,
    name: "Keripik Singkong Balado Gurih",
    price: 20000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Makanan",
    stock: 0,
    description: "Camilan renyah pedas manis khas Nusantara.",
  ),
  Product(
    id: 7,
    name: "Smartwatch Fitness Tracker",
    price: 450000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Elektronik",
    stock: 15,
    description: "Pelacak detak jantung, langkah kaki, dan tidur.",
  ),
  Product(
    id: 8,
    name: "Tas Ransel Laptop Anti Air",
    price: 280000,
    imageUrl: "https://via.placeholder.com/150",
    category: "Fashion",
    stock: 7,
    description: null,
  ),
];

// PROGRAM UTAMA (Pengujian Seluruh Fitur & Output Praktikum 2)

void main() {
  print("==================================================");
  print("SELAMAT DATANG DI $NAMA_TOKO");
  print("Praktikum 2: Eksperimen Dasar Dart & Model Data");
  print("==================================================\n");

  print("--- 1. Uji Variabel & Tipe Data ---");
  var namaAdmin = "Rian";
  int totalKategori = 3;
  double versiApp = 1.0;
  bool statusTokoBuka = DateTime.now().hour >= 0;
  List<String> daftarKategori = ["Elektronik", "Fashion", "Makanan"];
  Map<String, dynamic> infoSingkat = {
    "toko": NAMA_TOKO,
    "admin": namaAdmin,
    "status": statusTokoBuka ? "Buka" : "Tutup",
  };

  print("Admin: $namaAdmin | Total Kategori: $totalKategori ($daftarKategori) | Versi: $versiApp");
  print("Data Map: $infoSingkat\n");

  print("--- 2. Uji Operator & Logika Produk ---");
  double hargaSatuBarang = 100000;
  int jumlahBeliBarang = 2;
  double totalSebelumDiskon = hargaSatuBarang * jumlahBeliBarang;
  int stokBarangAwal = 10;
  int sisaStokSekarang = stokBarangAwal - jumlahBeliBarang;

  print("Beli $jumlahBeliBarang item @ $hargaSatuBarang = Total: $totalSebelumDiskon");
  print("Sisa stok: $sisaStokSekarang (Stok cukup? ${sisaStokSekarang >= 0})");

  bool apakahLayakTampil = (sisaStokSekarang > 0) && (hargaSatuBarang > 0);
  print("Produk layak tampil di katalog: $apakahLayakTampil\n");

  print("--- 3. Uji Pengurangan Stok (While Loop) ---");
  int hitungMundurStok = 3;
  while (hitungMundurStok > 0) {
    print("Item terjual 1, sisa stok: $hitungMundurStok");
    hitungMundurStok--;
  }
  print("Stok sekarang habis: $hitungMundurStok\n");

  print("--- 4. Uji Diskon Kategori (Switch-Case) & Function ---");
  for (var kat in daftarKategori) {
    double iniBuatDiskon = getDiskonKategori(kat);
    double hargaAsli = 100000;
    double hargaSetelahPotongan = hitungHargaSetelahDiskon(hargaAsli, iniBuatDiskon: iniBuatDiskon);
    print("Kategori $kat -> Diskon $iniBuatDiskon% -> Dari ${formatRupiah(hargaAsli)} jadi ${formatRupiah(hargaSetelahPotongan)}");
  }
  print("");

  print("--- 5. Daftar 8 Produk TokoKita (OOP & Status Stok) ---");
  for (var produk in dummyProducts) {
    produk.printInfo();
  }
  print("");

  print("--- 6. Uji Hitung Total Belanja ---");
  List<Product> daftarBelanjaanSaya = [dummyProducts[0], dummyProducts[1], dummyProducts[2]];
  print("Keranjang Belanja:");
  for (var p in daftarBelanjaanSaya) {
    print(" - ${p.name} : ${formatRupiah(p.price)}");
  }
  double totalUangBelanja = hitungTotalBelanja(daftarBelanjaanSaya);
  print("TOTAL BELANJA: ${formatRupiah(totalUangBelanja)}");
  print("==================================================");
}
