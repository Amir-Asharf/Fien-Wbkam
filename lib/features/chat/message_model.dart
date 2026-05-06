class MessageModel {
  final int id;
  String? content;
  String? senderName;
  String? senderProfilePicture;
  String? recipientName;
  String? recipientProfilePicture;
  DateTime sentAt;
  String? senderId;

  MessageModel({
    required this.id,
    this.content,
    this.senderId,
    this.senderName,
    this.senderProfilePicture,
    this.recipientName,
    this.recipientProfilePicture,
    required this.sentAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] ?? json['Id'] ?? DateTime.now().millisecondsSinceEpoch,
      content: json['content'] ?? json['Content'],
      senderId: json['senderId'] ?? json['SenderId'],
      senderName: json['senderName'] ?? json['SenderName'],
      senderProfilePicture:
          json['senderProfilePicture'] ?? json['SenderProfilePicture'],
      recipientName: json['recipientName'] ?? json['RecipientName'],
      recipientProfilePicture:
          json['recipientProfilePicture'] ?? json['RecipientProfilePicture'],
      sentAt: json['sentAt'] != null
          ? DateTime.tryParse(json['sentAt'].toString()) ?? DateTime.now()
          : (json['SentAt'] != null
              ? DateTime.tryParse(json['SentAt'].toString()) ?? DateTime.now()
              : DateTime.now()),
    );
  }
}

class GroupMessageModel {
  final int id;
  final int roomId;
  String? content;
  DateTime sentDate;
  String? senderId;
  String? senderName;
  String? senderProfilePicture;

  GroupMessageModel({
    required this.id,
    this.content,
    this.senderId,
    this.senderName,
    this.senderProfilePicture,
    required this.roomId,
    required this.sentDate,
  });

  factory GroupMessageModel.fromJson(Map<String, dynamic> json) {
    return GroupMessageModel(
      id: json['id'],
      content: json['messageContent'],
      senderId: json['senderId'],
      roomId: json['roomId'],
      senderName: json['senderName'],
      senderProfilePicture: json['senderProfilePicture'],
      sentDate: DateTime.parse(json['sentDate']),
    );
  }
}
