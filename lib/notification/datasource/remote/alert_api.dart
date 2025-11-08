import 'dart:convert';
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;
import 'package:shopallymobile/notification/datasource/remote/fcm_handler.dart';

class AlertsApi {
  static const String baseUrl = "https://g6-shopally-3.onrender.com/api/v1";

  static Future<Map<String, String>> _buildHeaders() async {
    final lang = ui.PlatformDispatcher.instance.locale.languageCode;
    final deviceId = await FcmHandler.getToken() ?? '';
    return <String, String>{
      "Content-Type": "application/json",
      "Accept-Language": lang.isNotEmpty ? lang : 'en',
      "X-Device-ID": deviceId,
    };
  }

  // Get current product price (USD) by product ID
  static Future<double> getProductPriceUsd(String productId) async {
    final url = Uri.parse("$baseUrl/product/$productId/price");
    final response = await http.get(url, headers: await _buildHeaders());

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>?;
      final price = data != null ? data['updated_price_usd'] : null;
      if (price is num) {
        return price.toDouble();
      }
      throw Exception("Malformed getProductPriceUsd response: missing updated_price_usd");
    } else if (response.statusCode == 404) {
      throw Exception("Product not found");
    } else {
      throw Exception("Failed to fetch product price: ${response.body}");
    }
  }

  // Create alert
  static Future<String> createAlert({
    required String deviceId,
    required String productId,
    required String productTitle,
    required double currentPrice,
  }) async {
    final url = Uri.parse("$baseUrl/alerts");
    final body = jsonEncode({
      "deviceId": deviceId,
      "productId": productId,
      "productTitle": productTitle,
      "currentPrice": currentPrice,
    });

    final response = await http.post(
      url,
      headers: await _buildHeaders(),
      body: body,
    );

    if (response.statusCode == 201) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>?;
      final alertId = data != null ? data['alertId'] as String? : null;
      if (alertId == null || alertId.isEmpty) {
        throw Exception("Malformed createAlert response: missing alertId");
      }
      return alertId;
    } else {
      throw Exception("Failed to create alert: ${response.body}");
    }
  }

  // Delete alert
  static Future<void> deleteAlert(String alertId) async {
    final url = Uri.parse("$baseUrl/alerts/$alertId");

    final response = await http.delete(url, headers: await _buildHeaders());

    if (response.statusCode != 200) {
      throw Exception("Failed to delete alert: ${response.body}");
    }
  }
}
