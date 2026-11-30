import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/help_support_controller.dart';
import '../../../constants/color_constant.dart';

class HelpSupportDashboardView extends GetView<HelpSupportController> {
  const HelpSupportDashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Load tickets on view open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadTickets(refresh: true);
    });
    
    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Help & support',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quick Help Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ColorConstant.gradientStart,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Image.asset(
                      'asset/img/chat.png',
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Need help right away?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Chat with our team 24/7',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: controller.openChat,
                      icon: Image.asset(
                        'asset/img/message.png',
                        width: 24,
                        height: 24,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: controller.callSupport,
                      icon: Image.asset(
                        'asset/img/call.png',
                        width: 24,
                        height: 24,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Report an Issue
          const Text(
            'Report an issue',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildIssueCard(
                icon: '📦',
                title: 'Order Issue',
                onTap: () => controller.reportIssue('order'),
              ),
              _buildIssueCard(
                icon: '💳',
                title: 'Payment/Payout',
                onTap: () => controller.reportIssue('payment'),
              ),
              _buildIssueCard(
                icon: '🛒',
                title: 'Product Issue',
                onTap: () => controller.reportIssue('product'),
              ),
              _buildIssueCard(
                icon: '⚙️',
                title: 'Technical',
                onTap: () => controller.reportIssue('technical'),
              ),
              _buildIssueCard(
                icon: '👤',
                title: 'Account',
                onTap: () => controller.reportIssue('account'),
              ),
              _buildIssueCard(
                icon: '💬',
                title: 'Other',
                onTap: () => controller.reportIssue('other'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Open Tickets
          const Text(
            'Open tickets',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          Obx(() {
            if (controller.store.isLoading.value && controller.openTickets.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            
            if (controller.openTickets.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'No open tickets',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            }
            
            return Column(
              children: controller.openTickets.map((ticket) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildTicketCard(ticket),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 24),
          
          // Resolved
          const Text(
            'Resolved',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          Obx(() => Column(
            children: controller.resolvedTickets.map((ticket) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTicketCard(ticket),
              );
            }).toList(),
          )),
        ],
      ),
    );
  }

  Widget _buildIssueCard({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketCard(ticket) {
    return InkWell(
      onTap: () => Get.toNamed('/help-support/chat', arguments: ticket),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.subject,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ticket.formattedTicketNumber} · ${ticket.formattedDate}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (ticket.lastMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      ticket.lastMessage!.message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: controller.getStatusColor(ticket.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                controller.getStatusText(ticket.status),
                style: TextStyle(
                  color: controller.getStatusColor(ticket.status),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
