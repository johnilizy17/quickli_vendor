import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/staff_controller.dart';
import '../../../routes/app_pages.dart';

class EditStaffView extends StatefulWidget {
  const EditStaffView({super.key});

  @override
  State<EditStaffView> createState() => _EditStaffViewState();
}

class _EditStaffViewState extends State<EditStaffView> {
  final controller = Get.find<StaffController>();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  late final String _staffId;
  late String _selectedRole;
  late final List<String> _selectedBranches;
  String? _branchError;

  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    final staffId = arguments is String
        ? arguments
        : (arguments is Map ? arguments['id']?.toString() : null);
    _staffId = staffId ?? '';
    final staff = controller.getStaffById(_staffId);
    _nameController.text = staff?.name ?? '';
    _phoneController.text = staff?.phone ?? '';
    _emailController.text = staff?.email ?? '';
    _selectedRole = staff?.role ?? controller.roles.first;
    _selectedBranches = List<String>.from(staff?.branches ?? <String>[]);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final staff = controller.getStaffById(_staffId);
    if (staff == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Staff')),
        body: const Center(child: Text('Staff not found')),
      );
    }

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
          'Edit Staff',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Full Name',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Full name is required';
                }
                if (value.trim().length < 3) return 'Enter at least 3 characters';
                return null;
              },
              decoration: _inputDecoration('e.g. Ngozi Eze'),
            ),
            const SizedBox(height: 20),
            const Text('Phone Number',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 80,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text('+234', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
                      if (digits.isEmpty) return 'Phone number is required';
                      if (digits.length < 10) return 'Enter a valid phone number';
                      return null;
                    },
                    decoration: _inputDecoration('0801 234 5678'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Email Address',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Email address is required';
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(email)) return 'Enter a valid email address';
                return null;
              },
              decoration: _inputDecoration('staff@example.com'),
            ),
            const SizedBox(height: 20),
            const Text('Role',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                ),
                items: controller.roles
                    .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedRole = value ?? _selectedRole),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => _confirmRemove(staff.name),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Remove Staff',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'BRANCH ASSIGNMENT',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            ...controller.branches.map((branch) => CheckboxListTile(
                  value: _selectedBranches.contains(branch),
                  onChanged: (checked) {
                    setState(() {
                      _branchError = null;
                      if (checked == true) {
                        _selectedBranches.add(branch);
                      } else {
                        _selectedBranches.remove(branch);
                      }
                    });
                  },
                  title: Text(branch),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: const Color(0xFF6B46C1),
                  contentPadding: EdgeInsets.zero,
                )),
            if (_branchError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _branchError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 24),
            const Text(
              'PERMISSION PREVIEW',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6B46C1).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_selectedRole Permissions',
                    style: const TextStyle(
                      color: Color(0xFF6B46C1),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...(controller.rolePermissions[_selectedRole] ?? []).map(
                    (permission) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.check,
                              color: Color(0xFF6B46C1), size: 16),
                          const SizedBox(width: 8),
                          Text(
                            permission,
                            style: TextStyle(color: Colors.grey[800], fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save changes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Color(0xFF6B46C1)),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBranches.isEmpty) {
      setState(() => _branchError = 'Select at least one branch');
      return;
    }

    final saved = await controller.updateStaff(
      id: _staffId,
      name: _nameController.text.trim(),
      phone: _phoneController.text.replaceAll(RegExp(r'\D'), ''),
      email: _emailController.text.trim(),
      role: _selectedRole,
      branches: _selectedBranches.toList(),
    );
    if (saved) Get.back();
  }

  void _confirmRemove(String name) {
    Get.dialog(
      AlertDialog(
        title: const Text('Remove Staff'),
        content: Text('Are you sure you want to remove $name?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final removed = await controller.removeStaff(_staffId);
              if (!removed) return;
              Get.until((route) =>
                  route.isFirst ||
                  route.settings.name == Routes.STAFF_LIST ||
                  route.settings.name == Routes.STAFF_DASHBOARD);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
