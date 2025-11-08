import 'package:shopallymobile/features/saveditem/data/models/product_model.dart';

abstract class RemoteDataSource {
  Future<ProductPrice> getProductPrice(String productId);
}
