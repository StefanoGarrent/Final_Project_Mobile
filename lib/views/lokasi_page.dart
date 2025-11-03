import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/time_helper.dart';

class StoreLocation {
  final String name;
  final String address;
  final String timezoneId;
  final String assetPath;
  final double latitude;
  final double longitude;
  final Map<int, List<int>> storeHours;
  StoreLocation({
    required this.name,
    required this.address,
    required this.timezoneId,
    required this.assetPath,
    required this.latitude,
    required this.longitude,
    required this.storeHours,
  });
}

class LokasiPage extends StatefulWidget {
  const LokasiPage({super.key});
  @override
  State<LokasiPage> createState() => _LokasiPageState();
}

class _LokasiPageState extends State<LokasiPage> {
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

  Timer? _timer;
  late int _selectedStoreIndex;
  late StoreLocation _selectedStore;
  String _liveTime = '--:--:--';
  StoreStatus _storeStatus =
      StoreStatus(status: '...', message: 'Memuat status...', color: Colors.grey);

  @override
  void initState() {
    super.initState();
    _selectedStoreIndex = 0;
    _selectedStore = _allStores[_selectedStoreIndex];
    _updateClockAndStatus();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateClockAndStatus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateClockAndStatus() {
    final newTime =
        TimeHelper.getLiveTime(_selectedStore.timezoneId, 'HH:mm:ss');
    final newStatus =
        TimeHelper.getStoreStatus(_selectedStore.storeHours, _selectedStore.timezoneId);
    if (mounted) {
      setState(() {
        _liveTime = newTime;
        _storeStatus = newStatus;
      });
    }
  }

  void _onStoreChanged(int? newIndex) {
    if (newIndex == null) return;
    setState(() {
      _selectedStoreIndex = newIndex;
      _selectedStore = _allStores[newIndex];
      _updateClockAndStatus();
    });
  }

  Future<void> _launchStoreNavigation() async {
    try {
      final Uri url = Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=${_selectedStore.latitude},${_selectedStore.longitude}');
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Tidak bisa membuka $url';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal membuka peta: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Center(
                child: Text(
                  'Lokasi Toko',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Cabang Toko:',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _allStores.asMap().entries.map((entry) {
                    int index = entry.key;
                    StoreLocation store = entry.value;

                    return ChoiceChip(
                      label: Text(store.name),
                      selected: _selectedStoreIndex == index,
                      onSelected: (bool isSelected) {
                        if (isSelected) {
                          _onStoreChanged(index);
                        }
                      },
                      checkmarkColor: Colors.white,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    _selectedStore.assetPath,
                    fit: BoxFit.cover,
                    height: 200,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Jam Operasional Toko',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: _storeStatus.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _storeStatus.color)),
                  child: Column(
                    children: [
                      Text(
                        _liveTime,
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                            fontFamily: 'monospace'),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _storeStatus.status,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _storeStatus.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _storeStatus.message,
                        style:
                            TextStyle(fontSize: 14, color: Colors.grey[800]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Alamat Toko',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(_selectedStore.name),
                  subtitle: Text(_selectedStore.address),
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.navigation_outlined),
                    label: const Text('Mulai Navigasi'),
                    onPressed: _launchStoreNavigation,
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
