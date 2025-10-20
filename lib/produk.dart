import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:vankak/cart.dart';
import 'package:vankak/detail.dart';
import 'package:vankak/home_page.dart';
import 'package:vankak/main.dart';
import 'package:vankak/produkBeau.dart';
import 'package:vankak/produkElec.dart';
import 'package:vankak/produkFood.dart';
import 'package:vankak/produkHouse.dart';
import 'package:vankak/produkObat.dart';
import 'package:vankak/produkSport.dart';

class Produk extends StatefulWidget {
  const Produk({super.key});

  @override
  State<Produk> createState() => _StateProduk();
}

class _StateProduk extends State<Produk> {
  int selectedIndex = 0;
  int _currentIndex = 1; // Added for BottomNavigationBar
  final List<String> tabs = const ["Popular", "Latest", "Best Seller", "Price"];

  // ----- FUNCTION: fetch data dari DummyJSON (kategori: fashion) -----
  Future<List<dynamic>> fetchFashionProducts() async {
    final uris = [
      Uri.parse('https://dummyjson.com/products/category/mens-shirts'),
      Uri.parse('https://dummyjson.com/products/category/womens-dresses'),
      Uri.parse('https://dummyjson.com/products/category/mens-shoes'),
      Uri.parse('https://dummyjson.com/products/category/womens-shoes'),
      Uri.parse('https://dummyjson.com/products/category/mens-watches'),
      Uri.parse('https://dummyjson.com/products/category/womens-watches'),
      Uri.parse('https://dummyjson.com/products/category/tops'),
      Uri.parse('https://dummyjson.com/products/category/sunglasses'),
    ];

    final responses = await Future.wait(uris.map((uri) => http.get(uri)));

    final allProducts = <dynamic>[];

    for (final res in responses) {
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final products = (body['products'] as List<dynamic>?) ?? <dynamic>[];
        allProducts.addAll(products);
      } else {
        throw Exception('Failed to load products from one or more categories');
      }
    }

    return allProducts;
  }

  @override
  void initState() {
    super.initState();
    print('tabs: $tabs, length: ${tabs.length}');
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabWidgets = tabs.asMap().entries.map((entry) {
      final index = entry.key;
      final label = entry.value;
      final isSelected = index == selectedIndex;
      return GestureDetector(
        onTap: () => setState(() => selectedIndex = index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                color: isSelected ? const Color(0xFF4267B2) : Colors.black,
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 2,
              width: isSelected ? 60 : 0,
              color: isSelected ? const Color(0xFF4267B2) : Colors.transparent,
            ),
          ],
        ),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          },
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Cart()),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart),
                ),
              ],
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: tabWidgets,
            ),

            const SizedBox(height: 20),

            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {},
                                child: Image.asset(
                                  'assets/images/kaos.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Fashions",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProdukElec(),
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/hp.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Electronics",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProdukBeau(),
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/cantik.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Beauties",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProdukFood(),
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/makanan.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Foods",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProdukSport(),
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/olah.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Sports",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProdukHouse(),
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/kasur.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Households",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProdukObat(),
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/obat.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Healths",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  showCupertinoDialog(
                                    context: context,
                                    barrierDismissible: true,
                                    builder: (BuildContext context) {
                                      return GestureDetector(
                                        onTap: () {
                                          Navigator.pop(context);
                                        },
                                        child: Material(
                                          color: Colors.black54,
                                          child: Center(
                                            child: GestureDetector(
                                              onTap: () {},
                                              child: CupertinoAlertDialog(
                                                title: Text(
                                                  "Voucher",
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                content: Text(
                                                  "Gunakan kode VOUCHER123 untuk diskon!",
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                actions: [],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/kartu.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Vouchers",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ------------------ products grid ------------------
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: fetchFashionProducts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No products found'));
                  }

                  final products = List<Map<String, dynamic>>.from(
                    snapshot.data!,
                  );

                  return GridView.builder(
                    padding: const EdgeInsets.only(top: 8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.62,
                        ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final p = products[index];
                      final title = p['title']?.toString() ?? '';
                      final price = p['price']?.toString() ?? '';
                      final rating = p['rating']?.toString() ?? '';
                      final images = (p['images'] as List<dynamic>?) ?? [];
                      final imageUrl = images.isNotEmpty
                          ? images.first.toString()
                          : null;

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Detail(product: p),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: imageUrl != null
                                        ? Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            loadingBuilder:
                                                (context, child, progress) {
                                                  if (progress == null)
                                                    return child;
                                                  return const Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  );
                                                },
                                            errorBuilder:
                                                (context, error, stack) =>
                                                    const Center(
                                                      child: Icon(
                                                        Icons.broken_image,
                                                      ),
                                                    ),
                                          )
                                        : Container(
                                            color: Colors.grey[200],
                                            child: const Center(
                                              child: Icon(Icons.image),
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '\$ $price',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        const Icon(Icons.star, size: 14),
                                        const SizedBox(width: 4),
                                        Text(
                                          rating,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // ------------------ Bottom Navigation Bar ------------------
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF4267B2),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Produk()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Cart()),
            );
          } else if (index == 3) {
            // contoh ke halaman profile atau notifikasi nanti
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Profile clicked")));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
