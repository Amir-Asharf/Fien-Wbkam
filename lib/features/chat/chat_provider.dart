// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../constants/app_constants.dart';
import '../../constants/cache_helper.dart';
import '../../constants/show_message.dart';
import '../../core/methods/status_request.dart';
import '../../data/repository_model.dart';
import 'chat_model.dart';
import 'chat_repo.dart';
import 'message_model.dart';
import 'signalr_service.dart';

class ChatProvider extends ChangeNotifier {
  // Loading states
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSending = false;
  bool get isSending => _isSending;

  // Connection state
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Status
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;

  // Conversation data
  int? conversationId;
  String? receiverId;
  String? receiverName;
  String? receiverImage;

  // Messages
  List<MessageModel> messages = [];

  // Conversations list (for admin view)
  List<ChatModel> conversations = [];

  // Current user info
  String get currentUserId => CacheHelper().getData(key: "userId") ?? "";
  String get currentUserName => CacheHelper().getData(key: "userName") ?? "أنا";

  // SignalR Service
  final SignalRService _signalRService = SignalRService.instance;

  // Stream subscriptions
  StreamSubscription? _messagesSubscription;
  StreamSubscription? _newMessageSubscription;
  StreamSubscription? _connectionSubscription;

  // Text controller for the message input
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  ChatProvider() {
    _setupSignalRListeners();
  }

  void setConversationId(int id) {
    conversationId = id;
  }

  void _setupSignalRListeners() {
    // Listen for batch messages
    _messagesSubscription = _signalRService.messagesStream.listen((args) {
      _handleReceivedMessages(args);
    });

    // Listen for new messages
    _newMessageSubscription = _signalRService.newMessageStream.listen((data) {
      _handleNewMessage(data);
    });

    // Listen for connection state changes
    _connectionSubscription =
        _signalRService.connectionStateStream.listen((connected) {
      _isConnected = connected;
      notifyListeners();
    });
  }

