import 'package:get/get.dart';
import 'package:stackfood_multivendor/api/api_client.dart';
import 'package:stackfood_multivendor/features/brand/domain/models/brand_model.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';

class BrandController extends GetxController implements GetxService {
  final ApiClient apiClient;

  BrandController({required this.apiClient});

  List<BrandModel>? _brandList;
  bool _isLoading = false;
  int? _brandPageSize;
  int _brandOffset = 1;
  String _type = 'all';
  bool _isSearching = false;
  int _brandIndex = 0;
  List<Product>? _brandProducts;

  List<BrandModel>? get brandList => _brandList;
  bool get isLoading => _isLoading;
  int? get brandPageSize => _brandPageSize;
  int get brandOffset => _brandOffset;
  String get type => _type;
  bool get isSearching => _isSearching;
  int get brandIndex => _brandIndex;
  List<Product>? get brandProducts => _brandProducts;

  Future<void> getBrandList(bool reload) async {
    if(reload) {
      _brandList = null;
      update();
    }
    if(_brandList == null) {
      _isLoading = true;
      Response response = await apiClient.getData(AppConstants.brandUri);
      if (response.statusCode == 200) {
        _brandList = [];
        if (response.body['status'] == 'success' && response.body['data'] != null) {
          response.body['data'].forEach((brand) => _brandList!.add(BrandModel.fromJson(brand)));
        }
        _isLoading = false;
      } else {
        _isLoading = false;
      }
      update();
    }
  }

  Future<void> getProductsByBrand(int brandId, int offset, bool reload) async {
    if(reload) {
      _brandOffset = 1;
      update();
    }
    _isLoading = true;
    Response response = await apiClient.getData('${AppConstants.productByBrandUri}/$brandId/products?offset=$offset&limit=10');
    if (response.statusCode == 200) {
      if (offset == 1) {
        if (response.body['products'] != null) {
          _brandPageSize = response.body['products'].length;
        }
      }
      _isLoading = false;
    } else {
      _isLoading = false;
    }
    update();
    return response.body;
  }

  /// Fetch brand products directly from the provided API endpoint
  Future<Response> getBrandProductsFromAPI(String brandId) async {
    _isLoading = true;
    update();
    
    // Using the specific endpoint from the API
    Response response = await apiClient.getData('/api/v1/brands/$brandId/products');
    
    print('API Response: Status Code: ${response.statusCode}');
    print('API Response: Body Structure: ${response.body.keys.toList()}');
    
    if (response.statusCode == 200) {
      try {
        _brandProducts = [];
        
        // Check for products in various possible locations in the response
        var productsData;
        
        if (response.body['products'] != null) {
          productsData = response.body['products'];
          print('Found products in response.body["products"]');
        } else if (response.body['data'] != null && response.body['data']['products'] != null) {
          productsData = response.body['data']['products'];
          print('Found products in response.body["data"]["products"]');
        } else if (response.body['data'] != null && response.body['data'] is List) {
          productsData = response.body['data'];
          print('Found products in response.body["data"] as list');
        } else if (response.body['data'] != null) {
          productsData = [response.body['data']]; // Single product as data
          print('Found single product in response.body["data"]');
        }
        
        if (productsData != null) {
          print('Products found in response: ${productsData.length}');
          if (productsData.isNotEmpty) {
            print('First product sample: ${productsData.first}');
          }
          
          // Process the products
          for (var productJson in productsData) {
            try {
              _brandProducts!.add(Product.fromJson(productJson));
              print('Successfully added product: ${productJson['id']} - ${productJson['name']}');
            } catch (e) {
              print('Error parsing product: $e');
              print('Product JSON causing error: $productJson');
              // Skip this product
            }
          }
          print('Total products parsed successfully: ${_brandProducts!.length}');
        } else {
          print('No products data found in any expected location in the response');
        }
      } catch (e) {
        print('Error parsing brand products response: $e');
        _brandProducts = [];
      }
    } else {
      _brandProducts = [];
    }
    
    _isLoading = false;
    update();
    
    return response;
  }

  void setBrandIndex(int index) {
    _brandIndex = index;
    update();
  }

  void setOffset(int offset) {
    _brandOffset = offset;
  }

  void showFoodBottomLoader() {
    _isLoading = true;
    update();
  }
} 