import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vankak/cart_provider.dart';
import 'package:vankak/checkout_page.dart';
import 'package:vankak/home_page.dart';
import 'package:vankak/main.dart';
import 'package:vankak/produk.dart';

class Cart extends StatefulWidget {
  const Cart({super.key});

  @override
  State<Cart> createState() => _CartState();
}

class _CartState extends State<Cart> {
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;

    // debug print untuk memastikan data sampai di sini
    debugPrint('Cart items count: ${items.length}');
    if (items.isNotEmpty) {
      try {
        debugPrint(const JsonEncoder.withIndent('  ').convert(items));
      } catch (_) {
        debugPrint('Cart items (raw): $items');
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Your Cart",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => HomePage()),
            );
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),

      // ===== BODY =====
      body: items.isEmpty
          ? Center(
              child: Text(
                "Your cart is still empty",
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 16,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      // aman mengambil image: pakai thumbnail dulu, lalu images list
                      final imageUrl =
                          (item['thumbnail'] != null &&
                              item['thumbnail'].toString().isNotEmpty)
                          ? item['thumbnail'].toString()
                          : (item['images'] != null &&
                                (item['images'] is List) &&
                                (item['images'] as List).isNotEmpty)
                          ? (item['images'] as List).first.toString()
                          : null;

                      final title =
                          (item['title'] ?? item['name'] ?? 'No Title')
                              .toString();
                      final description = (item['description'] ?? '')
                          .toString();
                      final quantity = (item['quantity'] ?? 1) as int;
                      final price = (() {
                        final p = item['price'];
                        if (p is num) return p.toDouble();
                        if (p is String) return double.tryParse(p) ?? 0.0;
                        return 0.0;
                      })();

                      void updateQuantity(int newQty) {
                        if (newQty < 1) return;
                        setState(() {
                          items[index]['quantity'] = newQty;
                        });
                        cart.updateQuantity(index, newQty);
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageUrl != null
                                ? SizedBox(
                                    width: 60,
                                    height: 60,
                                    child: Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (context, child, progress) {
                                        if (progress == null) return child;
                                        return Container(
                                          color: Colors.grey[200],
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              value:
                                                  progress.expectedTotalBytes !=
                                                      null
                                                  ? progress.cumulativeBytesLoaded /
                                                        (progress
                                                                .expectedTotalBytes ??
                                                            1)
                                                  : null,
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey[200],
                                        child: const Icon(Icons.broken_image),
                                      ),
                                    ),
                                  )
                                : Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      Icons.image_not_supported,
                                    ),
                                  ),
                          ),

                          title: Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (description.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6.0),
                                  child: Text(
                                    description,
                                    style: GoogleFonts.poppins(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      updateQuantity(quantity - 1);
                                    },
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                    color: Color(0xFFE57373),
                                  ),
                                  const SizedBox(width: 1),
                                  Container(
                                    width: 40,
                                    alignment: Alignment.center,
                                    child: Text(
                                      quantity.toString(),
                                      style: GoogleFonts.poppins(fontSize: 14),
                                    ),
                                  ),
                                  const SizedBox(width: 1),
                                  IconButton(
                                    onPressed: () {
                                      updateQuantity(quantity + 1);
                                    },
                                    icon: const Icon(Icons.add_circle_outline),
                                    color: Color(0xFF4CAF50),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "\$${price.toStringAsFixed(2)}",
                                style: GoogleFonts.poppins(
                                  color: Colors.redAccent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          isThreeLine: description.isNotEmpty,

                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              cart.removeFromCart(index);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text(
                                    "$title deleted from cart",
                                    style: GoogleFonts.poppins(),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.payment),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF4267B2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: items.isEmpty
                              ? null
                              : () {
                                  final firstProductId =
                                      items.isNotEmpty && items[0]['id'] != null
                                      ? items[0]['id'] as int
                                      : null;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CheckoutPage(
                                        productId: firstProductId,
                                      ),
                                    ),
                                  );
                                },
                          label: Center(
                            child: Text(
                              "Checkout",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

      // ===== BOTTOM NAVIGATION BAR =====
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2, // Cart selected
        selectedItemColor: const Color(0xFF4267B2),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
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
            // Already on Cart
          } else if (index == 3) {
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
