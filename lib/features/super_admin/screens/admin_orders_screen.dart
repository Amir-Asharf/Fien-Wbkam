// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/custom_loading_widget.dart';
import 'package:shebin_shop/features/customer/models/order_modeld.dart';
import 'package:shebin_shop/features/customer/screens/order_details_screen.dart';
import 'package:shebin_shop/features/super_admin/providers/admin_orders_provider.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AdminOrdersProvider()..getDeliveryMethods(),
      child: Scaffold(body: Consumer<AdminOrdersProvider>(
          builder: (context, AdminOrdersProvider provider, child) {
        return handleRequestView(
          statusRequest: provider.statusRequest,
          errorMessage: provider.errorMessage ?? "هناك مشكله",
          refresh: () => provider.getDeliveryMethods(),
          body: AdminOrdersScreenBody(
            pendingOrders: provider.pendingOrders,
            acceptedOrders: provider.acceptedOrders,
            rejectedOrders: provider.rejectedOrders,
            receivedOrders: provider.receivedOrders,
            onRefresh: () => provider.getDeliveryMethods(),
          ),
        );
      })),
    );
  }
}

class AdminOrdersScreenBody extends StatefulWidget {
  final List<OrderModel> pendingOrders;
  final List<OrderModel> acceptedOrders;
  final List<OrderModel> rejectedOrders;
  final List<OrderModel> receivedOrders;
  final Future<void> Function() onRefresh;

  const AdminOrdersScreenBody({
    super.key,
    required this.pendingOrders,
    required this.acceptedOrders,
    required this.rejectedOrders,
    required this.receivedOrders,
    required this.onRefresh,
  });

  @override
  State<AdminOrdersScreenBody> createState() => _AdminOrdersScreenBodyState();
}

class _AdminOrdersScreenBodyState extends State<AdminOrdersScreenBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'غير محدد';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'غير محدد';
    }
  }

  Color _getStatusColor(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.green;
      case 2:
        return Colors.red;
      case 3:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // Handle order acceptance
  void _handleAcceptOrder(AdminOrdersProvider provider, int orderID) async {
    await provider.acceptOrder(orderID);
  }

  // Handle order rejection
  void _handleRejectOrder(BuildContext context, OrderModel order,
      AdminOrdersProvider provider) async {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('تأكيد الرفض'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('هل أنت متأكد من رفض هذا الطلب؟'),
              const SizedBox(height: 8),
              Text(
                'طلب رقم: #${order.id}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('العميل: ${order.buyerEmail ?? 'غير محدد'}'),
              Text('المبلغ: ${order.total!.toStringAsFixed(2)} جنية'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _performRejectOrder(provider, order.id!);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('رفض'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performRejectOrder(
      AdminOrdersProvider provider, int orderID) async {
    await provider.rejectOrder(orderID);
  }

  void _handleReceiveOrder(AdminOrdersProvider provider, int orderID) async {
    await provider.reciveOrder(orderID);
  }

  Widget _buildOrderCard(OrderModel order, int tabIndex , AdminOrdersProvider provider) {
    return Card(
      color: AppColors.whiteColor,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          navigateTo(OrderDetailsScreen(orderID: order.id!));
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with order number and status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'طلب رقم #${order.id}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(tabIndex).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _getStatusColor(tabIndex)),
                    ),
                    child: Text(
                      tabIndex == 0
                          ? 'قيد الانتظار'
                          : tabIndex == 1
                              ? 'مقبول'
                              : tabIndex == 2
                                  ? 'مرفوض'
                                  : 'تم التسليم',
                      style: TextStyle(
                        color: _getStatusColor(tabIndex),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Customer and date info
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_outline,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                order.buyerEmail ?? 'غير محدد',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              _formatDate(order.orderDate),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Items count and total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined,
                          size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        '${order.orderItems?.length ?? 0} منتج',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${order.total!.toStringAsFixed(2)} جنية',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              // Action buttons based on status
              if (tabIndex == 0) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _handleAcceptOrder(provider, order.id!),
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text('قبول'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _handleRejectOrder(context, order , provider),
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('رفض'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (tabIndex == 1) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _handleReceiveOrder(provider, order.id!),
                    icon: const Icon(Icons.done_all, size: 16),
                    label: const Text('تأكيد الاستلام'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersList(List<OrderModel> orders, int tabIndex , AdminOrdersProvider provider) {
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      color: AppColors.primaryColor,
      backgroundColor: Colors.white,
      strokeWidth: 2.5,
      child: orders.isEmpty
          ? _buildEmptyState(tabIndex)
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: orders.length,
              physics:
                  const AlwaysScrollableScrollPhysics(), // Ensures refresh works even with few items
              itemBuilder: (context, index) {
                return _buildOrderCard(orders[index], tabIndex , provider);
              },
            ),
    );
  }

  Widget _buildEmptyState(int tabIndex) {
    return ListView(
      // Use ListView to make it scrollable for RefreshIndicator
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 80,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'لا توجد طلبات',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tabIndex == 0
                      ? 'لا توجد طلبات قيد الانتظار'
                      : tabIndex == 1
                          ? 'لا توجد طلبات مقبولة'
                          : tabIndex == 2
                              ? 'لا توجد طلبات مرفوضة'
                              : 'لا توجد طلبات تم استلامها',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'اسحب للأسفل للتحديث',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade400,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  Icons.arrow_downward,
                  size: 16,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الطلبات'),
        // backgroundColor: AppColors.primaryColor,
        // foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryColor,
          labelColor: AppColors.primaryColor,
          unselectedLabelColor: Colors.grey,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.pending, size: 18),
                  const SizedBox(width: 6),
                  Text('قيد الانتظار (${widget.pendingOrders.length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, size: 18),
                  const SizedBox(width: 6),
                  Text('مقبول (${widget.acceptedOrders.length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, size: 18),
                  const SizedBox(width: 6),
                  Text('تم الاستلام (${widget.receivedOrders.length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cancel, size: 18),
                  const SizedBox(width: 6),
                  Text('مرفوض (${widget.rejectedOrders.length})'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Consumer<AdminOrdersProvider>(
        builder: (context ,  provider, child) {
          if (provider.isLoading) {
            return CustomLoadingWidget();
          }
          return TabBarView(
            controller: _tabController,
            children: [
              _buildOrdersList(widget.pendingOrders, 0 , provider),
              _buildOrdersList(widget.acceptedOrders, 1, provider),
              _buildOrdersList(widget.receivedOrders, 3, provider),
              _buildOrdersList(widget.rejectedOrders, 2, provider),
            ],
          );
        }
      ),
    );
  }
}
