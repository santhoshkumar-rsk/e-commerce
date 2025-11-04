import 'package:e_commerce/models/products_model.dart';
import 'package:e_commerce/services/products_repo.dart';
import 'package:get/get.dart';

enum SortOrder { none, lowToHigh, highToLow }

class ProductController extends GetxController {
  final ProductsRepository _repo = ProductsRepository();

  final RxList<Product> allProducts = <Product>[].obs;
  final RxList<Product> shownProducts = <Product>[].obs;

  final RxList<String> categories = <String>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'All'.obs;
  final Rx<SortOrder> sortOrder = SortOrder.none.obs;

  final int pageSize = 10;
  int _currentPage = 0;
  final RxBool hasMore = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    try {
      isLoading.value = true;
      final prods = await _repo.getProducts();
      allProducts.assignAll(prods);

      final cats = await _repo.getCategories();
      categories.assignAll(['All', ...cats]);
      
      _currentPage = 0;
      hasMore.value = true;
      shownProducts.clear();
      _applyFiltersAndLoadPage(reset: true);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFiltersAndLoadPage({bool reset = false}) {
    if (reset) {
      _currentPage = 0;
      shownProducts.clear();
      hasMore.value = true;
    }
    
    List<Product> filtered = allProducts.toList();
    if (selectedCategory.value != 'All') {
      filtered = filtered.where((p) => p.category == selectedCategory.value).toList();
    }
    
    if (searchQuery.value.trim().isNotEmpty) {
      final q = searchQuery.value.trim().toLowerCase();
      filtered = filtered.where((p) => p.title.toLowerCase().contains(q)).toList();
    }
    
    if (sortOrder.value == SortOrder.lowToHigh) {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortOrder.value == SortOrder.highToLow) {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    }
    
    final start = _currentPage * pageSize;
    if (start >= filtered.length) {
      hasMore.value = false;
      return;
    }

    final end = ((_currentPage + 1) * pageSize).clamp(0, filtered.length);
    final pageItems = filtered.sublist(start, end);
    shownProducts.addAll(pageItems);

    _currentPage += 1;
    if (shownProducts.length >= filtered.length) {
      hasMore.value = false;
    }
  }

  void loadMore() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
  await Future.delayed(const Duration(milliseconds: 400)); 
    _applyFiltersAndLoadPage();
    isLoadingMore.value = false;
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;    
    _applyFiltersAndLoadPage(reset: true);
  }

  void onCategorySelected(String cat) {
    selectedCategory.value = cat;
    _applyFiltersAndLoadPage(reset: true);
  }

  void onSortSelected(SortOrder order) {
    sortOrder.value = order;
    _applyFiltersAndLoadPage(reset: true);
  }

  Future<void> refresh() async {
    await fetchInitialData();
  }
}