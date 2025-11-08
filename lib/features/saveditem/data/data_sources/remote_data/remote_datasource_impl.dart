import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shopallymobile/features/saveditem/data/data_sources/remote_data/remote_data_source.dart';
import 'package:shopallymobile/features/saveditem/data/models/product_model.dart';

class RemoteDataSourceImpl implements RemoteDataSource {


  @override
  Future<ProductPrice> getProductPrice(String productId) async {
    // 1. Check connectivity
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      throw Exception('No internet connection');
    }
   
    // 2. Build the URL
    final url = Uri.parse('https://g6-shopally-3.onrender.com/api/v1/product/$productId/price');

    // 3. Make the GET request
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return ProductPrice.fromJson(jsonData);
    } else if (response.statusCode == 404) {
      throw Exception('Product not found');
    } else {
      throw Exception(
        'Failed to load product price.',
      );
    }
  }
}
