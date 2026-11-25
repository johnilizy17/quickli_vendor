import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../models/place_suggestion.dart';
import '../models/place_details.dart';
import 'api_service.dart';

class AddressService {
  // Use Get.find to get the existing ApiService instance
  ApiService get _apiService => Get.find<ApiService>();

  /// Search for address suggestions using Quickli's backend API
  Future<List<PlaceSuggestion>> autoCompleteAddress({
    required String query,
    String? state,
    String? country,
  }) async {
    try {
      // Build query string
      String queryString = 'query=$query';
      
      if (state != null && state.isNotEmpty) {
        queryString += '&state=${Uri.encodeComponent(state)}';
      }
      
      if (country != null && country.isNotEmpty) {
        queryString += '&country=${Uri.encodeComponent(country)}';
      }
      
      final endpoint = '/maps/autocomplete?$queryString';
      
      final response = await _apiService.get(endpoint);
      
      if (response.data['status'] == 'success' && response.data['data'] != null) {
        final List<dynamic> data = response.data['data'];
        return data.map((item) => PlaceSuggestion.fromMap(item)).toList();
      }
      
      return [];
    } catch (e) {
      print('[ADDRESS_SERVICE] Error in autoCompleteAddress: $e');
      return [];
    }
  }

  /// Get detailed place information by place ID
  Future<PlaceDetails?> getPlaceDetails(String placeId) async {
    try {
      final endpoint = '/maps/place-details/$placeId';
      
      final response = await _apiService.get(endpoint);
      
      if (response.data['status'] == 'success' && response.data['data'] != null) {
        return PlaceDetails.fromMap(response.data['data']);
      }
      
      return null;
    } catch (e) {
      print('[ADDRESS_SERVICE] Error in getPlaceDetails: $e');
      return null;
    }
  }

  /// Get address from coordinates (reverse geocoding)
  Future<Map<String, dynamic>> getAddressFromLatLng({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final endpoint = '/maps/geocode?lat=$latitude&lng=$longitude';
      
      final response = await _apiService.get(endpoint);
      
      if (response.data['status'] == 'success' && response.data['data'] != null) {
        return response.data['data'];
      }
      
      return {};
    } catch (e) {
      print('[ADDRESS_SERVICE] Error in getAddressFromLatLng: $e');
      return {};
    }
  }
}
