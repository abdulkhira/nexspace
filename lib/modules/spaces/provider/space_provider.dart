import 'package:flutter/material.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/space/space_model.dart';

class SpaceProvider extends ChangeNotifier {
  final DioClient _api = DioClient();
  
  List<SpaceModel> _spaces = [];
  SpaceModel? _selectedSpace;
  bool _isLoading = false;
  String? _error;
  List<String> _allSpaceTypes = [
    'Cafe Connect',
    'Hot Desk',
    'Meeting Room',
    'Dedicated Desk',
    'Shared Office',
  ];
  
  // Getters
  List<SpaceModel> get spaces => _spaces;
  SpaceModel? get selectedSpace => _selectedSpace;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<String> get allSpaceTypes => _allSpaceTypes;
  
  // Fetch nearby spaces
  Future<void> fetchSpaces({
    required String uid,
    required double lat,
    required double lng,
    double distanceKm = 50,
    String? spaceType,
    List<String>? spaceTypes,
    int? minCapacity,
    bool? wifi,
    bool? power,
    bool? dayPass,
    bool? meetingRooms,
    String? noise,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.browseSpaces}",
        data: {
          'uid': uid,
          'lats': lat.toString(),
          'longs': lng.toString(),
          'distance_km': distanceKm,
          if (spaceType != null) 'space_type': spaceType,
          if (spaceTypes != null && spaceTypes.isNotEmpty) 'space_types': spaceTypes,
          if (minCapacity != null && minCapacity > 0) 'min_capacity': minCapacity,
          if (wifi == true) 'wifi': 1,
          if (power == true) 'power': 1,
          if (dayPass == true) 'day_pass': 1,
          if (meetingRooms == true) 'meeting_rooms': 1,
          if (noise != null && noise != 'Any') 'noise': noise,
        },
      );
      
      // Debug: print response type and data
      print('=== Spaces API Response ===');
      print('Response data type: ${response.data.runtimeType}');
      print('Response data: ${response.data}');
      
