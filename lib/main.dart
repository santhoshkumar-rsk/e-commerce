import 'package:e_commerce/controllers/cart_controller.dart';
import 'package:e_commerce/controllers/wishlist_controller.dart';
import 'package:e_commerce/views/products_list_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(CartController(), permanent: true);
  Get.put(WishlistController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Commerce',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const ProductListPage(),
    );
  }
}
