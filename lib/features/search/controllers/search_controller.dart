import 'dart:convert';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/common/models/restaurant_model.dart';
import 'package:stackfood_multivendor/features/search/domain/models/search_result_model.dart';
import 'package:stackfood_multivendor/features/search/domain/models/search_suggestion_model.dart';
import 'package:stackfood_multivendor/features/search/domain/services/search_service_interface.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/brand/domain/models/brand_model.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchController extends GetxController implements GetxService {
  final SearchServiceInterface searchServiceInterface;

  SearchController({required this.searchServiceInterface});

  List<Product>? _searchProductList;
  List<Product>? get searchProductList => _searchProductList;

  List<Product>? _allProductList;
  List<Product>? get allProductList => _allProductList;

  List<Product>? _suggestedFoodList;
  List<Product>? get suggestedFoodList => _suggestedFoodList;

  SearchSuggestionModel? _searchSuggestionModel;
  SearchSuggestionModel? get searchSuggestionModel => _searchSuggestionModel;

  List<Restaurant>? _searchRestList;
  List<Restaurant>? get searchRestList => _searchRestList;

  List<Restaurant>? _allRestList;

  String _searchText = '';
  String get searchText => _searchText;

  String _restResultText = '';
  String _prodResultText = '';

  double _lowerValue = 0;
  double get lowerValue => _lowerValue;

  double _upperValue = 0;
  double get upperValue => _upperValue;

  List<String> _historyList = [];
  List<String> get historyList => _historyList;

  bool _isSearchMode = true;
  bool get isSearchMode => _isSearchMode;

  final List<String> _sortList = ['ascending'.tr, 'descending'.tr];
  List<String> get sortList => _sortList;

  final List<String> _priceSortList = ['low_to_high'.tr, 'high_to_low'.tr];
  List<String> get priceSortList => _priceSortList;

  int _sortIndex = -1;
  int get sortIndex => _sortIndex;

  int _priceSortIndex = -1;
  int get priceSortIndex => _priceSortIndex;

  int _restaurantSortIndex = -1;
  int get restaurantSortIndex => _restaurantSortIndex;

  int _restaurantPriceSortIndex = -1;
  int get restaurantPriceSortIndex => _restaurantPriceSortIndex;

  String _rating = '';
  String get rating => _rating;

  String _sortBy = '';
  String get sortBy => _sortBy;

  int _restaurantRating = -1;
  int get restaurantRating => _restaurantRating;

  bool _isRestaurant = false;
  bool get isRestaurant => _isRestaurant;

  bool _isAvailableFoods = false;
  bool get isAvailableFoods => _isAvailableFoods;

  bool _isAvailableRestaurant = false;
  bool get isAvailableRestaurant => _isAvailableRestaurant;

  bool _isDiscountedFoods = false;
  bool get isDiscountedFoods => _isDiscountedFoods;

  bool _isDiscountedRestaurant = false;
  bool get isDiscountedRestaurant => _isDiscountedRestaurant;

  bool _veg = false;
  bool get veg => _veg;

  bool _restaurantVeg = false;
  bool get restaurantVeg => _restaurantVeg;

  bool _nonVeg = false;
  bool get nonVeg => _nonVeg;

  bool _restaurantNonVeg = false;
  bool get restaurantNonVeg => _restaurantNonVeg;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  List<Object>? _searchResult;
  List<Object>? get searchResult => _searchResult;

  List<bool> _searchIsRestaurant = [];
  List<bool> get searchIsRestaurant => _searchIsRestaurant;

  void setRating(String rating) {
    _rating = rating;
    update();
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    update();
  }

  void toggleVeg() {
    _veg = !_veg;
    update();
  }

  void toggleResVeg() {
    _restaurantVeg = !_restaurantVeg;
    update();
  }

  void toggleNonVeg() {
    _nonVeg = !_nonVeg;
    update();
  }

  void toggleResNonVeg() {
    _restaurantNonVeg = !_restaurantNonVeg;
    update();
  }

  void toggleAvailableFoods() {
    _isAvailableFoods = !_isAvailableFoods;
    update();
  }

  void toggleAvailableRestaurant() {
    _isAvailableRestaurant = !_isAvailableRestaurant;
    update();
  }

  void toggleDiscountedFoods() {
    _isDiscountedFoods = !_isDiscountedFoods;
    update();
  }

  void toggleDiscountedRestaurant() {
    _isDiscountedRestaurant = !_isDiscountedRestaurant;
    update();
  }

  void setRestaurant(bool isRestaurant) {
    _isRestaurant = isRestaurant;
    update();
  }

  void setSearchMode(bool isSearchMode, {bool canUpdate = true}) {
    _isSearchMode = isSearchMode;
    if(isSearchMode) {
      _searchText = '';
      _prodResultText = '';
      _restResultText = '';
      _allRestList = null;
      _allProductList = null;
      _searchProductList = null;
      _searchRestList = null;
      _sortIndex = -1;
      _priceSortIndex = -1;
      _restaurantSortIndex = -1;
      _restaurantPriceSortIndex = -1;
      _isDiscountedFoods = false;
      _isDiscountedRestaurant = false;
      _isAvailableFoods = false;
      _isAvailableRestaurant = false;
      _veg = false;
      _restaurantVeg = false;
      _nonVeg = false;
      _restaurantNonVeg = false;
      _rating = '';
      _sortBy = '';
      _restaurantRating = -1;
      _upperValue = 0;
      _lowerValue = 0;
    }
    if (_isRestaurant){
      _isRestaurant = !_isRestaurant;
    }
    if(canUpdate) {
      update();
    }
  }

  void setLowerAndUpperValue(double lower, double upper) {
    _lowerValue = lower;
    _upperValue = upper;
    update();
  }

  void sortFoodSearchList() {
    _searchProductList = searchServiceInterface.sortFoodSearchList(_allProductList, _upperValue, _lowerValue, int.tryParse(_rating) ?? -1, _veg, _nonVeg, _isAvailableFoods, _isDiscountedFoods, _sortIndex, _priceSortIndex);
    update();
  }

  void sortRestSearchList() {
    _searchRestList = searchServiceInterface.sortRestaurantSearchList(_allRestList, _restaurantRating, _restaurantVeg, _restaurantNonVeg, _isAvailableRestaurant, _isDiscountedRestaurant, _restaurantSortIndex, _restaurantPriceSortIndex);
    update();
  }

  void setSearchText(String text) {
    _searchText = text;
    update();
  }

  void getSuggestedFoods() async {
    _suggestedFoodList = null;
    _suggestedFoodList = await searchServiceInterface.getSuggestedFoods();
    update();
  }

  Future<List<String>> getSearchSuggestions(String searchText) async {
    List<String> foods = <String>[];
    _searchSuggestionModel = await searchServiceInterface.getSearchSuggestions(searchText);
    if(_searchSuggestionModel != null) {
      for (var food in _searchSuggestionModel!.foods!) {
        foods.add(food.name!);
      }
      for (var restaurant in _searchSuggestionModel!.restaurants!) {
        foods.add(restaurant.name!);
      }
    }
    return foods;
  }

  Future<void> searchData(String query) async {
    if (query.isNotEmpty) {
      _searchText = query;
      _isSearching = true;
      _searchResult = [];
      _searchIsRestaurant = [];
      update();

      Response response = await searchServiceInterface.getSearchData(query, '', _rating, _sortBy);
      if (response.statusCode == 200) {
        if (query.isNotEmpty) {
          // Add restaurants to search results
          if (SearchResultModel.fromJson(response.body).restaurants != null) {
            for (var restaurant in SearchResultModel.fromJson(response.body).restaurants!) {
              _searchResult!.add(restaurant);
              _searchIsRestaurant.add(true);
            }
          }
          
          // Add foods to search results
          if (SearchResultModel.fromJson(response.body).foods != null) {
            for (var food in SearchResultModel.fromJson(response.body).foods!) {
              _searchResult!.add(food);
              _searchIsRestaurant.add(false);
            }
          }
          
          // Save search history
          if(_searchResult!.isNotEmpty) {
            saveSearchHistory(query);
          }
        }
      } else {
        print('Search API error: ${response.statusCode} - ${response.body}');
      }
      _isSearching = false;
      update();
    }
  }

  // New function to search by barcode
  Future<void> searchByBarcode(String barcode) async {
    if (barcode.isNotEmpty) {
      _searchText = barcode;
      _isSearching = true;
      update();

      Response response = await searchServiceInterface.getSearchData(barcode, '', _rating, _sortBy);
      if (response.statusCode == 200) {
        _searchResult = [];
        _searchIsRestaurant = [];
        
        // Add all products
        if (SearchResultModel.fromJson(response.body).foods != null) {
          // First check if there's an exact barcode match
          bool foundExactMatch = false;
          for (var food in SearchResultModel.fromJson(response.body).foods!) {
            if (food.barcode != null && food.barcode == barcode) {
              _searchResult!.add(food);
              _searchIsRestaurant.add(false);
              foundExactMatch = true;
            }
          }
          
          // If no exact match, add all search results
          if (!foundExactMatch) {
            for (var food in SearchResultModel.fromJson(response.body).foods!) {
              _searchResult!.add(food);
              _searchIsRestaurant.add(false);
            }
            
            // Add restaurants to search results
            if (SearchResultModel.fromJson(response.body).restaurants != null) {
              for (var restaurant in SearchResultModel.fromJson(response.body).restaurants!) {
                _searchResult!.add(restaurant);
                _searchIsRestaurant.add(true);
              }
            }
          }
          
          // Save search history
          if(_searchResult!.isNotEmpty) {
            saveSearchHistory(barcode);
          }
        }
      }
      _isSearching = false;
      update();
    }
  }

  void getHistoryList() {
    _searchText = '';
    _historyList = [];
    _allProductList = [];
    _searchProductList = [];
    _allRestList = [];
    _searchRestList = [];
    _historyList.addAll(searchServiceInterface.getSearchHistory());
  }

  void removeHistory(int index) {
    _historyList.removeAt(index);
    searchServiceInterface.saveSearchHistory(_historyList);
    update();
  }

  void clearSearchAddress() async {
    searchServiceInterface.clearSearchHistory();
    _historyList = [];
    update();
  }

  void resetFilter() {
    _rating = '';
    _sortBy = '';
    _upperValue = 0;
    _lowerValue = 0;
    _isAvailableFoods = false;
    _isDiscountedFoods = false;
    _veg = false;
    _nonVeg = false;
    _sortIndex = -1;
    _priceSortIndex = -1;
    update();
  }

  void resetRestaurantFilter() {
    _restaurantRating = -1;
    _isAvailableRestaurant = false;
    _isDiscountedRestaurant = false;
    _restaurantVeg = false;
    _restaurantNonVeg = false;
    _restaurantSortIndex = -1;
    _restaurantPriceSortIndex = -1;
    update();
  }

  void saveSearchHistory(String query) {
    if (!_historyList.contains(query)) {
      _historyList.insert(0, query);
    }
    searchServiceInterface.saveSearchHistory(_historyList);
  }

  void setRestaurantRating(int rating) {
    _restaurantRating = rating;
    update();
  }

  void setSortIndex(int index) {
    _sortIndex = index;
    update();
  }

  void setPriceSortIndex(int index) {
    _priceSortIndex = index;
    update();
  }

  void setRestSortIndex(int index) {
    _restaurantSortIndex = index;
    update();
  }

  void setRestPriceSortIndex(int index) {
    _restaurantPriceSortIndex = index;
    update();
  }

  // For search history
  void addSearchHistory(String searchText) {
    _historyList.insert(0, searchText);
    saveLocalSearchHistory(_historyList);
    update();
  }

  void saveLocalSearchHistory(List<String> searchHistory) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setStringList('search_history', searchHistory);
    } catch (e) {
      print('Error saving search history: $e');
    }
  }

  void loadSearchHistory() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      _historyList = prefs.getStringList('search_history') ?? [];
      update();
    } catch (e) {
      print('Error loading search history: $e');
    }
  }

  void removeHistoryItem({String? searchText, bool isAll = false}) {
    if(isAll) {
      _historyList = [];
    } else {
      _historyList.remove(searchText);
    }
    saveLocalSearchHistory(_historyList);
    update();
  }
}