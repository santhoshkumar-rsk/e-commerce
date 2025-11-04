import 'package:e_commerce/models/products_model.dart';
import 'package:get/get.dart';

class WishlistController extends GetxController {
  final RxList<Product> wishlist = <Product>[].obs;

  bool isInWishlist(Product p) => wishlist.any((e) => e.id == p.id);

  void toggleWishlist(Product p) {
    if (isInWishlist(p)) {
      wishlist.removeWhere((e) => e.id == p.id);
      Get.snackbar('Removed', '${p.title} removed from Wishlist');
    } else {
      wishlist.add(p);
      Get.snackbar('Added', '${p.title} added to Wishlist');
    }
  }
}
