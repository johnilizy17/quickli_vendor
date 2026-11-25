import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../models/vendor_user.dart';
import '../../../services/registration_api_service.dart';
import '../../../services/staff_api_service.dart';
import '../../../store/outlets_store.dart';

class StaffMember {
  final String id;
  String name;
  String initials;
  String role;
  String phone;
  String email;
  String location;
  List<String> branches;
  String lastActive;
  String status;

  StaffMember({
    required this.id,
    required this.name,
    required this.initials,
    required this.role,
    required this.phone,
    required this.email,
    required this.location,
    required this.branches,
    required this.lastActive,
    required this.status,
  });

  bool get isActive => status == 'active' || status == 'online';
  bool get isInvited => status == 'invited';
  bool get isSuspended => status == 'suspended';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'initials': initials,
        'role': role,
        'phone': phone,
        'email': email,
        'location': location,
        'branches': branches,
        'lastActive': lastActive,
        'status': status,
      };

  factory StaffMember.fromJson(Map<String, dynamic> json) => StaffMember(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        initials: json['initials'] as String? ?? '',
        role: json['role'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        location: json['location'] as String? ?? '',
        branches: _stringList(json['branches']),
        lastActive: json['lastActive'] as String? ?? '',
        status: json['status'] as String? ?? 'active',
      );

  StaffMember copyWith({
    String? name,
    String? initials,
    String? role,
    String? phone,
    String? email,
    String? location,
    List<String>? branches,
    String? lastActive,
    String? status,
  }) {
    return StaffMember(
      id: id,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      location: location ?? this.location,
      branches: branches ?? this.branches,
      lastActive: lastActive ?? this.lastActive,
      status: status ?? this.status,
    );
  }
}

class PendingInvite {
  final String id;
  String name;
  String initials;
  String email;
  String phone;
  String role;
  String? location;
  List<String> branches;
  String invitedDate;

