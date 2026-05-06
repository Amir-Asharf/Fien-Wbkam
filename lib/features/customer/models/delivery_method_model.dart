class DeliveryMethodModel {
  int? id;
  String? name;
  double? price;
  String? description;
  String? deliveryTime;

  DeliveryMethodModel(
      {this.id, this.name, this.price, this.description, this.deliveryTime});

  DeliveryMethodModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    description = json['description'];
    deliveryTime = json['deliveryTime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['price'] = price;
    data['description'] = description;
    data['deliveryTime'] = deliveryTime;
    return data;
  }
}
