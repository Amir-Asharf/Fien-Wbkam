class OrderModel {
  int? id;
  String? buyerEmail;
  num? subTotal;
  num? total;
  String? orderDate;
  ShippingAddress? shippingAddress;
  DeliveryMethod? deliveryMethod;
  String? deliveryMethodName; // For when API returns deliveryMethod as String
  List<OrderItems>? orderItems;
  int? status;
  String? statusString; // For when API returns status as String

  OrderModel(
      {this.id,
      this.buyerEmail,
      this.subTotal,
      this.total,
      this.orderDate,
      this.shippingAddress,
      this.deliveryMethod,
      this.deliveryMethodName,
      this.orderItems,
      this.status,
      this.statusString});

  OrderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    buyerEmail = json['buyerEmail'];
    subTotal = json['subTotal'];
    total = json['total'];
    orderDate = json['orderDate'];
    shippingAddress = json['shippingAddress'] != null
        ? ShippingAddress.fromJson(json['shippingAddress'])
        : null;

    // Handle deliveryMethod - can be String or Map
    if (json['deliveryMethod'] != null) {
      if (json['deliveryMethod'] is String) {
        deliveryMethodName = json['deliveryMethod'];
        deliveryMethod = DeliveryMethod(name: json['deliveryMethod']);
      } else if (json['deliveryMethod'] is Map<String, dynamic>) {
        deliveryMethod = DeliveryMethod.fromJson(json['deliveryMethod']);
        deliveryMethodName = deliveryMethod?.name;
      }
    }

    if (json['orderItems'] != null) {
      orderItems = <OrderItems>[];
      json['orderItems'].forEach((v) {
        orderItems!.add(OrderItems.fromJson(v));
      });
    }

    // Handle status - can be int or String
    if (json['status'] != null) {
      if (json['status'] is int) {
        status = json['status'];
        statusString = _getStatusString(json['status']);
      } else if (json['status'] is String) {
        statusString = json['status'];
        status = _getStatusInt(json['status']);
      }
    }
  }

  // Helper to convert status int to string
  static String _getStatusString(int status) {
    switch (status) {
      case 0:
        return 'Pending';
      case 1:
        return 'Accepted';
      case 2:
        return 'Rejected';
      case 3:
        return 'Received';
      default:
        return 'Unknown';
    }
  }

  // Helper to convert status string to int
  static int _getStatusInt(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0;
      case 'accepted':
        return 1;
      case 'rejected':
        return 2;
      case 'received':
        return 3;
      default:
        return -1;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['buyerEmail'] = buyerEmail;
    data['subTotal'] = subTotal;
    data['total'] = total;
    data['orderDate'] = orderDate;
    if (shippingAddress != null) {
      data['shippingAddress'] = shippingAddress!.toJson();
    }
    if (deliveryMethod != null) {
      data['deliveryMethod'] = deliveryMethod!.toJson();
    }
    if (orderItems != null) {
      data['orderItems'] = orderItems!.map((v) => v.toJson()).toList();
    }
    data['status'] = status;
    return data;
  }
}

class ShippingAddress {
  int? id;
  String? firstName;
  String? lastName;
  String? street;
  String? city;
  String? phoneNumber;

  ShippingAddress(
      {this.id,
      this.firstName,
      this.lastName,
      this.street,
      this.city,
      this.phoneNumber});

  ShippingAddress.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    street = json['street'];
    city = json['city'];
    phoneNumber = json['phoneNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['street'] = street;
    data['city'] = city;
    data['phoneNumber'] = phoneNumber;
    return data;
  }
}

class DeliveryMethod {
  int? id;
  String? name;
  double? price;
  String? description;
  String? deliveryTime;

  DeliveryMethod(
      {this.id, this.name, this.price, this.description, this.deliveryTime});

  DeliveryMethod.fromJson(Map<String, dynamic> json) {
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

class OrderItems {
  int? id;
  int? productId;
  String? productName;
  String? productImageUrl;
  num? price;
  int? quantity;

  OrderItems(
      {this.id,
      this.productId,
      this.productName,
      this.productImageUrl,
      this.price,
      this.quantity});

  OrderItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productId = json['productId'];
    productName = json['productName'];
    productImageUrl = json['productImageUrl'];
    price = json['price'];
    quantity = json['quantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['productId'] = productId;
    data['productName'] = productName;
    data['productImageUrl'] = productImageUrl;
    data['price'] = price;
    data['quantity'] = quantity;
    return data;
  }
}
