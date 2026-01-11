import 'package:get/get.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/features/saved_list/domain/services/saved_list_service_interface.dart';

class SavedListController extends GetxController implements GetxService {
  final SavedListServiceInterface savedListServiceInterface;

  SavedListController({required this.savedListServiceInterface});

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<Product> _favoriteItems = [];
  List<Product> get favoriteItems => _favoriteItems;

  List<Product> _frequentItems = [];
  List<Product> get frequentItems => _frequentItems;

  Future<void> getSavedItems() async {
    _isLoading = true;
    update();

    // Get favorite items
    Response favResponse = await savedListServiceInterface.getFavoriteItems();
    if (favResponse.statusCode == 200) {
      _favoriteItems.clear();
      List<dynamic> favList = favResponse.body['items'];
      for (var item in favList) {
        _favoriteItems.add(Product.fromJson(item));
      }
    }

    // Get frequently bought items
    Response freqResponse = await savedListServiceInterface.getFrequentItems();
    if (freqResponse.statusCode == 200) {
      _frequentItems.clear();
      List<dynamic> freqList = freqResponse.body['items'];
      for (var item in freqList) {
        _frequentItems.add(Product.fromJson(item));
      }
    }

    _isLoading = false;
    update();
  }

  Future<bool> toggleFavorite(Product product) async {
    Response response = await savedListServiceInterface.toggleFavorite(product.id ?? 0);
    
    if (response.statusCode == 200) {
      bool isAdded = response.body['is_added'];
      if (isAdded) {
        _favoriteItems.add(product);
      } else {
        _favoriteItems.removeWhere((item) => item.id == product.id);
      }
      update();
      return isAdded;
    }
    return false;
  }

  bool isFavorite(int productId) {
    return _favoriteItems.any((item) => item.id == productId);
  }
} 