// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_provider.dart';
import '../services/home_provider.dart';
import 'order_detail_page.dart';
import '../models/models.dart';

class OrderListPage extends StatelessWidget {
  const OrderListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Pesanan"),
      ),
      body: Consumer2<AuthProvider, HomeProvider>(
        builder: (context, auth, home, child) {
          if (auth.orders.isEmpty) {
            return Center(
              child: Text(
                "Anda belum memiliki riwayat pesanan.",
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.grey[600]),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: auth.orders.length,
            itemBuilder: (context, index) {
              final order = auth.orders[index];

              final DateTime date = DateTime.parse(order.createdAt);
              final String formattedDate =
                  DateFormat('d MMMM yyyy, HH:mm', 'id_ID').format(date);

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  title: Text(
                    "Pesanan #${order.id}",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formattedDate),
                      Text("Toko: ${order.storeName}"),
                      const SizedBox(height: 8),
                      Text(
                        home.getConvertedPrice(order.totalPrice),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderDetailPage(order: order),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
