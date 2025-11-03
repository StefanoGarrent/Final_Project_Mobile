import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../services/auth_provider.dart';
import '../services/home_provider.dart';
import '../models/models.dart';
import '../services/notification_service.dart';

class ReviewPage extends StatefulWidget {
  final List<CartItem> itemsToReview;

  const ReviewPage({super.key, required this.itemsToReview});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final List<StoreLocation> _allStores = [
    StoreLocation(
        name: "Yogyakarta",
        address:
            "Pakuwon Mall Jogja, Jl. Ring Road Utara, Sleman, Yogyakarta 55283",
        timezoneId: "Asia/Jakarta",
        assetPath: "assets/peta_toko.png",
        latitude: -7.758537,
        longitude: 110.399159,
        storeHours: {
          0: [9, 17],
          1: [9, 17],
          2: [9, 17],
          3: [9, 17],
          4: [9, 17],
          5: [9, 15],
          6: []
        }),
    StoreLocation(
        name: "Bali",
        address: "Icon Mall Bali, Jl. Danau Tamblingan, Denpasar, Bali 80228",
        timezoneId: "Asia/Makassar",
        assetPath: "assets/peta_toko_bali.png",
        latitude: -8.707765,
        longitude: 115.259796,
        storeHours: {
          0: [9, 17],
          1: [9, 17],
          2: [9, 17],
          3: [9, 17],
          4: [9, 17],
          5: [9, 15],
          6: []
        }),
    StoreLocation(
        name: "Kendari",
        address:
            "Mall Mandonga, Jl. Jend. A. Yani, Kendari, Sulawesi Tenggara 93111",
        timezoneId: "Asia/Jayapura",
        assetPath: "assets/peta_toko_kendari.png",
        latitude: -3.988118,
        longitude: 122.511742,
        storeHours: {
          0: [9, 17],
          1: [9, 17],
          2: [9, 17],
          3: [9, 17],
          4: [9, 17],
          5: [9, 15],
          6: []
        }),
    StoreLocation(
        name: "London",
        address: "The Mall, St. James's, London SW1A 1AA, Britania Raya",
        timezoneId: "Europe/London",
        assetPath: "assets/peta_toko_london.png",
        latitude: 51.503932,
        longitude: -0.139967,
        storeHours: {
          0: [9, 17],
          1: [9, 17],
          2: [9, 17],
          3: [9, 17],
          4: [9, 17],
          5: [9, 15],
          6: []
        }),
  ];

  StoreLocation? _selectedStore;
  String _nearestStoreMessage = "Mencari toko terdekat...";
  bool _isLoading = false;

  Timer? _timer;
  int _countdownSeconds = 60;

  @override
  void initState() {
    super.initState();
    _findNearestStore();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds == 0) {
        timer.cancel();
        _onTimerFinished();
      } else {
        if (mounted) {
          setState(() {
            _countdownSeconds--;
          });
        }
      }
    });
  }

  void _onTimerFinished() {
    if (mounted) {
      NotificationService().showNotification("Waktu Habis",
          "Waktu checkout Anda telah habis. Barang dikembalikan ke keranjang.");
      Navigator.pop(context);
    }
  }

  Future<void> _findNearestStore() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _nearestStoreMessage = "Gagal: Layanan lokasi nonaktif.");
      return;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _nearestStoreMessage = "Gagal: Izin lokasi ditolak.");
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(
          () => _nearestStoreMessage = "Gagal: Izin lokasi ditolak permanen.");
      return;
    }

    try {
      Position userPosition = await Geolocator.getCurrentPosition();

      StoreLocation nearestStore = _allStores[0];
      double minDistance = double.maxFinite;

      for (final store in _allStores) {
        double distance = Geolocator.distanceBetween(
          userPosition.latitude,
          userPosition.longitude,
          store.latitude,
          store.longitude,
        );
        if (distance < minDistance) {
          minDistance = distance;
          nearestStore = store;
        }
      }

      setState(() {
        _selectedStore = nearestStore;
        _nearestStoreMessage = "Rekomendasi toko terdekat:";
      });
    } catch (e) {
      setState(() => _nearestStoreMessage = "Gagal menemukan lokasi terdekat.");
    }
  }

  void _performCheckout() async {
    if (_selectedStore == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Harap pilih lokasi toko pengambilan."),
            backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);
    _timer?.cancel();

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final result = await auth.checkout(widget.itemsToReview, _selectedStore!);

    if (result == "sukses") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Checkout berhasil! Pesanan Anda telah dibuat."),
            backgroundColor: Colors.green),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result), backgroundColor: Colors.red),
      );
      if (mounted) setState(() => _isLoading = false);
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = Provider.of<HomeProvider>(context, listen: false);

    int totalPrice = widget.itemsToReview
        .fold(0, (sum, item) => sum + (item.price * item.quantity));
    String formattedTotalPrice = home.getConvertedPrice(totalPrice);

    String timerText =
        "${(_countdownSeconds ~/ 60).toString().padLeft(2, '0')}:${(_countdownSeconds % 60).toString().padLeft(2, '0')}";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Review Pesanan"),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_outlined, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Text(
                  "Selesaikan dalam $timerText",
                  style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    (_selectedStore == null || _isLoading) ? null : _performCheckout,
                child: _isLoading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white))
                    : const Text("Checkout Sekarang"),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Barang Pesanan",
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Card(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.itemsToReview.length,
                itemBuilder: (context, index) {
                  final item = widget.itemsToReview[index];
                  return ListTile(
                    leading: Image.network(item.productImage,
                        width: 50, height: 50, fit: BoxFit.cover),
                    title: Text(item.productTitle,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text("Qty: ${item.quantity}"),
                    trailing: Text(
                      home.getConvertedPrice(item.price * item.quantity),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("TOTAL HARGA",
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    formattedTotalPrice,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            const Divider(),
            const SizedBox(height: 16),
            Text("Pilih Toko Pengambilan",
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text(_nearestStoreMessage,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),
            Column(
              children: _allStores.map((store) {
                return Card(
                  color: _selectedStore?.name == store.name
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                      : Theme.of(context).colorScheme.surface,
                  child: RadioListTile<StoreLocation>(
                    title: Text(store.name),
                    subtitle: Text(store.address,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    value: store,
                    groupValue: _selectedStore,
                    onChanged: (StoreLocation? value) {
                      setState(() {
                        _selectedStore = value;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
