// ignore_for_file: unreachable_switch_default

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/product.dart';
import '../models/exchange_rate.dart';

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import 'package:intl/intl.dart';

enum Currency { USD, IDR, EUR, JPY }

class HomeProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<Product> get products => _filteredProducts;

  List<Product> get allProducts => _allProducts;

  ExchangeRate? _exchangeRate;
  ExchangeRate? get exchangeRate => _exchangeRate;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Currency _selectedCurrency = Currency.USD;
  Currency get selectedCurrency => _selectedCurrency;
  List<String> _availableCategories = [];
  List<String> get availableCategories => _availableCategories;
  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;
  String _searchQuery = '';
  String _currentLocationMessage = "Mencari lokasi...";
  String get currentLocationMessage => _currentLocationMessage;

  Future<void> initializeData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final responses = await Future.wait([
        _apiService.fetchProducts(),
        _apiService.fetchExchangeRates(),
      ]);

      _allProducts = responses[0] as List<Product>;
      _exchangeRate = responses[1] as ExchangeRate;

      _availableCategories =
          _allProducts.map((p) => p.category).toSet().toList();
      _availableCategories.sort();

      if (_availableCategories.contains('furniture')) {
        _selectedCategory = 'furniture';
      }
      _applyFilters();
    } catch (e) {
      print(e);
      _filteredProducts = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchUserLocation() async {
    _currentLocationMessage = "Mencari lokasi...";
    notifyListeners();
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _currentLocationMessage = "Layanan lokasi nonaktif.";
      notifyListeners();
      return;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _currentLocationMessage = "Izin lokasi ditolak.";
        notifyListeners();
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      _currentLocationMessage = "Izin lokasi ditolak permanen.";
      notifyListeners();
      return;
    }
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium);
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String city = place.subAdministrativeArea ?? place.locality ?? '';
        String country = place.country ?? '';
        String locationString;
        if (city.isNotEmpty && country.isNotEmpty) {
          locationString = "$city, $country";
        } else if (city.isNotEmpty) {
          locationString = city;
        } else {
          locationString = place.administrativeArea ?? 'Lokasi tidak dikenal';
        }
        _currentLocationMessage = "Anda berada di: $locationString";
      }
    } catch (e) {
      print("Error ambil lokasi: $e");
      _currentLocationMessage = "Gagal mengambil lokasi.";
    }
    notifyListeners();
  }

  void changeCurrency(Currency newCurrency) {
    _selectedCurrency = newCurrency;
    notifyListeners();
  }

  void filterBySearch(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void filterByCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void _applyFilters() {
    List<Product> tempProducts = _allProducts;
    if (_selectedCategory != null) {
      tempProducts = tempProducts
          .where((product) => product.category == _selectedCategory)
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      tempProducts = tempProducts
          .where((product) =>
              product.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              product.category
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }
    _filteredProducts = tempProducts;
    notifyListeners();
  }

  String getConvertedPrice(int priceInUsd) {
    if (_exchangeRate == null) {
      return NumberFormat.currency(
              locale: 'en_US', symbol: '\$', decimalDigits: 0)
          .format(priceInUsd);
    }
    double newPrice;
    NumberFormat formatter;
    switch (_selectedCurrency) {
      case Currency.IDR:
        newPrice = priceInUsd * _exchangeRate!.idr;
        formatter = NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        );
        break;
      case Currency.EUR:
        newPrice = priceInUsd * _exchangeRate!.eur;
        formatter = NumberFormat.currency(
          locale: 'de_DE',
          symbol: '€',
          decimalDigits: 2,
        );
        break;
      case Currency.JPY:
        newPrice = priceInUsd * _exchangeRate!.jpy;
        formatter = NumberFormat.currency(
          locale: 'ja_JP',
          symbol: '¥',
          decimalDigits: 0,
        );
        break;
      case Currency.USD:
      default:
        newPrice = priceInUsd.toDouble();
        formatter = NumberFormat.currency(
          locale: 'en_US',
          symbol: '\$',
          decimalDigits: 0,
        );
        break;
    }
    return formatter.format(newPrice);
  }
}
