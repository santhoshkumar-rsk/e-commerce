import 'package:e_commerce/models/cart_model.dart';
import 'package:e_commerce/models/products_model.dart';
import 'package:get/get.dart';

class CartController extends GetxController {
  final RxList<CartItem> cartItems = <CartItem>[].obs;

  void addToCart(Product product) {
    final index = cartItems.indexWhere((e) => e.product.id == product.id);
    if (index >= 0) {
      cartItems[index].quantity.value++;
    } else {
      cartItems.add(CartItem(product: product));
    }
    Get.snackbar(
      'Added to Cart',
      product.title,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void removeFromCart(Product product) {
    cartItems.removeWhere((e) => e.product.id == product.id);
  }

  void increaseQty(CartItem item) => item.quantity.value++;
  void decreaseQty(CartItem item) {
    if (item.quantity.value > 1) {
      item.quantity.value--;
    } else {
      cartItems.remove(item);
    }
  }

  bool isInCart(Product product) {
    return cartItems.any((item) => item.product.id == product.id);
  }

  double get totalPrice =>
      cartItems.fold(0, (sum, e) => sum + e.product.price * e.quantity.value);
}
