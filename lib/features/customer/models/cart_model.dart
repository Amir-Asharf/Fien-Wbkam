class CartModel {
  String? id;
  List<Items>? items;
  num? totalPrice;

  CartModel({this.id, this.items, this.totalPrice});

  CartModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    totalPrice = json['totalPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    data['totalPrice'] = totalPrice;
    return data;
  }
}

class Items {
  int? id;
  String? name;
  num? price;
  int? quantity;
  String? category;
  String? imageUrl;
  num? totalPrice;

  Items(
      {this.id,
      this.name,
      this.price,
      this.quantity,
      this.category,
      this.imageUrl,
      this.totalPrice});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    quantity = json['quantity'];
    category = json['category'];
    imageUrl = json['imageUrl'];
    totalPrice = json['totalPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['price'] = price;
    data['quantity'] = quantity;
    data['category'] = category;
    data['imageUrl'] = imageUrl;
    data['totalPrice'] = totalPrice;
    return data;
  }
}
