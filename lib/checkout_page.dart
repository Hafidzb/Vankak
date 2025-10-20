import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:vankak/payment_page.dart';
import 'package:vankak/produk.dart';
import 'package:provider/provider.dart';
import 'package:vankak/cart_provider.dart';
import 'package:vankak/gopay.dart';
import 'package:vankak/landing_checkout.dart' as landing;
import 'package:firebase_auth/firebase_auth.dart';

class CheckoutPage extends StatefulWidget {
  final int? productId; // Accept product id from Detail page

  const CheckoutPage({super.key, this.productId});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  Map<String, dynamic>? product;
  String? selectedPaymentMethod;
  double? shippingCost;
  String? selectedCourierName;
  bool loadingOngkir = false;
  List<Map<String, dynamic>> availableCouriers = [];
  String? nickname;

  Future<void> fetchProductById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('https://dummyjson.com/products/$id'),
      );
      if (response.statusCode == 200) {
        setState(() {
          product = jsonDecode(response.body);
        });
        fetchOngkir();
      }
    } catch (_) {}
  }

  Future<void> fetchOngkir() async {
    setState(() {
      loadingOngkir = true;
    });
    try {
      final response = await http.post(
        Uri.parse('https://api.biteship.com/v1/couriers/domestic/rates'),
        headers: {
          'Authorization': 'Bearer YOUR_BITESHIP_API_KEY',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "origin_area_id": "ID-JKT-1",
          "destination_area_id": "ID-BDG-1",
          "couriers": ["jne", "sicepat", "anteraja", "pos", "lionparcel"],
          "items": [
            {
              "name": product?["title"] ?? "Barang",
              "quantity": 1,
              "value": product?["price"] ?? 10,
              "weight": max(100, (product?["weight"] ?? 100)),
            },
          ],
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final pricing = (data["pricing"] as List?) ?? [];
        if (pricing.isNotEmpty) {
          availableCouriers = pricing
              .map<Map<String, dynamic>>(
                (c) => {
                  "name": c["courier_name"] ?? c["courier_code"] ?? "Kurir",
                  "service": c["service_name"] ?? "Service",
                  "price": (c["price"] is num) ? c["price"].toDouble() : 0.0,
                },
              )
              .toList();
          // Default select first courier
          setState(() {
            selectedCourierName =
                availableCouriers[0]["name"] +
                " - " +
                availableCouriers[0]["service"];
            shippingCost = availableCouriers[0]["price"];
          });
        } else {
          // fallback static
          setState(() {
            availableCouriers = [
              {"name": "JNE", "service": "REG", "price": 2.0},
              {"name": "SiCepat", "service": "BEST", "price": 2.5},
            ];
            selectedCourierName =
                availableCouriers[0]["name"] +
                " - " +
                availableCouriers[0]["service"];
            shippingCost = availableCouriers[0]["price"];
          });
        }
      } else {
        setState(() {
          availableCouriers = [
            {"name": "JNE", "service": "REG", "price": 2.0},
            {"name": "SiCepat", "service": "BEST", "price": 2.5},
          ];
          selectedCourierName =
              availableCouriers[0]["name"] +
              " - " +
              availableCouriers[0]["service"];
          shippingCost = availableCouriers[0]["price"];
        });
      }
    } catch (_) {
      setState(() {
        availableCouriers = [
          {"name": "JNE", "service": "REG", "price": 2.0},
          {"name": "SiCepat", "service": "BEST", "price": 2.5},
        ];
        selectedCourierName =
            availableCouriers[0]["name"] +
            " - " +
            availableCouriers[0]["service"];
        shippingCost = availableCouriers[0]["price"];
      });
    }
    setState(() {
      loadingOngkir = false;
    });
  }

  void _selectCourierDialog() async {
    if (availableCouriers.isEmpty) return;
    final selected = await showCupertinoDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Pilih Jasa Pengiriman'),
        children: availableCouriers
            .map(
              (c) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, c),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${c["name"]} - ${c["service"]}'),
                    Text('\$${(c["price"] as double).toStringAsFixed(2)}'),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected != null) {
      setState(() {
        selectedCourierName = selected["name"] + " - " + selected["service"];
        shippingCost = selected["price"];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final id = widget.productId ?? 1;
    fetchProductById(id);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userName = nickname ?? user?.displayName ?? user?.email ?? 'User';
    final price = (product?['price'] is num)
        ? (product?['price'] as num).toDouble()
        : double.tryParse(product?['price']?.toString() ?? '') ?? 0.0;
    final shipping = shippingCost ?? 0.0;
    final total = price + shipping;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      backgroundColor: Colors.white,
      body: product == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Address Info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Colors.black54,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                user?.email ?? "",
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                              Text(
                                "JL. Sukamaju Bawah Jembatan Pantura Timur",
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Product Info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "Best Seller",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "MALL SHOPPING",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                product!['thumbnail'],
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product!['title'],
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product!['description'],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "\$${price.toStringAsFixed(2)}",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Shipping
                        Text(
                          "Pengiriman",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: _selectCourierDialog,
                                    child: Row(
                                      children: [
                                        Text(
                                          selectedCourierName ?? "Pilih Kurir",
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: Colors.blue,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.arrow_drop_down,
                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    "Garasi tiba 5 - 7 Agustus",
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              loadingOngkir
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      shippingCost != null
                                          ? "\$${shippingCost!.toStringAsFixed(2)}"
                                          : "-",
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Payment method
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.payment_outlined),
                            const SizedBox(width: 8),
                            Text(
                              "Metode Pembayaran",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          child: Text(
                            selectedPaymentMethod ?? "Pilih Method",
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          onTap: () async {
                            final selected = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PaymentMethodPage(),
                              ),
                            );
                            if (selected != null) {
                              setState(() {
                                selectedPaymentMethod = selected.toString();
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Price details
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        _buildPriceRow("Pesanan", price),
                        _buildPriceRow("Pengiriman", shipping),
                        const Divider(),
                        _buildPriceRow("Total Pembayaran", total, isBold: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Bottom total
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total \$${total.toStringAsFixed(2)}",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 20,
                            ),
                          ),
                          onPressed: () async {
                            if (selectedPaymentMethod == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Pilih metode pembayaran terlebih dahulu',
                                  ),
                                ),
                              );
                              return;
                            }
                            // Gopay PIN flow: navigate to gopay.dart
                            if (selectedPaymentMethod?.toLowerCase().contains(
                                  'gopay',
                                ) ??
                                false) {
                              final confirmed = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GopayPinPage(),
                                  settings: RouteSettings(arguments: total),
                                ),
                              );
                              if (confirmed != true)
                                return; // Only proceed if confirmed
                            }
                            // Hapus keranjang
                            try {
                              Provider.of<CartProvider>(
                                context,
                                listen: false,
                              ).clearCart();
                            } catch (_) {}
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Colors.green,
                                content: Text('Pesanan berhasil dibuat'),
                              ),
                            );
                            await Future.delayed(
                              const Duration(milliseconds: 800),
                            );
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    landing.LandingCheckoutPage(
                                      paymentMethod:
                                          selectedPaymentMethod ?? '-',
                                      total: total,
                                    ),
                              ),
                              (route) => false,
                            );
                          },
                          child: Text(
                            "Buat Pesanan",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPriceRow(String title, num value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            "\$${value.toStringAsFixed(2)}",
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