  PendingInvite({
    required this.id,
    required this.name,
    required this.initials,
    required this.email,
    required this.phone,
    required this.role,
    this.location,
    required this.branches,
    required this.invitedDate,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'initials': initials,
        'email': email,
        'phone': phone,
        'role': role,
        'location': location,
        'branches': branches,
        'invitedDate': invitedDate,
      };

  factory PendingInvite.fromJson(Map<String, dynamic> json) => PendingInvite(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        initials: json['initials'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        role: json['role'] as String? ?? '',
        location: json['location'] as String?,
        branches: _stringList(json['branches']),
        invitedDate: json['invitedDate'] as String? ?? '',
      );
}

class StaffActivity {
  final String id;
  final String staffId;
  final String action;
  final String staffName;
  final String role;
  final String location;
  final String details;
  final String? oldValue;
  final String? newValue;
  final String timestamp;

  StaffActivity({
    required this.id,
    required this.staffId,
    required this.action,
    required this.staffName,
    required this.role,
    required this.location,
    required this.details,
    this.oldValue,
    this.newValue,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'staffId': staffId,
        'action': action,
        'staffName': staffName,
        'role': role,
        'location': location,
        'details': details,
        'oldValue': oldValue,
        'newValue': newValue,
        'timestamp': timestamp,
      };

  factory StaffActivity.fromJson(Map<String, dynamic> json) => StaffActivity(
        id: json['id'] as String? ?? '',
        staffId: json['staffId'] as String? ?? '',
        action: json['action'] as String? ?? '',
        staffName: json['staffName'] as String? ?? '',
        role: json['role'] as String? ?? '',
        location: json['location'] as String? ?? '',
        details: json['details'] as String? ?? '',
        oldValue: json['oldValue'] as String?,
        newValue: json['newValue'] as String?,
        timestamp: json['timestamp'] as String? ?? '',
      );
}

class ApprovalRequest {
  final String id;
  String type;
  String title;
  String requestedBy;
  String timestamp;
  String? currentValue;
  String? proposedValue;
  String status;

  ApprovalRequest({
    required this.id,
    required this.type,
    required this.title,
    required this.requestedBy,
    required this.timestamp,
    this.currentValue,
    this.proposedValue,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'requestedBy': requestedBy,
        'timestamp': timestamp,
        'currentValue': currentValue,
        'proposedValue': proposedValue,
        'status': status,
      };

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) => ApprovalRequest(
        id: json['id'] as String? ?? '',
        type: json['type'] as String? ?? '',
        title: json['title'] as String? ?? '',
        requestedBy: json['requestedBy'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
        currentValue: json['currentValue'] as String?,
        proposedValue: json['proposedValue'] as String?,
        status: json['status'] as String? ?? 'pending',
      );

  ApprovalRequest copyWith({String? status, String? timestamp}) => ApprovalRequest(
        id: id,
        type: type,
        title: title,
        requestedBy: requestedBy,
        timestamp: timestamp ?? this.timestamp,
        currentValue: currentValue,
        proposedValue: proposedValue,
        status: status ?? this.status,
      );
}

List<String> _stringList(dynamic value) {
  if (value is List) {
    return value.map((item) => item.toString()).toList();
  }
  if (value is String && value.isNotEmpty) return [value];
  return <String>[];
}

String _initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
  return parts.map((part) => part[0].toUpperCase()).take(2).join();
}

String _normalizePhone(dynamic value) {
  var digits = (value?.toString() ?? '').replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('234') && digits.length > 11) {
    digits = digits.substring(3);
  }
  return digits;
}

String _relativeTime(dynamic value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return 'N/A';
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final difference = DateTime.now().difference(parsed.toLocal());
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
  if (difference.inHours < 24) return '${difference.inHours} h ago';
  if (difference.inDays < 7) return '${difference.inDays} d ago';
  return '${parsed.day}/${parsed.month}/${parsed.year}';
}

class StaffController extends GetxController {
  static const _storageKey = 'staff_api_data_v2';
  static const _purple = Color(0xFF6B46C1);

  final StaffApiService _api = StaffApiService();
  final RegistrationApiService _profileApi = RegistrationApiService();
  final _storage = GetStorage();

  final selectedTab = 'All'.obs;
  final searchQuery = ''.obs;
  final isLoading = false.obs;
  final isDetailLoading = false.obs;
  final error = Rxn<String>();

  final priceChangesRequireApproval = true.obs;
  final bulkEditsRequireApproval = true.obs;
  final roleChangesRequireApproval = true.obs;
  final promotionCreationRequireApproval = false.obs;
  final largeOrderCancellationsRequireApproval = true.obs;
  final inventoryAdjustmentsRequireApproval = false.obs;
  final notifyApproverViaPush = true.obs;
  final notifyRequesterOnDecision = true.obs;

  final selectedApprover = Rx<StaffMember?>(null);

  final staffList = <StaffMember>[].obs;
  final pendingInvites = <PendingInvite>[].obs;
  final staffActivities = <StaffActivity>[].obs;
  final approvalRequests = <ApprovalRequest>[].obs;
  final completedApprovals = <ApprovalRequest>[].obs;

  final roles = <String>[
    'Cashier',
    'Kitchen Staff',
    'Branch Manager',
    'Delivery Coordinator',
  ].obs;

  final branches = <String>[
    'Lekki Phase 1',
    'Victoria Island',
    'Ikeja GRA',
  ].obs;

  final rolePermissions = const <String, List<String>>{
    'Cashier': ['View orders', 'Accept/reject orders', 'View products'],
    'Kitchen Staff': ['View orders', 'Update order status'],
    'Branch Manager': [
      'View orders',
      'Accept/reject orders',
      'Manage staff',
      'View reports',
      'Manage products',
    ],
    'Delivery Coordinator': ['View orders', 'Assign deliveries', 'Track riders'],
  };

  Timer? _searchTimer;

  @override
  void onInit() {
    super.onInit();
    _restore();
    _loadRoles();
    _loadBranches();
    loadStaffData();
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    super.onClose();
  }

  String get _businessId {
    final fromUser = VendorUser.businessId.value;
    if (fromUser.isNotEmpty) return fromUser;
    if (Get.isRegistered<OutletsStore>()) {
      final fromStore = OutletsStore.to.businessId.value;
      if (fromStore.isNotEmpty) return fromStore;
    }
    return '';
  }

  Future<String> _ensureBusinessId() async {
    final current = _businessId;
    if (current.isNotEmpty) return current;

    try {
      final profile = await _profileApi.getVendorBusiness();
      final body = profile?['data'] is Map ? profile!['data'] as Map : profile;
      final id = body?['_id']?.toString() ?? body?['id']?.toString() ?? '';
      if (id.isNotEmpty) {
        VendorUser.businessId.value = id;
        if (Get.isRegistered<OutletsStore>()) OutletsStore.to.initialize(id);
      }
      return id;
    } catch (_) {
      return '';
    }
  }

  void _restore() {
    final saved = _storage.read(_storageKey);
    if (saved is Map) {
      try {
        staffList.value = _mapList(saved['staff']).map(StaffMember.fromJson).toList();
        pendingInvites.value =
            _mapList(saved['invites']).map(PendingInvite.fromJson).toList();
        staffActivities.value =
            _mapList(saved['activities']).map(StaffActivity.fromJson).toList();
        approvalRequests.value =
            _mapList(saved['approvals']).map(ApprovalRequest.fromJson).toList();
        completedApprovals.value = _mapList(saved['completedApprovals'])
            .map(ApprovalRequest.fromJson)
            .toList();

        final settings = saved['settings'];
        if (settings is Map) {
          priceChangesRequireApproval.value =
              settings['priceChanges'] as bool? ?? true;
          bulkEditsRequireApproval.value = settings['bulkEdits'] as bool? ?? true;
          roleChangesRequireApproval.value =
              settings['roleChanges'] as bool? ?? true;
          promotionCreationRequireApproval.value =
              settings['promotionCreation'] as bool? ?? false;
          largeOrderCancellationsRequireApproval.value =
              settings['largeCancellations'] as bool? ?? true;
          inventoryAdjustmentsRequireApproval.value =
              settings['inventoryAdjustments'] as bool? ?? false;
          notifyApproverViaPush.value = settings['notifyApprover'] as bool? ?? true;
          notifyRequesterOnDecision.value =
              settings['notifyRequester'] as bool? ?? true;
        }

        final approverId = saved['approverId'] as String?;
        if (approverId != null && approverId.isNotEmpty) {
          selectedApprover.value = getStaffById(approverId);
        }
        if (approvalRequests.isEmpty && completedApprovals.isEmpty) {
          _seedApprovals();
        }
        return;
      } catch (_) {
        _seedApprovals();
        return;
      }
    }
    _seedApprovals();
  }

  List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return <Map<String, dynamic>>[];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  void _seedApprovals() {
    approvalRequests.value = [
      ApprovalRequest(
        id: '1',
        type: 'price_change',
        title: 'Price change: Jollof Rice',
        requestedBy: 'Emeka Nwosu',
        timestamp: '2 hours ago',
        currentValue: '₦1,800',
        proposedValue: '₦2,100',
        status: 'pending',
      ),
      ApprovalRequest(
        id: '2',
        type: 'promotion',
        title: 'New promotion: Lunch Deal',
        requestedBy: 'Fatima Bello',
        timestamp: '4 hours ago',
        status: 'pending',
      ),
      ApprovalRequest(
        id: '3',
        type: 'role_change',
        title: 'Staff role change: Chidi Osei',
        requestedBy: 'Adaeze Okonkwo',
        timestamp: 'Yesterday',
        status: 'pending',
      ),
    ];
    completedApprovals.clear();
    _syncApprover();
    _persist();
  }

  void _persist() {
    _storage.write(_storageKey, {
      'staff': staffList.map((member) => member.toJson()).toList(),
      'invites': pendingInvites.map((invite) => invite.toJson()).toList(),
      'activities': staffActivities.map((activity) => activity.toJson()).toList(),
      'approvals':
          approvalRequests.map((request) => request.toJson()).toList(),
      'completedApprovals':
          completedApprovals.map((request) => request.toJson()).toList(),
      'settings': {
        'priceChanges': priceChangesRequireApproval.value,
        'bulkEdits': bulkEditsRequireApproval.value,
        'roleChanges': roleChangesRequireApproval.value,
        'promotionCreation': promotionCreationRequireApproval.value,
        'largeCancellations': largeOrderCancellationsRequireApproval.value,
        'inventoryAdjustments': inventoryAdjustmentsRequireApproval.value,
        'notifyApprover': notifyApproverViaPush.value,
        'notifyRequester': notifyRequesterOnDecision.value,
      },
      'approverId': selectedApprover.value?.id,
    });
  }

  Future<void> _loadRoles() async {
    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) return;
    try {
      final fetched = await _api.getRoles(businessId: businessId);
      if (fetched.isNotEmpty) roles.value = fetched;
    } catch (_) {}
  }

  Future<void> _loadBranches() async {
    if (!Get.isRegistered<OutletsStore>()) return;
    final store = OutletsStore.to;
    if (store.outlets.isEmpty) await store.refreshOutlets();
    final names = store.outlets
        .map((outlet) => outlet['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
    if (names.isNotEmpty) branches.value = names;
  }

  String _outletName(String outletId) {
    if (outletId.isEmpty || !Get.isRegistered<OutletsStore>()) return '';
    final outlet = OutletsStore.to.outlets.firstWhere(
      (item) => item['_id']?.toString() == outletId,
      orElse: () => <String, dynamic>{},
    );
    return outlet['name']?.toString() ?? '';
  }

  String? _outletIdFor(String outletName) {
    if (!Get.isRegistered<OutletsStore>()) return null;
    final outlet = OutletsStore.to.outlets.firstWhere(
      (item) => item['name']?.toString() == outletName,
      orElse: () => <String, dynamic>{},
    );
    return outlet['_id']?.toString();
  }

  StaffMember _staffFromApi(Map<String, dynamic> row) {
    final name = (row['fullName'] ?? row['name'] ?? '').toString();
    final outletId = (row['outletId'] ?? '').toString();
    final outletName = _outletName(outletId);
    final branchesForStaff =
        outletName.isEmpty ? _stringList(row['branches']) : <String>[outletName];
    var status = (row['status'] ?? 'active').toString().toLowerCase();
    if (status == 'online') status = 'active';
    final location = outletName.isNotEmpty
        ? outletName
        : (row['location']?.toString() ?? branchesForStaff.firstOrNull ?? '');

    return StaffMember(
      id: (row['_id'] ?? row['id'] ?? '').toString(),
      name: name,
      initials: _initialsOf(name),
      role: (row['role'] ?? '').toString(),
      phone: _normalizePhone(row['phone']),
      email: (row['email'] ?? '').toString(),
      location: location,
      branches: branchesForStaff,
      lastActive: _relativeTime(
        row['lastLogin'] ?? row['joinedAt'] ?? row['updatedAt'] ?? row['createdAt'],
      ),
      status: status,
    );
  }

  void _syncPendingInvites() {
    pendingInvites.value = staffList.where((member) => member.isInvited).map(
      (member) => PendingInvite(
        id: member.id,
        name: member.name,
        initials: member.initials,
        email: member.email,
        phone: member.phone,
        role: member.role,
        location: member.location.isEmpty ? null : member.location,
        branches: List<String>.from(member.branches),
        invitedDate: member.lastActive,
      ),
    ).toList();
  }

  void _syncApprover() {
    final current = selectedApprover.value;
    if (current != null) {
      final updated = getStaffById(current.id);
      if (updated != null) {
        selectedApprover.value = updated;
        return;
      }
    }
    final active = staffList.firstWhereOrNull((member) => member.isActive);
    selectedApprover.value = active ?? (staffList.isNotEmpty ? staffList.first : null);
  }

  Future<void> loadStaffData() async {
    isLoading.value = true;
    error.value = null;

    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) {
      error.value = 'Business information is not available';
      isLoading.value = false;
      return;
    }

    try {
      final rows = await _api.getStaffList(
        businessId: businessId,
        search: searchQuery.value.trim(),
      );
      staffList.value = rows.map(_staffFromApi).toList();
      _syncPendingInvites();
      _syncApprover();
      _persist();
    } catch (e) {
      error.value = _messageOf(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshStaffData() => loadStaffData();

  Future<void> loadStaffDetail(String staffId) async {
    final local = getStaffById(staffId);
    if (local != null) return;

    isDetailLoading.value = true;
    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) {
      isDetailLoading.value = false;
      return;
    }

    try {
      final row = await _api.getStaffDetail(
        businessId: businessId,
        staffId: staffId,
      );
      if (row.isEmpty) return;
      final member = _staffFromApi(row);
      final index = staffList.indexWhere((item) => item.id == member.id);
      if (index == -1) {
        staffList.insert(0, member);
      } else {
        staffList[index] = member;
      }
      _syncPendingInvites();
      _syncApprover();
      _persist();
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
    } finally {
      isDetailLoading.value = false;
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 500), loadStaffData);
  }

  List<StaffMember> get filteredStaff {
    var filtered = staffList.toList();

    if (selectedTab.value == 'Active') {
      filtered = filtered.where((member) => member.isActive).toList();
    } else if (selectedTab.value == 'Suspended') {
      filtered = filtered.where((member) => member.isSuspended).toList();
    }

    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.trim().toLowerCase();
      filtered = filtered
          .where((member) =>
              member.name.toLowerCase().contains(query) ||
              member.role.toLowerCase().contains(query) ||
              member.email.toLowerCase().contains(query))
          .toList();
    }

    return filtered;
  }

  int get totalStaffCount => staffList.length;
  int get activeStaffCount => staffList.where((member) => member.isActive).length;
  int get suspendedStaffCount =>
      staffList.where((member) => member.isSuspended).length;
  int get pendingInvitesCount => pendingInvites.length;
  int get pendingApprovalsCount => approvalRequests.length;
  int get completedApprovalsCount => completedApprovals.length;

  void changeTab(String tab) => selectedTab.value = tab;

  StaffMember? getStaffById(String id) {
    final local = staffList.firstWhereOrNull((member) => member.id == id);
    if (local != null) return local;
    return selectedApprover.value?.id == id ? selectedApprover.value : null;
  }

  List<StaffActivity> getStaffActivities(String staffId) {
    return staffActivities.where((activity) => activity.staffId == staffId).toList();
  }

  void _addActivity(StaffMember member, String action, {String? oldValue, String? newValue}) {
    staffActivities.insert(
      0,
      StaffActivity(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        staffId: member.id,
        action: action,
        staffName: member.name,
        role: member.role,
        location: member.location,
        details: '',
        oldValue: oldValue,
        newValue: newValue,
        timestamp: 'Just now',
      ),
    );
  }

  Future<bool> _assignBranches(
    String staffId,
    List<String> branchNames,
    String role,
  ) async {
    final businessId = _businessId;
    if (businessId.isEmpty) return true;

    try {
      for (final branch in branchNames) {
        final outletId = _outletIdFor(branch);
        if (outletId == null || outletId.isEmpty) continue;
        await _api.assignStaffToOutlet(
          businessId: businessId,
          outletId: outletId,
          staffId: staffId,
          role: role,
        );
      }
      return true;
    } catch (e) {
      _snackbar('Branch assignment', _messageOf(e), isError: true);
      return false;
    }
  }

  Future<void> _removeBranches(
    String staffId,
    List<String> branchNames,
  ) async {
    final businessId = _businessId;
    if (businessId.isEmpty) return;

    for (final branch in branchNames) {
      final outletId = _outletIdFor(branch);
      if (outletId == null || outletId.isEmpty) continue;
      try {
        await _api.removeStaffFromOutlet(
          businessId: businessId,
          outletId: outletId,
          staffId: staffId,
        );
      } catch (_) {}
    }
  }

  Future<bool> inviteStaff({
    required String name,
    required String phone,
    required String email,
    required String role,
    required List<String> branches,
  }) async {
    if (staffList.any((member) =>
        member.email.toLowerCase() == email.toLowerCase() ||
        member.phone == phone)) {
      _snackbar('Already exists', 'A staff member with these details already exists', isError: true);
      return false;
    }
    if (pendingInvites.any((invite) =>
        invite.email.toLowerCase() == email.toLowerCase() ||
        invite.phone == phone)) {
      _snackbar('Already invited', 'An invite is already pending for these details', isError: true);
      return false;
    }

    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) {
      _snackbar('Error', 'Business information is not available', isError: true);
      return false;
    }

    try {
      final response = await _api.inviteStaff(
        businessId: businessId,
        payload: {
          'fullName': name.trim(),
          'email': email.trim(),
          'role': role,
          'phone': phone.trim(),
        },
      );
      final created = StaffApiService.asMap(response);
      final staffId = (created['_id'] ?? created['id'] ?? '').toString();
      if (staffId.isNotEmpty && branches.isNotEmpty) {
        await _assignBranches(staffId, branches, role);
      }
      selectedTab.value = 'All';
      searchQuery.value = '';
      await loadStaffData();
      _snackbar('Success', _apiMessage(response));
      return true;
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
      return false;
    }
  }

  Future<void> resendInvite(String inviteId) async {
    final invite = pendingInvites.firstWhereOrNull((item) => item.id == inviteId);
    if (invite == null) return;
    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) return;

    try {
      final response = await _api.inviteStaff(
        businessId: businessId,
        payload: {
          'fullName': invite.name,
          'email': invite.email,
          'role': invite.role,
          'phone': invite.phone,
        },
      );
      await loadStaffData();
      _snackbar('Success', _apiMessage(response));
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
    }
  }

