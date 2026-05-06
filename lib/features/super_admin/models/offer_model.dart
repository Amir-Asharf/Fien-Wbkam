class OfferModel {
  int? id;
  String? description;
  String? imageUrl;
  num? discountPercentage;
  num? discountAmount;
  num? priceAfterDiscount;
  String? startDate;
  String? endDate;
  int? productId;
  String? productName;
  bool? isActive;

  OfferModel(
      {this.id,
      this.description,
      this.imageUrl,
      this.discountPercentage,
      this.discountAmount,
      this.startDate,
      this.endDate,
      this.productId,
      this.productName,
      this.isActive});

  OfferModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    priceAfterDiscount = json['priceAfterDiscount'];
    imageUrl = json['imageUrl'];
    discountPercentage = json['discountPercentage'];
    discountAmount = json['discountAmount'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    productId = json['productId'];
    productName = json['productName'];
    isActive = json['isActive'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['description'] = description;
    data['imageUrl'] = imageUrl;
    data['discountPercentage'] = discountPercentage;
    data['discountAmount'] = discountAmount;
    data['startDate'] = startDate;
    data['endDate'] = endDate;
    data['productId'] = productId;
    data['productName'] = productName;
    data['isActive'] = isActive;
    return data;
  }
}
