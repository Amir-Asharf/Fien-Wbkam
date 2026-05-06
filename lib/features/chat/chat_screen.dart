// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/methods/handle_request_view.dart';
import '../../core/methods/spaces.dart';
import '../../core/styles/app_colors.dart';
import '../../core/widgets/custom_loading_widget.dart';
import 'chat_provider.dart';
import 'message_model.dart';

/// Chat Screen for SuperAdmin-Admin communication
class ChatScreen extends StatefulWidget {
  /// If provided, starts a chat with specific admin (for SuperAdmin)
  /// If provided, starts a chat with specific admin (for SuperAdmin)
  final String? adminId;
  final String? adminName;

  /// User profile image URL
  final String? adminImage;

  /// If true, initializes chat for Admin to talk to SuperAdmin
  final bool isAdminToSuperAdmin;

  /// If true, initializes chat for Customer to talk to Shop Owner
  final bool isCustomerChat;

  /// specific conversation ID (optional, to load messages directly)
  final int? conversationId;

  const ChatScreen({
    super.key,
    this.adminId,
    this.adminName,
    this.adminImage,
    this.conversationId,
    this.isAdminToSuperAdmin = false,
    this.isCustomerChat = false,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = ChatProvider();

        // precise conversation ID if available
        if (widget.conversationId != null) {
          provider.setConversationId(widget.conversationId!);
        }

        if (widget.isAdminToSuperAdmin) {
          provider.initAdminChat();
        } else if (widget.isCustomerChat && widget.adminId != null) {
          provider.initCustomerChat(
            shopOwnerId: widget.adminId!,
            shopName: widget.adminName ?? "المتجر",
            shopImage: widget.adminImage,
          );
        } else if (widget.adminId != null) {
          provider.initSuperAdminChat(
            adminId: widget.adminId!,
            adminName: widget.adminName,
            adminImage: widget.adminImage,
          );
        }
        return provider;
      },
      child: Consumer<ChatProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: _buildAppBar(context, provider),
            body: handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? "حدث خطأ ما",
              refresh: () => provider.retryConnection(),
              body: Column(
                children: [
                  // Connection status banner
                  _buildConnectionBanner(provider),

                  // Messages list
                  Expanded(
                    child: _buildMessagesList(provider),
                  ),

                  // Message input
                  _buildMessageInput(context, provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, ChatProvider provider) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      leading: Container(
        margin: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () async {
            await provider.leaveChat();
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
        ),
      ),
      title: Row(
        children: [
          // Avatar with online indicator
          Stack(
            children: [
              Container(
                width: 45.w,
                height: 45.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.3),
                      Colors.white.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: provider.receiverImage != null &&
                        provider.receiverImage!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(50.r),
                        child: Image.network(
                          provider.receiverImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            widget.isAdminToSuperAdmin
                                ? Icons.admin_panel_settings_rounded
                                : Icons.person_rounded,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                        ),
                      )
                    : Icon(
                        widget.isAdminToSuperAdmin
                            ? Icons.admin_panel_settings_rounded
                            : Icons.person_rounded,
                        color: Colors.white,
                        size: 24.sp,
                      ),
              ),
              // Online indicator
              if (provider.isConnected)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14.w,
                    height: 14.w,
                    decoration: BoxDecoration(
                      color: AppColors.successColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          horizontalSpace(12),
          // Name and status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.receiverName ??
                      (widget.isAdminToSuperAdmin
                          ? "المسؤول الأعلى"
                          : "المسؤول"),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                verticalSpace(2),
                Row(
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        color: provider.isConnected
                            ? AppColors.successColor
                            : AppColors.greyColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    horizontalSpace(6),
                    Text(
                      provider.isConnected ? "متصل الآن" : "غير متصل",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // More options
        Container(
          margin: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: IconButton(
            icon: const Icon(Icons.more_vert_rounded, size: 22),
            onPressed: () {
              _showOptionsBottomSheet(context, provider);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionBanner(ChatProvider provider) {
    if (provider.isConnected) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warningColor,
            AppColors.warningColor.withOpacity(0.8),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.warningColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ScaleTransition(
            scale: _pulseAnimation,
            child: Icon(
              Icons.wifi_off_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          horizontalSpace(10),
          Expanded(
            child: Text(
              "جاري إعادة الاتصال...",
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => provider.retryConnection(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                "إعادة المحاولة",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList(ChatProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CustomLoadingWidget());
    }

    if (provider.messages.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: provider.scrollController,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      itemCount: provider.messages.length,
      itemBuilder: (context, index) {
        final message = provider.messages[index];
        final isMe = provider.isMyMessage(message);
        final showDate = _shouldShowDate(provider.messages, index);

        return Column(
          children: [
            if (showDate) _buildDateDivider(message.sentAt),
            _buildMessageBubble(message, isMe, provider),
          ],
        );
      },
    );
  }

  bool _shouldShowDate(List<MessageModel> messages, int index) {
    if (index == 0) return true;

    final currentDate = messages[index].sentAt;
    final previousDate = messages[index - 1].sentAt;

    return currentDate.day != previousDate.day ||
        currentDate.month != previousDate.month ||
        currentDate.year != previousDate.year;
  }

  Widget _buildDateDivider(DateTime date) {
    String dateText;
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    if (date.day == now.day &&
        date.month == now.month &&
        date.year == now.year) {
      dateText = "اليوم";
    } else if (date.day == yesterday.day &&
        date.month == yesterday.month &&
        date.year == yesterday.year) {
      dateText = "أمس";
    } else {
      dateText = "${date.day}/${date.month}/${date.year}";
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppColors.borderColor,
                  ],
                ),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 12.w),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.lightGrey.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              dateText,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.greyColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.borderColor,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
      MessageModel message, bool isMe, ChatProvider provider) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 8.h,
          left: isMe ? 50.w : 0,
          right: isMe ? 0 : 50.w,
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Message bubble
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                gradient: isMe ? AppColors.primaryGradient : null,
                color: isMe ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                  bottomLeft: Radius.circular(isMe ? 20.r : 4.r),
                  bottomRight: Radius.circular(isMe ? 4.r : 20.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isMe
                        ? AppColors.primaryColor.withOpacity(0.3)
                        : AppColors.cardShadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.content ?? "",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: isMe ? Colors.white : AppColors.darkText,
                  height: 1.4,
                ),
              ),
            ),

            // Time and status
            Padding(
              padding: EdgeInsets.only(top: 4.h, left: 4.w, right: 4.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    provider.formatMessageTime(message.sentAt),
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.greyText,
                    ),
                  ),
                  if (isMe) ...[
                    horizontalSpace(4),
                    Icon(
                      Icons.done_all_rounded,
                      size: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 64.sp,
              color: AppColors.primaryColor,
            ),
          ),
          verticalSpace(24),
          Text(
            "ابدأ المحادثة",
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          verticalSpace(8),
          Text(
            "أرسل رسالة للبدء في المحادثة",
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.greyColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context, ChatProvider provider) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Attachment button
            Container(
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.attach_file_rounded,
                  color: AppColors.primaryColor,
                  size: 22.sp,
                ),
                onPressed: () {
                  // TODO: Handle attachment
                },
              ),
            ),
            horizontalSpace(10),

            // Text input
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(25.r),
                  border: Border.all(
                    color: AppColors.borderColor,
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: provider.messageController,
                  maxLines: 4,
                  minLines: 1,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    hintText: "اكتب رسالة...",
                    hintStyle: TextStyle(
                      color: AppColors.greyText,
                      fontSize: 14.sp,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.darkText,
                  ),
                  onSubmitted: (_) => provider.sendMessage(),
                ),
              ),
            ),
            horizontalSpace(10),

            // Send button
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.r),
                  onTap:
                      provider.isSending ? null : () => provider.sendMessage(),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    child: provider.isSending
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOptionsBottomSheet(BuildContext context, ChatProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: EdgeInsets.only(top: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              verticalSpace(20),

              // Options
              _buildOptionItem(
                icon: Icons.refresh_rounded,
                label: "تحديث المحادثة",
                onTap: () {
                  Navigator.pop(context);
                  provider.retryConnection();
                },
              ),
              _buildOptionItem(
                icon: Icons.mark_email_read_rounded,
                label: "تعيين كمقروء",
                onTap: () {
                  Navigator.pop(context);
                  provider.markAsRead();
                },
              ),
              _buildOptionItem(
                icon: Icons.block_rounded,
                label: "حظر المستخدم",
                color: AppColors.redColor,
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement block
                },
              ),

              verticalSpace(20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: (color ?? AppColors.primaryColor).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(
          icon,
          color: color ?? AppColors.primaryColor,
          size: 22.sp,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
          color: color ?? AppColors.darkText,
        ),
      ),
      onTap: onTap,
    );
  }
}
