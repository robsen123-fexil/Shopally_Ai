abstract class AlertEvent{}
class CreateAlertEvent extends AlertEvent{
  final String deviceId;
  final String productId;
  final String productTitle;
  final double currentPrice;

  CreateAlertEvent({
    required this.deviceId,
    required this.productId,
    required this.productTitle,
    required this.currentPrice,
  });
}

class DeleteAlertEvent extends AlertEvent{
  final String alertId;

  DeleteAlertEvent({
    required this.alertId,
  });
}
