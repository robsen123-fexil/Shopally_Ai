import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopallymobile/notification/repository/alert_repository.dart';
import 'package:shopallymobile/notification/datasource/remote/fcm_handler.dart';
import 'package:shopallymobile/notification/local/local_notification.dart';
import 'package:shopallymobile/features/saveditem/presentation/widgets/productlist/product_info.dart' as list_info;
import 'package:shopallymobile/features/saveditem/presentation/widgets/savedpagewidget/singel_product_info.dart' as single_info;
import 'package:shopallymobile/features/auth_feature/data/datasource/localdatasource.dart';

class PriceAlert extends StatefulWidget {
  const PriceAlert({super.key});

  @override
  State<PriceAlert> createState() => _PriceAlertState();
}

class _PriceAlertState extends State<PriceAlert> {
  bool _isAlertOn = false;
  final AlertsRepository _repo = AlertsRepository();

  Future<void> _handleToggle(bool value) async {
    setState(() {
      _isAlertOn = value;
    });

    if (!value) {
      // Per request: skip delete path for now.
      return;
    }

    try {
      // 0) Ensure notifications are enabled for cached user
      final prefs = await SharedPreferences.getInstance();
      final local = LocalDataSourceImpl(prefs);
      final cached = await local.getCachedUser();
      final notificationsOn = cached?.notifications ?? false;
      if (!notificationsOn) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notifications are OFF. Please enable notifications first.'),
          ),
        );
        setState(() {
          _isAlertOn = false;
        });
        return;
      }

      // 1) Determine product context without changing parent widgets
      String? productId;
      String? productTitle;

      final listAncestor = context.findAncestorWidgetOfExactType<list_info.ProductInfo>();
      if (listAncestor != null) {
        productId = listAncestor.id;
        productTitle = listAncestor.title;
      }

      final singleAncestor = context.findAncestorWidgetOfExactType<single_info.SingleProductInfo>();
      if (productId == null && singleAncestor != null) {
        productId = singleAncestor.id;
        productTitle = singleAncestor.title;
      }

      if (productId == null || productTitle == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to determine product for alert')),
        );
        return;
      }

      // 2) Get FCM token as deviceId
      final deviceId = await FcmHandler.getToken();
      if (deviceId == null || deviceId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notifications token not available')),
        );
        return;
      }

      // 3) Fetch current product price (USD) via repository
      final currentPrice = await _repo.getProductPriceUsd(productId);

      // 4) Create the alert
      final alertId = await _repo.createAlert(
        deviceId: deviceId,
        productId: productId,
        productTitle: productTitle,
        currentPrice: currentPrice,
      );

      // 5) Local confirmation 
      await LocalNotifications.show(
        title: 'Price alert created',
        body: 'We will notify you for "$productTitle". (Alert ID: $alertId)',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create alert: $e')),
      );
      setState(() {
        _isAlertOn = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40, // Constrain the width
      height: 24, // Constrain the height
      child: Transform.scale(
        scale: 0.5, // Adjusted scale for better fit
        alignment: Alignment.center,
        child: Switch(
          value: _isAlertOn,
          onChanged: (value) => _handleToggle(value),
          activeTrackColor: Colors.green,
          activeColor: Colors.white,
        ),
      ),
    );
  }
}