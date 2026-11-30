import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quickli_vendor/app/constants/color_constant.dart';
import '../../../routes/app_pages.dart';

class StaffDashboardView extends StatelessWidget {
  const StaffDashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: ColorConstant.borderColor, width: 1),
            ),
            child: Column(
              children: [
                _buildMenuItem(
                  title: 'Staff List',
                  subtitle: 'View and manage all staff members',
                  icon: Icons.people_outline,
                  onTap: () => Get.toNamed(Routes.STAFF_LIST),
                  showBorder: true,
                ),
                _buildMenuItem(
                  title: 'Invite Staff',
                  subtitle: 'Send invitation to new staff members',
                  icon: Icons.person_add_outlined,
                  onTap: () => Get.toNamed(Routes.INVITE_STAFF),
                  showBorder: true,
                ),
                _buildMenuItem(
                  title: 'Pending Staff Invites',
                  subtitle: 'View all pending staff invitations',
                  icon: Icons.pending_actions_outlined,
                  onTap: () => Get.toNamed(Routes.PENDING_STAFF_INVITES),
                  showBorder: true,
                ),
                _buildMenuItem(
                  title: 'Approval Workflow Settings',
                  subtitle: 'Configure approval requirements',
                  icon: Icons.settings_outlined,
                  onTap: () => Get.toNamed(Routes.APPROVAL_WORKFLOW_SETTINGS),
                  showBorder: true,
                ),
                _buildMenuItem(
                  title: 'Staff Action Approval Queue',
                  subtitle: 'Review pending approval requests',
                  icon: Icons.approval_outlined,
                  onTap: () => Get.toNamed(Routes.APPROVAL_QUEUE),
                  showBorder: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required bool showBorder,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: showBorder
            ? Border(
                bottom: BorderSide(
                  color: Colors.grey[200]!,
                  width: 1,
                ),
              )
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Colors.grey[400],
          size: 24,
        ),
        onTap: onTap,
      ),
    );
  }
}