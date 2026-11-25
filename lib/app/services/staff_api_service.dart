import '../constants/api_route.dart';
import 'api_service.dart';

class StaffApiService {
  final ApiService _api = ApiService.to;

  Future<List<Map<String, dynamic>>> getStaffList({
    required String businessId,
    String? search,
  }) async {
    final response = await _api.get(
      ApiRoute.staffList(businessId),
      queryParameters: search != null && search.isNotEmpty
          ? {'search': search}
          : null,
    );
    return asList(response.data);
  }

  Future<Map<String, dynamic>> getStaffDetail({
    required String businessId,
    required String staffId,
  }) async {
    final response = await _api.get(
      ApiRoute.staffDetail(businessId, staffId),
    );
    return asMap(response.data);
  }

  Future<Map<String, dynamic>> inviteStaff({
    required String businessId,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _api.post(
      ApiRoute.staffInvite(businessId),
      data: payload,
    );
    return asMap(response.data);
  }

  Future<Map<String, dynamic>> updateStaff({
    required String businessId,
    required String staffId,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _api.patch(
      ApiRoute.staffUpdate(businessId, staffId),
      data: payload,
    );
    return asMap(response.data);
  }

  Future<Map<String, dynamic>> deleteStaff({
    required String businessId,
    required String staffId,
  }) async {
    final response = await _api.delete(
      ApiRoute.staffDelete(businessId, staffId),
    );
    return asMap(response.data);
  }

  Future<Map<String, dynamic>> resetStaffPassword({
    required String email,
  }) async {
    final response = await _api.post(
      ApiRoute.staffResetPassword,
      data: {'email': email},
    );
    return asMap(response.data);
  }

  Future<List<Map<String, dynamic>>> getOutletStaff({
    required String businessId,
    required String outletId,
    String? search,
  }) async {
    final response = await _api.get(
      ApiRoute.outletStaffList(businessId, outletId),
      queryParameters: search != null && search.isNotEmpty
          ? {'search': search}
          : null,
    );
    return asList(response.data);
  }

  Future<Map<String, dynamic>> assignStaffToOutlet({
    required String businessId,
    required String outletId,
    required String staffId,
    required String role,
  }) async {
    final response = await _api.post(
      ApiRoute.assignStaffToOutlet(businessId, outletId),
      data: {'staffId': staffId, 'role': role},
    );
    return asMap(response.data);
  }

  Future<Map<String, dynamic>> removeStaffFromOutlet({
    required String businessId,
    required String outletId,
    required String staffId,
  }) async {
    final response = await _api.delete(
      ApiRoute.removeStaffFromOutlet(businessId, outletId, staffId),
    );
    return asMap(response.data);
  }

  Future<List<String>> getRoles({required String businessId}) async {
    final response = await _api.get(ApiRoute.getRoles(businessId));
    return asList(response.data)
        .map((item) {
          final value = item['name'] ?? item['role'] ?? item['roleName'];
          return value?.toString() ?? '';
        })
        .where((value) => value.isNotEmpty)
        .toList();
  }

  static dynamic payload(dynamic body) {
    if (body is Map && body['data'] != null) return body['data'];
    return body;
  }

  static List<Map<String, dynamic>> asList(dynamic body) {
    final data = payload(body);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (data is Map) {
      final docs = data['docs'];
      if (docs is List) {
        return docs
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
      return [Map<String, dynamic>.from(data)];
    }
    return <Map<String, dynamic>>[];
  }

  static Map<String, dynamic> asMap(dynamic body) {
    final data = payload(body);
    if (data is List && data.isNotEmpty && data.first is Map) {
      return Map<String, dynamic>.from(data.first as Map);
    }
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }
}
