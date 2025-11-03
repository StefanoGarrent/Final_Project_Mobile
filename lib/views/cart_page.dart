import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../services/home_provider.dart';
import '../models/models.dart'; 
import 'review_page.dart'; 

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  
  final Set<int> _selectedCartIds = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Saya'),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, auth, child) {
              if (auth.cartItems.isEmpty) return Container();
              
              bool areAllSelected = auth.cartItems.isNotEmpty &&
                                    auth.cartItems.length == _selectedCartIds.length;
              return TextButton(
                onPressed: () {
                  setState(() {
                    if (areAllSelected) {
                      _selectedCartIds.clear(); 
                    } else {
                      _selectedCartIds.addAll(auth.cartItems.map((item) => item.id!)); 
                    }
                  });
                },
                child: Text(areAllSelected ? "Hapus Semua" : "Pilih Semua", style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600))
              );
            },
          )
        ],
      ),
      body: Consumer2<AuthProvider, HomeProvider>(
        builder: (context, auth, home, child) {
          if (auth.cartItems.isEmpty) {
            return Center(
              child: Text("Keranjang Anda kosong.", style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[600])),
            );
          }

          
          int totalPrice = 0;
          final List<CartItem> itemsToCheckout = [];
          for (var item in auth.cartItems) {
            if (_selectedCartIds.contains(item.id)) {
              totalPrice += (item.price * item.quantity);
              itemsToCheckout.add(item);
            }
          }
          final String formattedTotalPrice = home.getConvertedPrice(totalPrice);

          return Column(
            children: [
              
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: auth.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = auth.cartItems[index];
                    return _buildCartItemCard(context, item, home, auth);
                  },
                ),
              ),

              
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5)),
                  ],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Total Pilihan", style: Theme.of(context).textTheme.bodySmall),
                          Text(
                            formattedTotalPrice,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    
                    ElevatedButton(
                      onPressed: (_selectedCartIds.isEmpty) 
                        ? null 
                        : () {
                            
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReviewPage(
                                  itemsToReview: itemsToCheckout,
                                ),
                              ),
                            );
                          },
                      child: Text("Review Pesanan (${_selectedCartIds.length})"),
                    ),
                    
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }

  
  Widget _buildCartItemCard(BuildContext context, CartItem item, HomeProvider home, AuthProvider auth) {
    final bool isSelected = _selectedCartIds.contains(item.id);
    final int stock = item.productStock;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            
            Checkbox(
              value: isSelected,
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    _selectedCartIds.add(item.id!);
                  } else {
                    _selectedCartIds.remove(item.id!);
                  }
                });
              },
            ),
            
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.productImage,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    home.getConvertedPrice(item.price), 
                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          
                          GestureDetector(
                            onTap: () => auth.updateCartQuantity(item.id!, item.quantity - 1, stock),
                            child: Icon(Icons.remove_circle_outline, color: item.quantity > 1 ? Colors.black87 : Colors.grey, size: 28),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text("${item.quantity}", style: Theme.of(context).textTheme.titleMedium),
                          ),
                          
                          GestureDetector(
                            onTap: () => auth.updateCartQuantity(item.id!, item.quantity + 1, stock),
                            child: Icon(Icons.add_circle_outline, color: item.quantity < stock ? Theme.of(context).colorScheme.primary : Colors.grey, size: 28),
                          ),
                        ],
                      ),
                      
                      GestureDetector(
                        onTap: () {
                          auth.removeCartItem(item.id!);
                          
                          setState(() {
                            _selectedCartIds.remove(item.id!);
                          });
                        },
                        child: Icon(Icons.delete_outline, color: Colors.red[700], size: 24),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}