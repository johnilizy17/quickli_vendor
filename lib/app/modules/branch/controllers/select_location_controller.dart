import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../services/registration_api_service.dart';

class SelectLocationController extends GetxController {
  final _addressService = RegistrationApiService();

  static const _defaultLat = 6.4281;
  static const _defaultLng = 3.4219;

  late double lat;
  late double lng;
  final address = ''.obs;
  final city = ''.obs;
  final isLocating = false.obs;
  final isResolvingAddress = false.obs;
  final markers = <Marker>{}.obs;
  GoogleMapController? mapController;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map
        ? Map<String, dynamic>.from(Get.arguments as Map)
        : <String, dynamic>{};
    lat = (args['lat'] as num?)?.toDouble() ?? _defaultLat;
    lng = (args['lng'] as num?)?.toDouble() ?? _defaultLng;
    address.value = args['address']?.toString() ?? '';
    city.value = args['city']?.toString() ?? '';
    _updateMarker();

    if (args['lat'] == null || args['lng'] == null) {
      getCurrentLocation(showSnackbar: false);
    }
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void onMapTap(LatLng position) {
    lat = position.latitude;
    lng = position.longitude;
    _updateMarker();
    _resolveAddress();
  }

  Future<void> getCurrentLocation({bool showSnackbar = true}) async {
    try {
      isLocating.value = true;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        if (showSnackbar) {
          Get.snackbar(
            'Location unavailable',
            'Enable location permission to use your current position',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      lat = position.latitude;
      lng = position.longitude;
      _updateMarker();
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(lat, lng), 16),
      );
      await _resolveAddress();

      if (showSnackbar) {
        Get.snackbar(
          'Location updated',
          'Current position selected',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (showSnackbar) {
        Get.snackbar(
          'Location error',
          'Could not determine your current position',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isLocating.value = false;
    }
  }

  Future<void> _resolveAddress() async {
    isResolvingAddress.value = true;
    try {
      final response = await _addressService.getAddressByLatLng(
        lat: lat,
        lng: lng,
      );
      final data = response?['data'];
      final source = data is Map ? data : response;

      final resolvedAddress = _firstNonEmpty(source, const [
        'address',
        'formattedAddress',
        'displayName',
      ]);
      final resolvedCity = _firstNonEmpty(source, const [
        'city',
        'town',
        'locality',
      ]);

      address.value = resolvedAddress ?? _coordinateLabel();
      if (resolvedCity != null) city.value = resolvedCity;
      _updateMarker();
    } catch (_) {
      address.value = _coordinateLabel();
      _updateMarker();
    } finally {
      isResolvingAddress.value = false;
    }
  }

  String? _firstNonEmpty(Map? data, List<String> keys) {
    if (data == null) return null;
    for (final key in keys) {
      final value = data[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  String _coordinateLabel() {
    return 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
  }

  void _updateMarker() {
    markers
      ..clear()
      ..add(
        Marker(
          markerId: const MarkerId('branch_location'),
          position: LatLng(lat, lng),
          infoWindow: InfoWindow(title: 'Branch location', snippet: address.value),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
        ),
      );
  }

  void confirm() {
    Get.back(result: {
      'lat': lat,
      'lng': lng,
      'address': address.value,
      'city': city.value,
    });
  }

  @override
  void onClose() {
    mapController?.dispose();
    super.onClose();
  }
}
