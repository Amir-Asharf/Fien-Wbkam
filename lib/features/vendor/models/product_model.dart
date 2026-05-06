class ProductModel {
  int? id;
  String? name;
  String? description;
  num? price;
  int? categoryId;
  String? categoryName;
  int? shopId;
  String? shopName;
  String? shopLogoUrl;
  String? shopOwner;
  int? totalProducts;
  String? phoneNumber;
  String? wahtsappNumber;
  List<ProductImages>? productImages;

  // Discount fields from ProductOffer API
  num? discountPercentage;
  num? discountAmount;
  num? priceAfterDiscount;

  ProductModel({
    this.id,
    this.name,
    this.description,
    this.price,
    this.categoryId,
    this.categoryName,
    this.shopId,
    this.shopName,
    this.productImages,
    this.discountPercentage,
    this.discountAmount,
    this.priceAfterDiscount,
  });

  ProductModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
    categoryId = json['categoryId'];
    categoryName = json['categoryName'];
    shopId = json['shopId'];
    shopName = json['shopName'];
    shopLogoUrl = json['shopLogoUrl'];
    shopOwner = json['shopOwner'];
    totalProducts = json['totalProducts'];
    phoneNumber = json['phoneNumber'];
    wahtsappNumber = json['wahtsappNumber'];
    discountPercentage = json['discountPercentage'];
    discountAmount = json['discountAmount'];
    priceAfterDiscount = json['priceAfterDiscount'];
    if (json['productImages'] != null) {
      productImages = <ProductImages>[];
      json['productImages'].forEach((v) {
        productImages!.add(ProductImages.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['description'] = description;
    data['price'] = price;
    data['categoryId'] = categoryId;
    data['categoryName'] = categoryName;
    data['shopId'] = shopId;
    data['shopName'] = shopName;
    data['discountPercentage'] = discountPercentage;
    data['discountAmount'] = discountAmount;
    data['priceAfterDiscount'] = priceAfterDiscount;
    if (productImages != null) {
      data['productImages'] = productImages!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductImages {
  int? id;
  String? imageUrl;

  ProductImages({this.id, this.imageUrl});

  ProductImages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    imageUrl = json['imageUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['imageUrl'] = imageUrl;
    return data;
  }
}
