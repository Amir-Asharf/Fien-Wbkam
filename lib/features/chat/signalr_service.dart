// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:developer';
import 'package:logging/logging.dart';
import 'package:signalr_netcore/signalr_client.dart';
import '../../constants/cache_helper.dart';

/// SignalR Service for real-time chat communication
class SignalRService {
  static SignalRService? _instance;
  HubConnection? _hubConnection;
  bool _isConnected = false;

  // Logger for SignalR
  final Logger _logger = Logger("SignalR");

  // Stream controllers for different events
  final StreamController<List<dynamic>> _messagesController =
      StreamController<List<dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _newMessageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();

  // Getters for streams
  Stream<List<dynamic>> get messagesStream => _messagesController.stream;
  Stream<Map<String, dynamic>> get newMessageStream =>
      _newMessageController.stream;
  Stream<bool> get connectionStateStream => _connectionStateController.stream;

  bool get isConnected => _isConnected;

  SignalRService._() {
    // Configure logging
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((LogRecord rec) {
      print('${rec.level.name}: ${rec.time}: ${rec.message}');
    });
  }

  static SignalRService get instance {
    _instance ??= SignalRService._();
    return _instance!;
  }

  /// Initialize and connect to SignalR Hub
  Future<bool> connect() async {
    if (_isConnected && _hubConnection != null) {
      log("SignalR: Already connected");
      return true;
    }

    try {
      String? token = CacheHelper().getDataString(key: "TOKEN");

      if (token == null || token.isEmpty) {
        log("SignalR: No token available");
        return false;
      }

      // Build HTTP options with access token
      final httpOptions = HttpConnectionOptions(
        accessTokenFactory: () async => token,
        logger: _logger,
      );

      // Build the connection
      _hubConnection = HubConnectionBuilder()
          .withUrl(
            "http://fenwbkam.runasp.net/chatHub",
            options: httpOptions,
          )
          .withAutomaticReconnect()
          .configureLogging(_logger)
          .build();

      // Set up event handlers
      _setupEventHandlers();

      // Start the connection
      await _hubConnection!.start();

      _isConnected = true;
      _connectionStateController.add(true);
      log("SignalR: Connected successfully");

      return true;
    } catch (e) {
      log("SignalR: Connection error - $e");
      _isConnected = false;
      _connectionStateController.add(false);
      return false;
    }
  }

  void _setupEventHandlers() {
    if (_hubConnection == null) return;

    // Handle receiving messages (both single and batch)
    // Backend uses "ReceiveMessages" for both SendMessage (single) and GetMessages (list)
    _hubConnection!.on("ReceiveMessages", (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      log("SignalR: Received ReceiveMessages - ${arguments.length} args");

      // Case 1: Batch of messages (List)
      // Signature: (List<MessageDto> messages)
      if (arguments[0] is List) {
        log("SignalR: Processing batch messages");
        _messagesController.add(arguments[0] as List<dynamic>);
      }
      // Case 2: Single message
      // Signature: (int conversationId, string senderId, string senderName, string receiverId, string content, DateTime date)
      else if (arguments.length >= 6) {
        log("SignalR: Processing single message");
        // Map arguments to a Map for the provider
        Map<String, dynamic> messageData = {
          'conversationId': arguments[0],
          'senderId': arguments[1],
          'senderName': arguments[2],
          'receiverId': arguments[3],
          'content': arguments[4],
          'sentAt': arguments[5]?.toString(),
          // Add default ID because backend doesn't send message ID in SendMessage event
          // Use current time as fallback ID if needed
          'messageId': DateTime.now().millisecondsSinceEpoch,
        };
        _newMessageController.add(messageData);
      }
    });

    // Handle connection state changes
    _hubConnection!.onclose(({error}) {
      log("SignalR: Connection closed - $error");
      _isConnected = false;
      _connectionStateController.add(false);
    });

    _hubConnection!.onreconnecting(({error}) {
      log("SignalR: Reconnecting...");
      _connectionStateController.add(false);
    });

    _hubConnection!.onreconnected(({connectionId}) {
      log("SignalR: Reconnected with ID: $connectionId");
      _isConnected = true;
      _connectionStateController.add(true);
    });
  }

  /// Get messages for a conversation
  Future<void> getMessages(int conversationId) async {
    if (_hubConnection == null || !_isConnected) {
      log("SignalR: Not connected, cannot get messages");
      return;
    }

    try {
      await _hubConnection!
          .invoke("GetMessages", args: <Object>[conversationId]);
      log("SignalR: GetMessages invoked for conversation $conversationId");
    } catch (e) {
      log("SignalR: Error getting messages - $e");
    }
  }

  /// Create or get conversation with a receiver
  Future<int?> createConversation({
    required String senderId,
    required String receiverId,
  }) async {
    // Current backend doesn't show a CreateConversation Hub method.
    // Logic should be handled via API or checking existing conversations.
    // Keeping this method stub in case it's needed or handled via API.
    return null;
  }

  /// Start conversation
  Future<int?> startConversation({
    required String senderId,
    required String receiverId,
  }) async {
    return null;
  }

  /// Send a message
  Future<bool> sendMessage({
    required int conversationId,
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    if (_hubConnection == null || !_isConnected) {
      log("SignalR: Not connected, cannot send message");
      return false;
    }

    try {
      // Build args list matching backend signature:
      // SendMessage(int conversationId, string senderId, string receiverId, string content)
      final List<Object> args = <Object>[
        conversationId,
        senderId,
        receiverId,
        content,
      ];

      await _hubConnection!.invoke("SendMessage", args: args);
      log("SignalR: Message sent successfully");
      return true;
    } catch (e) {
      log("SignalR: Error sending message - $e");
      return false;
    }
  }

  /// Check if a user is online
  Future<bool> isUserOnline(String userId) async {
    if (_hubConnection == null || !_isConnected) return false;

    try {
      final result =
          await _hubConnection!.invoke("IsUserOnline", args: <Object>[userId]);
      return result == true;
    } catch (e) {
      log("SignalR: Error checking online status - $e");
      return false;
    }
  }

  /// Join a conversation
  Future<void> joinConversation(int conversationId) async {
    if (_hubConnection == null || !_isConnected) return;

    try {
      await _hubConnection!
          .invoke("JoinConversation", args: <Object>[conversationId]);
      log("SignalR: Joined conversation $conversationId");
    } catch (e) {
      log("SignalR: Error joining conversation - $e");
    }
  }

  /// Leave a conversation
  Future<void> leaveConversation(int conversationId) async {
    if (_hubConnection == null || !_isConnected) return;

    try {
      await _hubConnection!
          .invoke("LeaveConversation", args: <Object>[conversationId]);
      log("SignalR: Left conversation $conversationId");
    } catch (e) {
      log("SignalR: Error leaving conversation - $e");
    }
  }

  /// Disconnect from SignalR Hub
  Future<void> disconnect() async {
    if (_hubConnection != null) {
      await _hubConnection!.stop();
      _isConnected = false;
      _connectionStateController.add(false);
      log("SignalR: Disconnected");
    }
  }

  /// Dispose the service
  void dispose() {
    disconnect();
    _messagesController.close();
    _newMessageController.close();
    _connectionStateController.close();
    _instance = null;
  }
}
