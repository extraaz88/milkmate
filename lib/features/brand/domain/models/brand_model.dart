class BrandModel {
  int? id;
  String? name;
  String? image;
  String? description;
  String? status;
  String? slug;
  int? productCount;
  String? createdAt;
  String? updatedAt;
  String? imageFullUrl;

  BrandModel({
    this.id,
    this.name,
    this.image,
    this.description,
    this.status,
    this.slug,
    this.productCount,
    this.createdAt,
    this.updatedAt,
    this.imageFullUrl,
  });

  BrandModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    description = json['description'];
    status = json['status'].toString();
    slug = json['slug'];
    productCount = json['product_count'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageFullUrl = json['image_full_url'] ?? json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    data['description'] = description;
    data['status'] = status;
    data['slug'] = slug;
    data['product_count'] = productCount;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['image_full_url'] = imageFullUrl;
    return data;
  }
} 