import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/staff_controller.dart';

class ApprovalWorkflowSettingsView extends GetView<StaffController> {
  const ApprovalWorkflowSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Approval Workflow Settings',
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
          const Text(
            'ACTIONS REQUIRING APPROVAL',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey[200]!, width: 1),
            ),
            child: Column(
              children: [
                Obx(() => _buildSwitchTile(
                  'Product price changes',
                  controller.priceChangesRequireApproval.value,
                  (value) =>
                      controller.updateApprovalSetting('priceChanges', value),
                  showBorder: true,
                )),
                Obx(() => _buildSwitchTile(
                  'Bulk product edits',
                  controller.bulkEditsRequireApproval.value,
                  (value) => controller.updateApprovalSetting('bulkEdits', value),
                  showBorder: true,
                )),
                Obx(() => _buildSwitchTile(
                  'Staff role changes',
                  controller.roleChangesRequireApproval.value,
                  (value) =>
                      controller.updateApprovalSetting('roleChanges', value),
                  showBorder: true,
                )),
                Obx(() => _buildSwitchTile(
                  'Promotion creation',
                  controller.promotionCreationRequireApproval.value,
                  (value) => controller.updateApprovalSetting(
                      'promotionCreation', value),
                  showBorder: true,
                )),
                Obx(() => _buildSwitchTile(
                  'Order cancellations > ₦5,000',
                  controller.largeOrderCancellationsRequireApproval.value,
                  (value) => controller.updateApprovalSetting(
                      'largeCancellations', value),
                  showBorder: true,
                )),
                Obx(() => _buildSwitchTile(
                  'Inventory adjustments',
                  controller.inventoryAdjustmentsRequireApproval.value,
                  (value) => controller.updateApprovalSetting(
                      'inventoryAdjustments', value),
                  showBorder: false,
                )),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          const Text(
            'APPROVERS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey[200]!, width: 1),
            ),
            child: Obx(() {
              final approver = controller.selectedApprover.value;
              if (approver == null) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No approver selected'),
                );
              }
              
              return ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF6B46C1),
                  radius: 24,
                  child: Text(
                    approver.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                title: Text(
                  approver.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  approver.role,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                trailing: TextButton(
                  onPressed: _showApproverDialog,
                  child: const Text(
                    'Change',
                    style: TextStyle(
                      color: Color(0xFF6B46C1),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          
          const Text(
            'NOTIFICATIONS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey[200]!, width: 1),
            ),
            child: Column(
              children: [
                Obx(() => _buildSwitchTile(
                  'Notify approver via push',
                  controller.notifyApproverViaPush.value,
                  (value) =>
                      controller.updateApprovalSetting('notifyApprover', value),
                  showBorder: true,
                )),
                Obx(() => _buildSwitchTile(
                  'Notify requester on decision',
                  controller.notifyRequesterOnDecision.value,
                  (value) =>
                      controller.updateApprovalSetting('notifyRequester', value),
                  showBorder: false,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showApproverDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Select Approver'),
        content: SizedBox(
          width: double.maxFinite,
          child: Obx(() => ListView.separated(
                shrinkWrap: true,
                itemCount: controller.staffList.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1),
                itemBuilder: (context, index) {
                  final member = controller.staffList[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF6B46C1),
                      child: Text(
                        member.initials,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    title: Text(member.name),
                    subtitle: Text(member.role),
                    trailing: controller.selectedApprover.value?.id == member.id
                        ? const Icon(Icons.check_circle,
                            color: Color(0xFF6B46C1))
                        : null,
                    onTap: () {
                      controller.setApprover(member.id);
                      Get.back();
                    },
                  );
                },
              )),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool value,
    Function(bool) onChanged, {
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF6B46C1),
            ),
          ],
        ),
      ),
    );
  }
}
