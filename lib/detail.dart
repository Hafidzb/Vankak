import "package:flutter/material.dart";
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vankak/cart_provider.dart';
import 'package:vankak/checkout_page.dart';

class Detail extends StatelessWidget {
  final Map<String, dynamic> product;

  const Detail({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        (product['images'] != null && (product['images'] as List).isNotEmpty)
        ? (product['images'] as List).first.toString()
        : null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          product['title'] ?? 'Detail Produk',
          style: GoogleFonts.poppins(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Gambar produk utama ---
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, st) => Container(
                    height: 250,
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, size: 80),
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // --- Judul & harga ---
            Text(
              product['title'] ?? '',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              // show price in dollar
              '\$${_priceToString(product['price'])}',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),

            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 5),
                Text(
                  '${product['rating'] ?? '-'}',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- Deskripsi ---
            Text(
              'Description',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product['description'] ?? 'No description available.',
              style: GoogleFonts.poppins(fontSize: 14, height: 1.5),
            ),

            const SizedBox(height: 30),

            // --- Tombol bawah ---
            Row(
              children: [
                // Tombol "Masukkan Keranjang"
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showBuyModal(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      shape: const RoundedRectangleBorder(),
                    ),
                    icon: const Icon(
                      Icons.shopping_cart,
                      color: Colors.black,
                      size: 24,
                    ),
                    label: Text(
                      "Add To Cart",
                      style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Tombol "Beli Sekarang"
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showBuyModal(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4267B2),
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      shape: const RoundedRectangleBorder(),
                    ),
                    child: Text(
                      "Buy Now!",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------
  // MODAL BOTTOM SHEET (menggunakan product dari this.product)
  // ----------------------------
  void _showBuyModal(BuildContext context) {
    // read product data once (safe conversion)
    final Map<String, dynamic> p = product;
    final String productName = p['title']?.toString() ?? 'Produk';
    final List<dynamic> imagesDynamic = (p['images'] is List)
        ? p['images'] as List
        : <dynamic>[];
    final List<String> images = imagesDynamic.map((e) => e.toString()).toList();
    final String? productImage = images.isNotEmpty ? images[0] : null;
    final double price = (p['price'] is num)
        ? (p['price'] as num).toDouble()
        : double.tryParse(p['price']?.toString() ?? '') ?? 0.0;
    final int stock = (p['stock'] is int)
        ? p['stock'] as int
        : int.tryParse(p['stock']?.toString() ?? '') ?? 0;

    // use first up to 3 images as "models"
    final List<String> models = images.isNotEmpty
        ? images.take(3).toList()
        : <String>[];
    final List<String> sizes = ["S", "M", "L", "XL", "XXL"];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (BuildContext context) {
        int quantity = 1;
        String? selectedModel;
        String? selectedSize;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.75,
              maxChildSize: 0.95,
              minChildSize: 0.4,
              builder: (_, controller) => SingleChildScrollView(
                controller: controller,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // small handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // Header Produk
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: productImage != null
                              ? Image.network(
                                  productImage,
                                  width: 90,
                                  height: 90,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 90,
                                    height: 90,
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 40,
                                    ),
                                  ),
                                )
                              : Container(
                                  width: 90,
                                  height: 90,
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 40,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '\$${price.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Stock: $stock',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Pilih Model (dari images)
                    if (models.isNotEmpty) ...[
                      Text(
                        "Choose Model",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        children: models.map((imageUrl) {
                          final idx = models.indexOf(imageUrl);
                          return GestureDetector(
                            onTap: () =>
                                setModalState(() => selectedModel = imageUrl),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: selectedModel == imageUrl
                                    ? Colors.blue[50]
                                    : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selectedModel == imageUrl
                                      ? Colors.blue
                                      : Colors.transparent,
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      bottomLeft: Radius.circular(8),
                                    ),
                                    child: Image.network(
                                      imageUrl,
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 70,
                                        height: 70,
                                        color: Colors.grey[200],
                                        child: const Icon(
                                          Icons.image_not_supported,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "Model ${idx + 1}",
                                    style: GoogleFonts.poppins(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Pilih Ukuran
                    Text(
                      "Size",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: sizes.map((size) {
                        final isSelected = selectedSize == size;
                        return ChoiceChip(
                          label: Text(
                            size,
                            style: GoogleFonts.poppins(
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (_) =>
                              setModalState(() => selectedSize = size),
                          selectedColor: const Color(0xFF4267B2),
                          backgroundColor: Colors.grey[200],
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // Jumlah
                    Text(
                      "Quantity",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (quantity > 1) setModalState(() => quantity--);
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            quantity.toString(),
                            style: GoogleFonts.poppins(fontSize: 16),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setModalState(() => quantity++),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Tombol Beli Sekarang
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[300],
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              final cart = Provider.of<CartProvider>(
                                context,
                                listen: false,
                              );

                              final itemToAdd = {
                                "id": product['id'],
                                "title": product['title'],
                                "price": price,
                                "images": product['images'],
                                "description": product['description'],
                                "selectedModel": selectedModel,
                                "selectedSize": selectedSize,
                                "quantity": quantity,
                                "subtotal": (price * quantity),
                              };

                              cart.addToCart(itemToAdd);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "$productName added to cart!",
                                    style: GoogleFonts.poppins(),
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.shopping_cart,
                              color: Colors.black,
                            ),
                            label: Text(
                              "Cart",
                              style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4267B2),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              final cart = Provider.of<CartProvider>(
                                context,
                                listen: false,
                              );

                              final itemToAdd = {
                                "id": product['id'],
                                "title": product['title'],
                                "price": price,
                                "images": product['images'],
                                "description": product['description'],
                                "selectedModel": selectedModel,
                                "selectedSize": selectedSize,
                                "quantity": quantity,
                                "subtotal": (price * quantity),
                              };

                              cart.addToCart(itemToAdd);

                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      CheckoutPage(productId: product['id']),
                                ),
                              );
                            },
                            child: Text(
                              "Buy Now!",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // helper: convert price to string (keep dollars)
  static String _priceToString(dynamic price) {
    try {
      if (price is num) {
        // show two decimals if has cents, otherwise show without decimals
        if (price % 1 == 0) return price.toInt().toString();
        return price.toStringAsFixed(2);
      }
      return price?.toString() ?? '0';
    } catch (e) {
      return price?.toString() ?? '0';
    }
  }
}
