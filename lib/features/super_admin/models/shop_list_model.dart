class ShopLisModel {
  int? shopId;
  String? shopName;
  List<ProductList>? productList;

  ShopLisModel({this.shopId, this.shopName, this.productList});

  ShopLisModel.fromJson(Map<String, dynamic> json) {
    shopId = json['shopId'];
    shopName = json['shopName'];
    if (json['products'] != null) {
      productList = <ProductList>[];
      json['products'].forEach((v) {
        productList!.add(ProductList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['shopId'] = shopId;
    data['shopName'] = shopName;
    if (productList != null) {
      data['products'] = productList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductList {
  int? id;
  String? name;

  ProductList({this.id, this.name});

  ProductList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}
