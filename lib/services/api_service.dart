import 'package:dio/dio.dart';
import '../models/product.dart';
import '../models/exchange_rate.dart';

class ApiService {
  final Dio _dio = Dio();
  
  final String _productApiUrl = "https://dummyjson.com/products";
  final String _exchangeRateApiUrl = "https://v6.exchangerate-api.com/v6/7aa0214267eedcc0a061e908/latest/USD"; 

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _dio.get(_productApiUrl);
      final List<dynamic> productList = response.data['products'];
      return productList.map((json) => Product.fromJson(json)).toList();

    } on DioException catch (e) { 
      print('--- DIO ERROR (fetchProducts) ---');
      print('Pesan Error: ${e.message}');
      if (e.response != null) {
        print('Data Response Error: ${e.response?.data}');
        print('Status Code: ${e.response?.statusCode}');
      } else {
        
        print('Error: Request setup error, timeout, atau masalah koneksi.');
      }
      print('--- END DIO ERROR ---');
      throw Exception('Failed to load products (DioError)');
      
    } catch (e) {
      
      print('--- GENERAL ERROR (fetchProducts) ---');
      print('Error: $e');
      print('--- END GENERAL ERROR ---');
      throw Exception('Failed to load products (General Error)');
    }
  }

  
  Future<ExchangeRate> fetchExchangeRates() async {
    try {
      final response = await _dio.get(_exchangeRateApiUrl);
      return ExchangeRate.fromJson(response.data);
      
    } on DioException catch (e) { 
      print('--- DIO ERROR (fetchExchangeRates) ---');
      print('Pesan Error: ${e.message}');
      print('--- END DIO ERROR ---');
      throw Exception('Failed to load exchange rates');

    } catch (e) {
       print('--- GENERAL ERROR (fetchExchangeRates) ---');
      print('Error: $e');
      print('--- END GENERAL ERROR ---');
      throw Exception('Failed to load exchange rates');
    }
  }
}