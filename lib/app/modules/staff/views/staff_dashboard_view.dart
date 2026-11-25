import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../controllers/staff_controller.dart';

class StaffDashboardView extends GetView<StaffController> {
  const StaffDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Staff Dashboard',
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
          Obx(() => _buildSummary()),
          const SizedBox(height: 20),
          const Text(
            'MANAGE STAFF',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Obx(() => _buildMenuItem(
                'Staff List',
                Icons.people_outline,
                controller.totalStaffCount,
                () => Get.toNamed(Routes.STAFF_LIST),
              )),
          const SizedBox(height: 12),
          Obx(() => _buildMenuItem(
                'Invite Staff',
                Icons.person_add_alt_1_outlined,
                0,
                () => Get.toNamed(Routes.INVITE_STAFF),
              )),
          const SizedBox(height: 12),
          Obx(() => _buildMenuItem(
                'Pending Staff Invites',
                Icons.mail_outline,
                controller.pendingInvitesCount,
                () => Get.toNamed(Routes.PENDING_STAFF_INVITES),
              )),
          const SizedBox(height: 12),
          Obx(() => _buildMenuItem(
                'Approval Workflow Settings',
                Icons.settings_outlined,
                0,
                () => Get.toNamed(Routes.APPROVAL_WORKFLOW_SETTINGS),
              )),
          const SizedBox(height: 12),
          Obx(() => _buildMenuItem(
                'Staff Action Approval Queue',
                Icons.fact_check_outlined,
                controller.pendingApprovalsCount,
                () => Get.toNamed(Routes.APPROVAL_QUEUE),
              )),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _buildSummaryCard(
          'Total Staff',
          '${controller.totalStaffCount}',
          Icons.people_outline,
          const Color(0xFF6B46C1),
        ),
        _buildSummaryCard(
          'Active Now',
          '${controller.activeStaffCount}',
          Icons.online_prediction_outlined,
          Colors.green,
        ),
        _buildSummaryCard(
          'Pending Invites',
          '${controller.pendingInvitesCount}',
          Icons.mail_outline,
          Colors.orange,
        ),
        _buildSummaryCard(
          'Approvals Due',
          '${controller.pendingApprovalsCount}',
          Icons.approval_outlined,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    String title,
    IconData icon,
    int count,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF6B46C1)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (count > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B46C1).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Color(0xFF6B46C1),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