      if (response.data is String) {
        _error = 'API Error: ${response.data}';
      } else if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        if (data['Result'] == true) {
          final spaceResponse = SpaceResponse.fromJson(data);
          _spaces = spaceResponse.spaceList ?? [];
          
          final fetchedTypes = _spaces
              .map((s) => s.spaceType?.name)
              .whereType<String>()
              .toList();
          final updatedSet = _allSpaceTypes.toSet()..addAll(fetchedTypes);
          _allSpaceTypes = updatedSet.toList();
          
          // Sort by distance
          _spaces.sort((a, b) {
            final aDist = a.distanceKm ?? double.infinity;
            final bDist = b.distanceKm ?? double.infinity;
            return aDist.compareTo(bDist);
          });
        } else {
          _error = data['ResponseMsg'] ?? 'Failed to load spaces';
        }
      } else {
        _error = 'Unexpected response format: ${response.data.runtimeType}';
      }
    } catch (e, stackTrace) {
      print('=== Spaces API Error ===');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      _error = 'Error loading spaces: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Get space details
  Future<void> getSpaceDetails({
    required String uid,
    required int spaceId,
    required double lat,
    required double lng,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.spaceDetails}",
        data: {
          'uid': uid,
          'space_id': spaceId,
          'lats': lat.toString(),
          'longs': lng.toString(),
        },
      );
      
      if (response.data['Result'] == true) {
        final spaceResponse = SpaceResponse.fromJson(response.data);
        _selectedSpace = spaceResponse.spaceDetails;
      } else {
        _error = response.data['ResponseMsg'] ?? 'Failed to load space details';
      }
    } catch (e) {
      _error = 'Error loading space details: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Check if user can enter space
  Future<Map<String, dynamic>> checkSpaceAccess({
    required String uid,
    required int spaceId,
    required double lat,
    required double lng,
  }) async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.checkSpaceAccess}",
        data: {
          'uid': uid,
          'space_id': spaceId,
          'lats': lat.toString(),
          'longs': lng.toString(),
        },
      );
      
      return {
        'canEnter': response.data['CanEnter'] ?? false,
        'distance': response.data['DistanceMeters'] ?? 0,
        'allowedRadius': response.data['AllowedRadiusMeters'] ?? 0,
        'message': response.data['ResponseMsg'] ?? '',
      };
    } catch (e) {
      return {
        'canEnter': false,
        'distance': 0,
        'allowedRadius': 0,
        'message': 'Error checking access: $e',
      };
    }
  }
  
  // Enter space
  Future<bool> enterSpace({
    required String uid,
    required int spaceId,
    required double lat,
    required double lng,
  }) async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.enterSpace}",
        data: {
          'uid': uid,
          'space_id': spaceId,
          'lats': lat.toString(),
          'longs': lng.toString(),
        },
      );
      
      if (response.data['Result'] == true) {
        // Update selected space to show user is inside
        if (_selectedSpace != null && _selectedSpace!.spaceId == spaceId) {
          _selectedSpace = SpaceModel(
            spaceId: _selectedSpace!.spaceId,
            title: _selectedSpace!.title,
            description: _selectedSpace!.description,
            location: _selectedSpace!.location,
            lat: _selectedSpace!.lat,
            lng: _selectedSpace!.lng,
            radiusMeters: _selectedSpace!.radiusMeters,
            capacity: _selectedSpace!.capacity,
            currentUsersCount: (_selectedSpace!.currentUsersCount ?? 0) + 1,
            status: _selectedSpace!.status,
            banner: _selectedSpace!.banner,
            spaceType: _selectedSpace!.spaceType,
            distanceKm: _selectedSpace!.distanceKm,
            isUserInside: true,
            canEnter: true,
            userDistanceMeters: _selectedSpace!.userDistanceMeters,
            startTime: _selectedSpace!.startTime,
            endTime: _selectedSpace!.endTime,
            dynamicFields: _selectedSpace!.dynamicFields,
          );
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  
  // Exit space
  Future<bool> exitSpace({
    required String uid,
    required int spaceId,
  }) async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.exitSpace}",
        data: {
          'uid': uid,
          'space_id': spaceId,
        },
      );
      
      if (response.data['Result'] == true) {
        // Update selected space to show user is outside
        if (_selectedSpace != null && _selectedSpace!.spaceId == spaceId) {
          _selectedSpace = SpaceModel(
            spaceId: _selectedSpace!.spaceId,
            title: _selectedSpace!.title,
            description: _selectedSpace!.description,
            location: _selectedSpace!.location,
            lat: _selectedSpace!.lat,
            lng: _selectedSpace!.lng,
            radiusMeters: _selectedSpace!.radiusMeters,
            capacity: _selectedSpace!.capacity,
            currentUsersCount: (_selectedSpace!.currentUsersCount ?? 1) - 1,
            status: _selectedSpace!.status,
            banner: _selectedSpace!.banner,
            spaceType: _selectedSpace!.spaceType,
            distanceKm: _selectedSpace!.distanceKm,
            isUserInside: false,
            canEnter: _selectedSpace!.canEnter,
            userDistanceMeters: _selectedSpace!.userDistanceMeters,
            startTime: _selectedSpace!.startTime,
            endTime: _selectedSpace!.endTime,
            dynamicFields: _selectedSpace!.dynamicFields,
          );
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  
  Future<Map<String, dynamic>?> getUsersInSpace({
    required String uid,
    required int spaceId,
  }) async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.spaceUsers}",
        data: {
          'uid': uid,
          'space_id': spaceId,
        },
      );
      
      return response.data as Map<String, dynamic>?;
    } catch (e) {
      return null;
    }
  }
  
  void clearSelectedSpace() {
    _selectedSpace = null;
    notifyListeners();
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