  /// Initialize chat for SuperAdmin to chat with Admin
  /// Conversation will be created automatically when first message is sent
  Future<void> initSuperAdminChat(
      {required String adminId, String? adminName, String? adminImage}) async {
    _isLoading = true;
    statusRequest = StatusRequest.loading;
    notifyListeners();

    try {
      // Set receiver info
      receiverId = adminId;
      receiverName = adminName ?? "المسؤول";
      if (adminImage != null && adminImage.isNotEmpty) {
        receiverImage = adminImage;
      }

      // Connect to SignalR
      bool connected = await _signalRService.connect();
      if (!connected) {
        throw Exception("فشل في الاتصال بالخادم");
      }

      _isConnected = true;
      log("SignalR connected. Ready to chat with: $receiverId");

      // Note: Conversation will be created automatically when first message is sent
      // with conversationId = 0 or null

      // Attempt to load existing conversation and messages
      await _loadConversationAndMessages();

      // Mark as success - ready to send messages
      statusRequest = StatusRequest.success;
    } catch (e) {
      log("Error initializing SuperAdmin chat: $e");
      errorMessage = e.toString();
      statusRequest = StatusRequest.failure;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Initialize chat for Customer to chat with Shop Owner (Admin)
  /// Conversation will be created automatically when first message is sent
  Future<void> initCustomerChat(
      {required String shopOwnerId,
      required String shopName,
      String? shopImage}) async {
    _isLoading = true;
    statusRequest = StatusRequest.loading;
    notifyListeners();

    try {
      // Set receiver info
      receiverId = shopOwnerId;
      receiverName = shopName;
      if (shopImage != null && shopImage.isNotEmpty) {
        receiverImage = shopImage;
      }

      // Connect to SignalR
      bool connected = await _signalRService.connect();
      if (!connected) {
        throw Exception("فشل في الاتصال بالخادم");
      }

      _isConnected = true;
      log("SignalR connected. Ready to chat with Shop Owner: $receiverId");

      // Attempt to load existing conversation and messages
      await _loadConversationAndMessages();

      // Mark as success - ready to send messages
      statusRequest = StatusRequest.success;
    } catch (e) {
      log("Error initializing Customer chat: $e");
      errorMessage = e.toString();
      statusRequest = StatusRequest.failure;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Initialize chat for Admin to chat with SuperAdmin
  /// Conversation will be created automatically when first message is sent
  Future<void> initAdminChat() async {
    _isLoading = true;
    statusRequest = StatusRequest.loading;
    notifyListeners();

    try {
      // Get SuperAdmin ID
      RepositoryModel superAdminResult =
          await ChatRepository().getSuperAdminID();

      if (!superAdminResult.success) {
        throw Exception(superAdminResult.message ??
            "فشل في الحصول على معرف المسؤول الأعلى");
      }

      // Handle different response formats for SuperAdmin ID
      if (superAdminResult.data is Map) {
        receiverId = superAdminResult.data['id']?.toString();
        receiverName = superAdminResult.data['name'] ?? "المسؤول الأعلى";
      } else {
        receiverId = superAdminResult.data?.toString();
        receiverName = "المسؤول الأعلى";
      }

      if (receiverId == null || receiverId!.isEmpty) {
        throw Exception("لم يتم العثور على معرف المسؤول الأعلى");
      }

      // Connect to SignalR
      bool connected = await _signalRService.connect();
      if (!connected) {
        throw Exception("فشل في الاتصال بالخادم");
      }

      _isConnected = true;
      log("SignalR connected. Ready to chat with SuperAdmin: $receiverId");

      // Note: Conversation will be created automatically when first message is sent
      // with conversationId = 0 or null

      // Attempt to load existing conversation and messages
      await _loadConversationAndMessages();

      // Mark as success - ready to send messages
      statusRequest = StatusRequest.success;
    } catch (e) {
      log("Error initializing Admin chat: $e");
      errorMessage = e.toString();
      statusRequest = StatusRequest.failure;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load all conversations (for conversations list screen)
  Future<void> loadConversations() async {
    statusRequest = StatusRequest.loading;
    conversations = [];
    notifyListeners();

    try {
      RepositoryModel result = await ChatRepository().getAllConversations();

      log("getAllConversations result: success=${result.success}, statusCode=${result.statusCode}, message=${result.message}");
      log("getAllConversations data: ${result.data}");

      if (result.success && result.data != null) {
        if (result.data is List) {
          for (var item in result.data) {
            log("Conversation item raw data: $item");
            final chat = ChatModel.fromJson(item);
            log("Parsed: senderId=${chat.senderId}, receiverId=${chat.receiverId}, senderName=${chat.senderName}, receiverName=${chat.receiverName}, displayName=${chat.displayName}");
            conversations.add(chat);
          }
        }
        statusRequest = StatusRequest.success;
      } else {
        // If API returns error, still show success with empty list
        // This allows the user to start new conversations
        log("Chat API error: ${result.message ?? 'Unknown error'}, statusCode: ${result.statusCode}");

        if (result.statusCode == INTERNET_ERROR_CODE) {
          statusRequest = StatusRequest.offlineFailure;
          errorMessage = "تحقق من اتصالك بالإنترنت";
        } else if (result.statusCode == 404 || result.statusCode == 0) {
          // API might not exist, show empty state
          statusRequest = StatusRequest.success;
          log("Chat API not available, showing empty conversations");
        } else {
          statusRequest = StatusRequest.failure;
          errorMessage = result.message ?? "حدث خطأ أثناء تحميل المحادثات";
        }
      }
    } catch (e) {
      log("Error loading conversations: $e");
      // Show success with empty list on error to allow starting new chats
      statusRequest = StatusRequest.success;
      errorMessage = null;
    }

    notifyListeners();
  }

  /// Helper to try getting conversation and old messages
  Future<void> _loadConversationAndMessages() async {
    // If we already have a conversationId, use it directly
    if (conversationId != null && conversationId! > 0) {
      try {
        log("Using existing conversation ID: $conversationId");

        // Clear messages before loading
        messages.clear();
        notifyListeners();

        // Join the conversation group
        await _signalRService.joinConversation(conversationId!);

        // Fetch old messages
        await _signalRService.getMessages(conversationId!);
        return;
      } catch (e) {
        log("Error loading messages with existing ID: $e");
        // Fallback to normal flow if this fails
      }
    }

    if (receiverId == null) return;

    try {
      // Create conversation call effectively acts as "get or create"
      // This will return an existing conversation ID if one exists
      RepositoryModel result = await ChatRepository().createConversation(
        receiverId: receiverId!,
      );

      log("Load conversation response: ${result.data}");

      if (result.success && result.data != null) {
        dynamic dataToCheck = result.data;

        if (result.data is Map && result.data['data'] != null) {
          dataToCheck = result.data['data'];
        }

        if (dataToCheck is Map) {
          conversationId = dataToCheck['conversationId'] ??
              dataToCheck['ConversationId'] ??
              dataToCheck['id'] ??
              dataToCheck['Id'];
        } else if (dataToCheck is int) {
          conversationId = dataToCheck;
        }

        log("Found conversation ID: $conversationId");

        if (dataToCheck is Map) {
          _updateReceiverNameFromConversationData(
              Map<String, dynamic>.from(dataToCheck));
        }

        if (conversationId != null && conversationId! > 0) {
          // Clear messages before loading new conversation history
          messages.clear();
          notifyListeners();

          // Join the conversation group (important for real-time updates)
          await _signalRService.joinConversation(conversationId!);

          // Fetch old messages
          await _signalRService.getMessages(conversationId!);
        }
      }
    } catch (e) {
      log("Error loading conversation and messages: $e");
    }
  }

  /// Send a message
  /// First ensures conversation exists (creates if needed), then sends via SignalR
  Future<void> sendMessage() async {
    String content = messageController.text.trim();
    if (content.isEmpty || receiverId == null) return;

    // Create optimistic message
    final optimisticMessage = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch,
      content: content,
      senderId: currentUserId,
      senderName: currentUserName,
      sentAt: DateTime.now(),
    );

    // Optimistic Update: Add to list immediately
    messages.add(optimisticMessage);
    messageController.clear();
    _scrollToBottom();

    _isSending = true;
    notifyListeners();

    bool messageSent = false;

    try {
      // Step 1: If no conversationId, create conversation first
      if (conversationId == null || conversationId == 0) {
        log("No conversationId, creating conversation first...");
        RepositoryModel result = await ChatRepository().createConversation(
          receiverId: receiverId!,
        );

        log("Create conversation response: ${result.data}");

        if (result.success && result.data != null) {
          // Extract conversationId from response
          dynamic dataToCheck = result.data;

          if (result.data is Map && result.data['data'] != null) {
            dataToCheck = result.data['data'];
          }

          if (dataToCheck is Map) {
            conversationId = dataToCheck['conversationId'] ??
                dataToCheck['ConversationId'] ??
                dataToCheck['id'] ??
                dataToCheck['Id'];
          } else if (dataToCheck is int) {
            conversationId = dataToCheck;
          }

          log("Conversation created with ID: $conversationId");

          if (dataToCheck is Map) {
            _updateReceiverNameFromConversationData(
                Map<String, dynamic>.from(dataToCheck));
          }

          // Join the conversation via SignalR
          if (conversationId != null && conversationId! > 0) {
            await _signalRService.joinConversation(conversationId!);
          }
        } else {
          log("Failed to create conversation: ${result.message}");
          showMessage("فشل في إنشاء المحادثة");

          // Rollback
          messages.remove(optimisticMessage);
          messageController.text = content; // Restore text

          _isSending = false;
          notifyListeners();
          return;
        }
      }

      // Step 2: Send message via SignalR
      if (conversationId != null && conversationId! > 0) {
        messageSent = await _signalRService.sendMessage(
          conversationId: conversationId!,
          senderId: currentUserId,
          receiverId: receiverId!,
          content: content,
        );
      }

      if (!messageSent) {
        // Rollback on failure
        messages.remove(optimisticMessage);
        messageController.text = content;
        showMessage("فشل في إرسال الرسالة");
      }
    } catch (e) {
      log("Error sending message: $e");
      // Rollback on error
      messages.remove(optimisticMessage);
      messageController.text = content;
      showMessage("حدث خطأ أثناء إرسال الرسالة");
    }

    _isSending = false;
    notifyListeners();
  }

  /// Handle received messages batch from SignalR
  void _handleReceivedMessages(List<dynamic> args) {
    if (args.isEmpty) return;

    try {
      // Check if it's an array of messages
      List<MessageModel> newMessages = [];

      if (args[0] is List) {
        for (var item in args[0]) {
          newMessages.add(_parseMessage(item));
        }
      } else {
        // Single message or different format
        for (var item in args) {
          if (item is Map) {
            newMessages.add(_parseMessage(item));
          }
        }
      }

      // Process each message using the centralized method
      for (var msg in newMessages) {
        _processIncomingMessage(msg, notify: false);
      }

      // Sort messages by date
      messages.sort((a, b) => a.sentAt.compareTo(b.sentAt));

      notifyListeners();
      _scrollToBottom();
    } catch (e) {
      log("Error parsing received messages: $e");
    }
  }

  /// Handle a new single message from SignalR
  void _handleNewMessage(Map<String, dynamic> data) {
    try {
      // Filter by conversation ID to ensure we only show messages for the current chat
      // If we don't have a conversation ID yet (new chat), check if sender matches current receiver
      var msgConvId = data['conversationId'];
      var msgSenderId = data['senderId'];

      bool shouldAdd = false;

      if (conversationId != null && conversationId != 0) {
        // Active conversation - match IDs
        if (msgConvId.toString() == conversationId.toString()) {
          shouldAdd = true;
        }
      } else if (receiverId != null &&
          msgSenderId.toString() == receiverId.toString()) {
        // New conversation state - match sender to receiver
        shouldAdd = true;
        // Optionally update our conversationId if we didn't have one
        if (msgConvId != null &&
            (msgConvId is int || int.tryParse(msgConvId.toString()) != null)) {
          conversationId = int.tryParse(msgConvId.toString()) ?? msgConvId;
        }
      }

      if (!shouldAdd) return;

      MessageModel message = MessageModel(
        id: data['messageId'] ?? DateTime.now().millisecondsSinceEpoch,
        content: data['content'] ?? '',
        senderId: data['senderId'] ?? '',
        senderName: data['senderName'] ?? '',
        senderProfilePicture: data['senderProfilePicture'],
        sentAt: data['sentAt'] != null
            ? DateTime.parse(data['sentAt'].toString())
            : DateTime.now(),
      );

      _processIncomingMessage(message, notify: true);
    } catch (e) {
      log("Error handling new message: $e");
    }
  }

  /// Centralized method to process incoming messages and handle deduplication/optimistic UI
  void _processIncomingMessage(MessageModel message, {bool notify = false}) {
    // 1. Check if message with same real ID already exists
    int existingIndex = messages.indexWhere((m) => m.id == message.id);
    if (existingIndex != -1) {
      // Already exists, maybe update it?
      // messages[existingIndex] = message;
      // For now, assume existing confirmed message is fine.
      return;
    }

    bool replaced = false;

    // 2. If it's my message, look for a local optimistic version to replace
    // Safe comparison for senderId
    if (message.senderId.toString() == currentUserId.toString()) {
      // Find the first local message (assumed by large ID) that matches content
      // Local IDs are created using DateTime.now().millisecondsSinceEpoch (> 10^12)
      int localIndex = messages.indexWhere((m) =>
          m.senderId.toString() == currentUserId.toString() &&
          (m.content ?? "").trim() == (message.content ?? "").trim() &&
          m.id > 1000000000000);

      if (localIndex != -1) {
        // Replace the local message with the server message
        messages[localIndex] = message;
        replaced = true;
      }
    }

    // 3. Add if not found and not replaced
    if (!replaced) {
      messages.add(message);
    }

    if (notify) {
      messages.sort((a, b) => a.sentAt.compareTo(b.sentAt));
      notifyListeners();
      _scrollToBottom();
    }
  }

  MessageModel _parseMessage(dynamic item) {
    if (item is Map<String, dynamic>) {
      return MessageModel.fromJson(item);
    } else if (item is Map) {
      return MessageModel(
        id: item['id'] ?? DateTime.now().millisecondsSinceEpoch,
        content: item['content'] ?? item['messageContent'] ?? '',
        senderId: item['senderId'] ?? '',
        senderName: item['senderName'] ?? '',
        senderProfilePicture: item['senderProfilePicture'],
        recipientName: item['recipientName'],
        recipientProfilePicture: item['recipientProfilePicture'],
        sentAt: item['sentAt'] != null
            ? DateTime.parse(item['sentAt'].toString())
            : DateTime.now(),
      );
    }
    return MessageModel(
      id: DateTime.now().millisecondsSinceEpoch,
      content: item.toString(),
      sentAt: DateTime.now(),
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Format timestamp for display
  String formatMessageTime(DateTime dateTime) {
    return DateFormat('hh:mm a', 'ar').format(dateTime);
  }

  /// Check if message is from current user
  bool isMyMessage(MessageModel message) {
    return message.senderId == currentUserId;
  }

  /// Mark messages as read
  Future<void> markAsRead() async {
    if (conversationId == null) return;

    try {
      await ChatRepository().markMessagesAsRead(conversationId!);
    } catch (e) {
      log("Error marking messages as read: $e");
    }
  }

  /// Leave the current conversation
  Future<void> leaveChat() async {
    if (conversationId != null) {
      await _signalRService.leaveConversation(conversationId!);
    }
  }

  /// Disconnect from SignalR
  Future<void> disconnect() async {
    await _signalRService.disconnect();
    _isConnected = false;
    notifyListeners();
  }

  /// Retry connection
  Future<void> retryConnection() async {
    if (receiverId != null) {
      await initSuperAdminChat(adminId: receiverId!, adminName: receiverName);
    }
  }

  void _updateReceiverNameFromConversationData(Map<String, dynamic> data) {
    try {
      final remoteSenderId = data['senderId'] ?? data['SenderId'];
      final remoteReceiverId = data['receiverId'] ?? data['ReceiverId'];
      final remoteSenderName = data['senderName'] ?? data['SenderName'];
      final remoteReceiverName = data['receiverName'] ?? data['ReceiverName'];

      final remoteSenderImage =
          data['senderProfilePicture'] ?? data['SenderProfilePicture'];
      final remoteReceiverImage =
          data['receiverProfilePicture'] ?? data['ReceiverProfilePicture'];
      // Fallback to userImage if specific ones aren't available
      final generalUserImage = data['userImage'] ?? data['UserImage'];

      if (remoteSenderId == null || remoteReceiverId == null) return;

      log("Parsing Conversation Participants:");
      log(" - Me (Current): $currentUserId");
      log(" - Sender: $remoteSenderId ($remoteSenderName)");
      log(" - Receiver: $remoteReceiverId ($remoteReceiverName)");

      // If I am the Sender, show the Receiver's name and image
      if (remoteSenderId.toString().toLowerCase() ==
          currentUserId.toString().toLowerCase()) {
        if (remoteReceiverName != null &&
            remoteReceiverName.toString().isNotEmpty) {
          receiverName = remoteReceiverName.toString();
          log("Updated Receiver Name to (from Receiver): $receiverName");
        }
        // Set image: prioritize receiver's specific image, then general if relevant
        if (remoteReceiverImage != null &&
            remoteReceiverImage.toString().isNotEmpty) {
          receiverImage = _fixImageUrl(remoteReceiverImage.toString());
        } else if (generalUserImage != null &&
            generalUserImage.toString().isNotEmpty &&
            receiverId == remoteReceiverId.toString()) {
          // Verify we aren't setting own image by mistake, though structure is tricky here
          receiverImage = _fixImageUrl(generalUserImage.toString());
        }
      }
      // If I am the Receiver, show the Sender's name and image
      else if (remoteReceiverId.toString().toLowerCase() ==
          currentUserId.toString().toLowerCase()) {
        if (remoteSenderName != null &&
            remoteSenderName.toString().isNotEmpty) {
          receiverName = remoteSenderName.toString();
          log("Updated Receiver Name to (from Sender): $receiverName");
        }
        if (remoteSenderImage != null &&
            remoteSenderImage.toString().isNotEmpty) {
          receiverImage = _fixImageUrl(remoteSenderImage.toString());
        } else if (generalUserImage != null &&
            generalUserImage.toString().isNotEmpty) {
          receiverImage = _fixImageUrl(generalUserImage.toString());
        }
      }
      notifyListeners();
    } catch (e) {
      log("Error updating receiver name: $e");
    }
  }

  /// Fixes image URLs that use localhost to use the correct API base URL
  String _fixImageUrl(String url) {
    if (url.contains('localhost:7151')) {
      return url.replaceAll(
        RegExp(r'https?://localhost:7151'),
        'http://fenwbkam.runasp.net',
      );
    }
    return url;
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _newMessageSubscription?.cancel();
    _connectionSubscription?.cancel();
    messageController.dispose();
    scrollController.dispose();
    leaveChat();
    super.dispose();
  }
}
