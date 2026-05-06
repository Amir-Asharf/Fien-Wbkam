import '../../constants/cache_helper.dart';

class ChatModel {
  int? id;
  String? senderId;
  String? receiverId;
  String? userName;
  String? userImage;
  String? lastMessageContent;
  String? lastMessageTimestamp;
  num? unreadMessagesCount;

  // New fields for sender and receiver names
  String? senderName;
  String? receiverName;
  String? senderImage;
  String? receiverImage;

  ChatModel({
    this.id,
    this.senderId,
    this.receiverId,
    this.userName,
    this.userImage,
    this.lastMessageContent,
    this.lastMessageTimestamp,
    this.senderName,
    this.receiverName,
    this.senderImage,
    this.receiverImage,
  });

  /// Returns the display name of the OTHER person in the conversation
  /// If current user is the sender, show receiver's name
  /// If current user is the receiver, show sender's name
  String get displayName {
    final currentUserId = CacheHelper().getData(key: "userId") ?? "";

    // If I am the sender, show receiver's name
    if (senderId != null &&
        senderId!.toLowerCase() == currentUserId.toString().toLowerCase()) {
      return receiverName ?? userName ?? "مستخدم";
    }
    // If I am the receiver, show sender's name
    else if (receiverId != null &&
        receiverId!.toLowerCase() == currentUserId.toString().toLowerCase()) {
      return senderName ?? userName ?? "مستخدم";
    }
    // Fallback to userName
    return userName ?? "مستخدم";
  }

  /// Returns the display image of the OTHER person in the conversation
  String? get displayImage {
    final currentUserId = CacheHelper().getData(key: "userId") ?? "";

    // If I am the sender, show receiver's image
    if (senderId != null &&
        senderId!.toLowerCase() == currentUserId.toString().toLowerCase()) {
      return receiverImage ?? userImage;
    }
    // If I am the receiver, show sender's image
    else if (receiverId != null &&
        receiverId!.toLowerCase() == currentUserId.toString().toLowerCase()) {
      return senderImage ?? userImage;
    }
    // Fallback to userImage
    return userImage;
  }

  ChatModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ??
        json['Id'] ??
        json['conversationId'] ??
        json['ConversationId'];
    senderId = json['senderId'] ?? json['SenderId'];
    receiverId = json['receiverId'] ?? json['ReceiverId'];
    userName = json['userName'] ?? json['UserName'];

    // Parse sender and receiver names
    // API returns userName (sender) and userName2 (receiver)
    senderName = json['senderName'] ??
        json['SenderName'] ??
        json['userName'] ??
        json['UserName'];
    receiverName = json['receiverName'] ??
        json['ReceiverName'] ??
        json['userName2'] ??
        json['UserName2'];

    // Fix image URLs if they use localhost
    String? imageUrl = json['userImage'] ?? json['UserImage'];
    if (imageUrl != null && imageUrl.isNotEmpty) {
      userImage = _fixImageUrl(imageUrl);
    }

    // Parse sender and receiver images
    String? senderImgUrl = json['senderImage'] ??
        json['SenderImage'] ??
        json['senderProfilePicture'] ??
        json['SenderProfilePicture'];
    if (senderImgUrl != null && senderImgUrl.isNotEmpty) {
      senderImage = _fixImageUrl(senderImgUrl);
    }

    String? receiverImgUrl = json['receiverImage'] ??
        json['ReceiverImage'] ??
        json['receiverProfilePicture'] ??
        json['ReceiverProfilePicture'];
    if (receiverImgUrl != null && receiverImgUrl.isNotEmpty) {
      receiverImage = _fixImageUrl(receiverImgUrl);
    }

    lastMessageContent =
        json['lastMessageContent'] ?? json['LastMessageContent'];
    lastMessageTimestamp =
        json['lastMessageTimestamp'] ?? json['LastMessageTimestamp'];
    unreadMessagesCount =
        json['unreadMessagesCount'] ?? json['UnreadMessagesCount'];
  }

  /// Fixes image URLs that use localhost to use the correct API base URL
  static String _fixImageUrl(String url) {
    // Replace localhost URLs with the production API URL
    if (url.contains('localhost:7151')) {
      return url.replaceAll(
        RegExp(r'https?://localhost:7151'),
        'http://fenwbkam.runasp.net',
      );
    }
    return url;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['senderId'] = senderId;
    data['receiverId'] = receiverId;
    data['userName'] = userName;
    data['userImage'] = userImage;
    data['lastMessageContent'] = lastMessageContent;
    data['lastMessageTimestamp'] = lastMessageTimestamp;
    return data;
  }
}
