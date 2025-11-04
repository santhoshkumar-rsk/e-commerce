import 'package:e_commerce/controllers/products_controller.dart';
import 'package:e_commerce/models/products_model.dart';
import 'package:e_commerce/views/cart_page.dart';
import 'package:e_commerce/views/products_view_page.dart';
import 'package:e_commerce/views/wishlist_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final ProductController controller = Get.put(ProductController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        controller.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () => Get.to(() => const CartPage()),
            ),
            Padding(
              padding: const EdgeInsets.only(left:8.0),
              child: IconButton(
                icon: const Icon(Icons.favorite),
                onPressed: () => Get.to(() => const WishlistPage()),
              ),
            ),
          ],
          title: Obx(
            () => Text(
              'Products (${controller.shownProducts.length})',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(100),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                spacing: 14,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCategoryDropdown(),
                      const SizedBox(width: 8),
                      _buildSortMenu(),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildSearchField()),
                      const SizedBox(width: 8),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.shownProducts.isEmpty) {
            return RefreshIndicator(
              onRefresh: controller.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(child: Text('No products found')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.refresh,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      if (index < controller.shownProducts.length) {
                        final p = controller.shownProducts[index];
                        return _buildProductCard(p);
                      }
                      return const SizedBox.shrink();
                    }, childCount: controller.shownProducts.length),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.65,
                        ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Obx(
                    () => controller.isLoadingMore.value
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Obx(
                    () => !controller.hasMore.value
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: Text('No more products')),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      onChanged: (v) => controller.onSearchChanged(v),
      decoration: InputDecoration(
        hintText: 'Search products',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Obx(() {
      return Container(
        height: 40,
        padding: EdgeInsets.only(left: 5, right: 5, top: 0, bottom: 0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButton<String>(
          underline: SizedBox(),
          value: controller.selectedCategory.value,
          items: controller.categories
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (v) {
            if (v != null) controller.onCategorySelected(v);
          },
        ),
      );
    });
  }

  Widget _buildSortMenu() {
    return PopupMenuButton<SortOrder>(
      onSelected: (o) => controller.onSortSelected(o),
      itemBuilder: (context) => [
        const PopupMenuItem(value: SortOrder.none, child: Text('Sort: None')),
        const PopupMenuItem(
          value: SortOrder.lowToHigh,
          child: Text('Price: Low to High'),
        ),
        const PopupMenuItem(
          value: SortOrder.highToLow,
          child: Text('Price: High to Low'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.sort),
            const SizedBox(width: 6),
            Obx(() {
              final o = controller.sortOrder.value;
              String text = 'Sort';
              if (o == SortOrder.lowToHigh) text = 'Low→High';
              if (o == SortOrder.highToLow) text = 'High→Low';
              return Text(text);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product p) {
    return GestureDetector(
      onTap: () {
        Get.to(() => ProductDetailsPage(product: p));
      },
      child: Card(
        elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: p.image,
                    fit: BoxFit.contain,
                    placeholder: (c, s) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (c, s, e) => const Icon(Icons.error),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                p.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '\₹ ${p.price.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14, color: Colors.green),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
