class NotificationModel {
  int? id;
  String? senderId;
  String? receiverId;
  String? title;
  String? message;
  String? status;
  int? orderId;
  bool? isRead;
  String? createdAt;

  NotificationModel(
      {this.id,
      this.senderId,
      this.receiverId,
      this.title,
      this.message,
      this.status,
      this.isRead,
      this.orderId,
      this.createdAt});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    senderId = json['senderId'];
    receiverId = json['receiverId'];
    title = json['title'];
    message = json['body'];
    orderId = json['orderId'];
    status = json['status'];
    isRead = json['isRead'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['senderId'] = senderId;
    data['receiverId'] = receiverId;
    data['title'] = title;
    data['message'] = message;
    data['status'] = status;
    data['isRead'] = isRead;
    data['createdAt'] = createdAt;
    return data;
  }
}
