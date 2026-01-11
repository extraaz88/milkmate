import 'package:get/get.dart';
import 'package:stackfood_multivendor/api/api_client.dart';
import 'package:stackfood_multivendor/features/saved_list/domain/services/saved_list_service_interface.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';

class SavedListService implements SavedListServiceInterface {
  final ApiClient apiClient;

  SavedListService({required this.apiClient});

  @override
  Future<Response> getFavoriteItems() async {
    return await apiClient.getData(AppConstants.FAVORITE_ITEMS_URI);
  }

  @override
  Future<Response> getFrequentItems() async {
    return await apiClient.getData(AppConstants.FREQUENT_ITEMS_URI);
  }

  @override
  Future<Response> toggleFavorite(int productId) async {
    return await apiClient.postData(
      AppConstants.TOGGLE_FAVORITE_URI, 
      {'product_id': productId},
    );
  }
} 