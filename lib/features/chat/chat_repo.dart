import 'dart:convert';
import 'dart:developer';

import '../../constants/app_constants.dart';
import '../../constants/cache_helper.dart';
import '../../data/api.dart';
import '../../data/repository_model.dart';

class ChatRepository {
  ChatRepository._internal();

  static final ChatRepository _singleton = ChatRepository._internal();

  factory ChatRepository() {
    return _singleton;
  }

  /// Create a new conversation between current user and receiver
  /// Returns conversationId and participant info
  Future<RepositoryModel> createConversation({
    required String receiverId,
  }) async {
    try {
      var senderId = CacheHelper().getData(key: "userId");
      log("Creating conversation: senderId=$senderId, receiverId=$receiverId");

      var response = await Api.post(
        "create-conversation",
        formData: json.encode({
          "senderId": senderId,
          "receiverId": receiverId,
        }),
        headers: {
          "Content-Type": "application/json",
        },
      );

      log("Create conversation API response:");
      log("  Status Code: ${response.statusCode}");
      log("  Body: ${response.body}");
      log("  Message: ${response.message}");

      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          data: response.body, // Include body even on failure for debugging
          message: response.message,
          statusCode: response.statusCode ?? 0,
        );
      }
    } catch (e) {
      log("Create conversation exception: $e");
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }

  /// Get Admin ID for customer to chat with
  Future<RepositoryModel> getAdminID() async {
    try {
      var response = await Api.get("Admin/admin-id");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          message: response.message,
          statusCode: response.statusCode!,
        );
      }
    } catch (e) {
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }

  /// Get SuperAdmin ID for admin to chat with
  Future<RepositoryModel> getSuperAdminID() async {
    try {
      var response = await Api.get("Api/V1/AdminDashboard/GetSuperAdminId");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          message: response.message,
          statusCode: response.statusCode!,
        );
      }
    } catch (e) {
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }

  /// Mark all messages in a conversation as read
  Future<RepositoryModel> markMessagesAsRead(int conversationId) async {
    try {
      var response = await Api.put(
        "Chat/mark-all-messages-as-read/$conversationId",
      );
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          message: response.message,
          statusCode: response.statusCode!,
        );
      }
    } catch (e) {
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }

  /// Get all conversations for the current user
  Future<RepositoryModel> getAllConversations() async {
    try {
      var response = await Api.get("all-chats");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          message: response.message,
          statusCode: response.statusCode!,
        );
      }
    } catch (e) {
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }

  /// Search conversations by term
  Future<RepositoryModel> searchConversation(String searchText) async {
    try {
      var response = await Api.get(
        "Chat/search-conversations?term=$searchText",
      );
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          message: response.message,
          statusCode: response.statusCode!,
        );
      }
    } catch (e) {
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }

  /// Get all admins registered in the system (for SuperAdmin to chat with)
  Future<RepositoryModel> getAllAdmins() async {
    try {
      var response = await Api.get("Api/V1/AdminDashboard/GetAllAdmins");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          message: response.message,
          statusCode: response.statusCode!,
        );
      }
    } catch (e) {
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }

  /// Get conversation history between two users
  Future<RepositoryModel> getConversationHistory(int conversationId) async {
    try {
      var response = await Api.get("Chat/get-messages/$conversationId");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
          success: true,
          data: response.body,
          message: response.message,
          statusCode: response.statusCode!,
        );
      } else {
        return RepositoryModel(
          success: false,
          message: response.message,
          statusCode: response.statusCode!,
        );
      }
    } catch (e) {
      return RepositoryModel(
        success: false,
        message: e.toString(),
        statusCode: SERVER_ERROR_CODE,
      );
    }
  }
}
