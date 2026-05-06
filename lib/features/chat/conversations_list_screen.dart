// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/methods/handle_request_view.dart';
import '../../core/methods/navigaton.dart';
import '../../core/methods/spaces.dart';
import '../../core/styles/app_colors.dart';
import 'chat_model.dart';
import 'chat_provider.dart';
import 'chat_screen.dart';
import 'shops_chat_selection_screen.dart';

/// Conversations List Screen for SuperAdmin to see all chats with Admins
class ConversationsListScreen extends StatefulWidget {
  const ConversationsListScreen({super.key});

  @override
  State<ConversationsListScreen> createState() =>
      _ConversationsListScreenState();
}

class _ConversationsListScreenState extends State<ConversationsListScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatProvider()..loadConversations(),
      child: Consumer<ChatProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: _buildAppBar(),
            floatingActionButton: _buildNewChatFAB(),
            body: FadeTransition(
              opacity: _fadeAnimation,
              child: handleRequestView(
                statusRequest: provider.statusRequest,
                errorMessage: provider.errorMessage ?? "حدث خطأ ما",
                refresh: () => provider.loadConversations(),
                body: Column(
                  children: [
                    // Search bar
                    _buildSearchBar(provider),

                    // Conversations list
                    Expanded(
                      child: _buildConversationsList(provider),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.chat_bubble_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          horizontalSpace(12),
          Text(
            "المحادثات",
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
      ),
    );
  }

  Widget _buildNewChatFAB() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: () {
          navigateTo(const ShopsChatSelectionScreen());
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: Icon(
          Icons.add_comment_rounded,
          color: Colors.white,
          size: 22.sp,
        ),
        label: Text(
          "محادثة جديدة",
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(ChatProvider provider) {
    return Container(
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: "ابحث في المحادثات...",
          hintStyle: TextStyle(
            color: AppColors.greyText,
            fontSize: 14.sp,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.greyColor,
            size: 22.sp,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.greyColor,
                    size: 20.sp,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 16.h,
          ),
        ),
        style: TextStyle(
          fontSize: 14.sp,
          color: AppColors.darkText,
        ),
        onChanged: (value) {
          setState(() {});
          // TODO: Implement search filtering
        },
      ),
    );
  }

  Widget _buildConversationsList(ChatProvider provider) {
    if (provider.conversations.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadConversations(),
      color: AppColors.primaryColor,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: provider.conversations.length,
        itemBuilder: (context, index) {
          return _buildConversationCard(
            provider.conversations[index],
            index,
            provider,
          );
        },
      ),
    );
  }

  Widget _buildConversationCard(
      ChatModel conversation, int index, ChatProvider provider) {
    final hasUnread = (conversation.unreadMessagesCount ?? 0) > 0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: hasUnread
              ? Border.all(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  width: 1,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: hasUnread
                  ? AppColors.primaryColor.withOpacity(0.15)
                  : AppColors.cardShadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16.r),
            onTap: () {
              // Determine the OTHER person's ID
              final currentUserId = provider.currentUserId;
              final otherUserId = conversation.senderId == currentUserId
                  ? conversation.receiverId
                  : conversation.senderId;

              navigateTo(ChatScreen(
                adminId: otherUserId,
                adminName: conversation.displayName,
                adminImage: conversation.displayImage,
                conversationId: conversation.id,
              ));
            },
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  // Avatar
                  Stack(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: conversation.displayImage != null &&
                                conversation.displayImage!.isNotEmpty
                            ? ClipOval(
                                child: Image.network(
                                  conversation.displayImage!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.person_rounded,
                                    color: Colors.white,
                                    size: 28.sp,
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 28.sp,
                              ),
                      ),
                      // Unread badge
                      if (hasUnread)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: AppColors.redColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.redColor.withOpacity(0.4),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              "${conversation.unreadMessagesCount}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  horizontalSpace(14),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name and time
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                conversation.displayName,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: hasUnread
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: AppColors.darkText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (conversation.lastMessageTimestamp != null)
                              Text(
                                _formatTime(conversation.lastMessageTimestamp!),
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: hasUnread
                                      ? AppColors.primaryColor
                                      : AppColors.greyText,
                                  fontWeight: hasUnread
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                          ],
                        ),
                        verticalSpace(6),

                        // Last message
                        Text(
                          conversation.lastMessageContent ?? "لا توجد رسائل",
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: hasUnread
                                ? AppColors.darkText
                                : AppColors.greyColor,
                            fontWeight:
                                hasUnread ? FontWeight.w500 : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Arrow
                  horizontalSpace(8),
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.primaryColor,
                      size: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(40.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.forum_rounded,
                  size: 72.sp,
                  color: AppColors.primaryColor,
                ),
              ),
              verticalSpace(32),
              Text(
                "لا توجد محادثات",
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              verticalSpace(12),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  "لم تقم بأي محادثات بعد. يمكنك بدء محادثة جديدة الآن.",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.greyColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              verticalSpace(32),

              // Start New Chat Button
              Container(
                margin: EdgeInsets.symmetric(horizontal: 40.w),
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16.r),
                    onTap: () {
                      navigateTo(const ShopsChatSelectionScreen());
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_comment_rounded,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                          horizontalSpace(12),
                          Text(
                            "محادثة جديدة",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              verticalSpace(16),

              // Contact Super Admin Button (Secondary)
              TextButton.icon(
                onPressed: () {
                  navigateTo(const ChatScreen(isAdminToSuperAdmin: true));
                },
                icon: Icon(
                  Icons.support_agent_rounded,
                  color: AppColors.primaryColor,
                  size: 20.sp,
                ),
                label: Text(
                  "تواصل مع الدعم الفني (المسؤول)",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding:
                      EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                  backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(String timestamp) {
    try {
      final date = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        if (difference.inDays == 1) return "أمس";
        if (difference.inDays < 7) return "${difference.inDays} أيام";
        return "${date.day}/${date.month}";
      } else if (difference.inHours > 0) {
        return "${difference.inHours} س";
      } else if (difference.inMinutes > 0) {
        return "${difference.inMinutes} د";
      } else {
        return "الآن";
      }
    } catch (e) {
      return "";
    }
  }
}
