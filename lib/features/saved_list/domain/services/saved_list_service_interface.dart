import 'package:get/get.dart';

abstract class SavedListServiceInterface {
  Future<Response> getFavoriteItems();
  Future<Response> getFrequentItems();
  Future<Response> toggleFavorite(int productId);
} 