  Future<void> cancelInvite(String inviteId) async {
    final invite = pendingInvites.firstWhereOrNull((item) => item.id == inviteId);
    if (invite == null) return;
    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) return;

    try {
      final response = await _api.deleteStaff(
        businessId: businessId,
        staffId: invite.id,
      );
      await loadStaffData();
      _snackbar('Success', _apiMessage(response));
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
    }
  }

  Future<bool> updateStaff({
    required String id,
    required String name,
    required String phone,
    required String email,
    required String role,
    required List<String> branches,
  }) async {
    final member = getStaffById(id);
    if (member == null) return false;
    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) return false;

    final payload = <String, dynamic>{
      'fullName': name.trim(),
      'role': role,
      'phone': phone.trim(),
    };

    try {
      final response = await _api.updateStaff(
        businessId: businessId,
        staffId: id,
        payload: payload,
      );
      final removed = member.branches
          .where((branch) => !branches.contains(branch))
          .toList();
      if (removed.isNotEmpty) await _removeBranches(id, removed);
      final added = branches
          .where((branch) => !member.branches.contains(branch))
          .toList();
      if (added.isNotEmpty) await _assignBranches(id, added, role);

      final updated = member.copyWith(
        name: name.trim(),
        initials: _initialsOf(name),
        phone: phone.trim(),
        email: email.trim(),
        role: role,
        branches: List<String>.from(branches),
        location: branches.isEmpty ? member.location : branches.first,
        lastActive: 'Just now',
      );
      final index = staffList.indexWhere((item) => item.id == id);
      if (index != -1) staffList[index] = updated;
      if (selectedApprover.value?.id == id) selectedApprover.value = updated;
      _addActivity(updated, 'Updated staff details');
      _syncPendingInvites();
      _persist();
      _snackbar('Success', _apiMessage(response));
      return true;
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
      return false;
    }
  }

  Future<bool> removeStaff(String id) async {
    final member = getStaffById(id);
    if (member == null) return false;
    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) return false;

    try {
      final response = await _api.deleteStaff(
        businessId: businessId,
        staffId: id,
      );
      staffList.removeWhere((item) => item.id == id);
      staffActivities.removeWhere((activity) => activity.staffId == id);
      _syncPendingInvites();
      if (selectedApprover.value?.id == id) {
        _syncApprover();
      }
      _persist();
      _snackbar('Success', _apiMessage(response));
      return true;
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
      return false;
    }
  }

  Future<void> setStaffSuspended(String id, bool suspended) async {
    final member = getStaffById(id);
    if (member == null || member.isSuspended == suspended) return;
    final businessId = await _ensureBusinessId();
    if (businessId.isEmpty) return;

    try {
      final response = await _api.updateStaff(
        businessId: businessId,
        staffId: id,
        payload: {'status': suspended ? 'suspended' : 'active'},
      );
      final updated = member.copyWith(
        status: suspended ? 'suspended' : 'active',
        lastActive: 'Just now',
      );
      final index = staffList.indexWhere((item) => item.id == id);
      if (index != -1) staffList[index] = updated;
      if (selectedApprover.value?.id == id) selectedApprover.value = updated;
      _addActivity(updated, suspended ? 'Staff suspended' : 'Staff activated');
      _syncPendingInvites();
      _persist();
      _snackbar('Success', _apiMessage(response));
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
    }
  }

  Future<void> resetStaffPassword(String id) async {
    final member = getStaffById(id);
    if (member == null) return;

    try {
      final response = await _api.resetStaffPassword(email: member.email);
      _addActivity(member, 'Reset staff password', newValue: 'Reset link sent');
      _persist();
      _snackbar('Success', _apiMessage(response));
    } catch (e) {
      _snackbar('Error', _messageOf(e), isError: true);
    }
  }

  void approveRequest(String requestId) => _decideRequest(requestId, true);

  void rejectRequest(String requestId) => _decideRequest(requestId, false);

  void _decideRequest(String requestId, bool approved) {
    final index = approvalRequests.indexWhere((item) => item.id == requestId);
    if (index == -1) return;
    final request = approvalRequests.removeAt(index);
    completedApprovals.insert(
      0,
      request.copyWith(
        status: approved ? 'approved' : 'rejected',
        timestamp: 'Just now',
      ),
    );
    _persist();
    _snackbar(
      approved ? 'Approved' : 'Rejected',
      approved ? 'Request approved successfully' : 'Request rejected',
    );
  }

  void setApprover(String staffId) {
    final member = getStaffById(staffId);
    if (member == null) return;
    selectedApprover.value = member;
    _persist();
    _snackbar('Success', '${member.name} is now the approver');
  }

  void updateApprovalSetting(String key, bool value) {
    switch (key) {
      case 'priceChanges':
        priceChangesRequireApproval.value = value;
        break;
      case 'bulkEdits':
        bulkEditsRequireApproval.value = value;
        break;
      case 'roleChanges':
        roleChangesRequireApproval.value = value;
        break;
      case 'promotionCreation':
        promotionCreationRequireApproval.value = value;
        break;
      case 'largeCancellations':
        largeOrderCancellationsRequireApproval.value = value;
        break;
      case 'inventoryAdjustments':
        inventoryAdjustmentsRequireApproval.value = value;
        break;
      case 'notifyApprover':
        notifyApproverViaPush.value = value;
        break;
      case 'notifyRequester':
        notifyRequesterOnDecision.value = value;
        break;
    }
    _persist();
  }

  String _messageOf(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final message =
            data['message'] ?? data['error'] ?? data['detail'] ?? data['msg'];
        if (message != null) return message.toString();
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          return errors.values.first.toString();
        }
      }
      return error.message ?? 'Request failed';
    }
    return error.toString();
  }

  String _apiMessage(dynamic body) {
    if (body is Map) {
      final message = body['message'];
      if (message != null) return message.toString();
    }
    return 'Success';
  }

  void _snackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? const Color(0xFFE5484D) : _purple,
      colorText: const Color(0xFFFFFFFF),
    );
  }
}
