class ShopModel {
  int? id;
  String? name;
  String? description;
  String? phoneNumber;
  String? whatsappNumber;
  String? status;
  String? logoUrl;
  String? ownerId;
  String? ownerName;
  String? mainCategoryName;
  String? facebookUrl;
  int? totalProducts;
  int? visitCount;
  List<SubCategories>? categories;

  ShopModel(
      {this.id,
      this.name,
      this.description,
      this.phoneNumber,
      this.whatsappNumber,
      this.status,
      this.facebookUrl,
      this.logoUrl,
      this.ownerId,
      this.ownerName,
      this.totalProducts,
      this.visitCount,
      this.mainCategoryName,
      this.categories});

  ShopModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    visitCount = json['visitCount'];
    totalProducts = json['totalProducts'];
    facebookUrl = json['facebookUrl'];
    description = json['description'];
    phoneNumber = json['phoneNumber'];
    mainCategoryName = json['mainCategoryName'];
    whatsappNumber = json['whatsappNumber'];
    status = json['status'];
    logoUrl = json['logoUrl'];
    ownerId = json['ownerId'];
    ownerName = json['ownerName'];
    if (json['subCategories'] != null) {
      categories = <SubCategories>[];
      json['subCategories'].forEach((v) {
        categories!.add(SubCategories.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['description'] = description;
    data['phoneNumber'] = phoneNumber;
    data['whatsappNumber'] = whatsappNumber;
    data['status'] = status;
    data['logoUrl'] = logoUrl;
    data['ownerId'] = ownerId;
    data['ownerName'] = ownerName;
   
    return data;
  }
}

class Categories {
  int? categoryId;
  String? categoryName;
  List<Products>? products;

  Categories({this.categoryId, this.categoryName, this.products});

  Categories.fromJson(Map<String, dynamic> json) {
    categoryId = json['categoryId'];
    categoryName = json['categoryName'];
    if (json['products'] != null) {
      products = <Products>[];
      json['products'].forEach((v) {
        products!.add(Products.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['categoryId'] = categoryId;
    data['categoryName'] = categoryName;
    if (products != null) {
      data['products'] = products!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Products {
  int? id;
  String? name;
  String? description;
  double? price;
  List<ProductImages>? productImages;

  Products(
      {this.id, this.name, this.description, this.price, this.productImages});

  Products.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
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
    if (productImages != null) {
      data['productImages'] =
          productImages!.map((v) => v.toJson()).toList();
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

class SubCategories {
  int? id;
  String? name;
  List<Products>? products;

  SubCategories({this.id, this.name, this.products});

  SubCategories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['products'] != null) {
      products = <Products>[];
      json['products'].forEach((v) {
        products!.add(Products.fromJson(v));
      });
    }
  }


}