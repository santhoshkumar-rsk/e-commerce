import 'package:e_commerce/models/products_model.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

class CartItem {
final Product product;
final RxInt quantity;
CartItem({required this.product, int initialQty = 1}) : quantity = initialQty.obs;
}