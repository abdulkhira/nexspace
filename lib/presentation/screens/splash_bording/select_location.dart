import 'dart:async';
import 'package:dio/dio.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/core/config.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SelectLocation extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const SelectLocation({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  State<SelectLocation> createState() => _SelectLocationState();
}

class _SelectLocationState extends State<SelectLocation> {
  bool _detectingLocation = false;
  String? _locationError;

  final Dio _dio = Dio();
  List<dynamic> _searchResults = [];
  bool _searching = false;
  Timer? _debounce;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _detectLocation(silent: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _detectLocation({bool silent = false}) async {
    if (_detectingLocation) return;
    setState(() {
      _detectingLocation = true;
      _locationError = null;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        if (!silent && mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Location Permission Required'),
              content: const Text(
                'NexSpace needs location access to find people and communities nearby. '
                'Please enable location permissions in settings or enter your city manually.'
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        setState(() {
          _locationError = "Location permission denied. Please search and select your city manually.";
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      // Store lat/long in provider for use during registration
      widget.onBordingProvider.lat = position.latitude;
      widget.onBordingProvider.long = position.longitude;

      // Reverse geocode to get city name
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final cityName = place.locality ??
            place.subAdministrativeArea ??
            place.administrativeArea ??
            "";
        if (cityName.isNotEmpty && mounted) {
          widget.onBordingProvider.locationNameController.text = cityName;
        }
      } else {
        throw Exception("No address found");
      }
    } catch (e) {
      debugPrint("Location error: $e");
      if (!silent) {
        Fluttertoast.showToast(msg: 'Could not detect location. Please search manually.');
      }
      if (mounted) {
        setState(() {
          _locationError = "Could not detect location. Please search manually.";
        });
      }
    } finally {
      if (mounted) setState(() => _detectingLocation = false);
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchCities(query);
    });
  }

  Future<void> _searchCities(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.length < 3) {
      if (mounted) {
        setState(() {
          _searchResults = [];
          _searching = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _searching = true;
      });
    }

    // Try Google Places API first
    try {
      final googleUrl = "https://maps.googleapis.com/maps/api/place/autocomplete/json";
      final response = await _dio.get(
        googleUrl,
        queryParameters: {
          'input': cleanQuery,
          'types': '(cities)',
          'key': Config.googleMapsKey,
        },
      );

      if (response.data != null && response.data['status'] == 'OK') {
        final List predictions = response.data['predictions'] ?? [];
        if (predictions.isNotEmpty) {
          final results = predictions.map((p) => {
            'is_google': true,
            'display_name': p['description'] ?? '',
            'name': p['structured_formatting']?['main_text'] ?? p['description'] ?? '',
            'place_id': p['place_id'] ?? '',
          }).toList();

          if (mounted) {
            setState(() {
              _searchResults = results;
              _searching = false;
            });
          }
          return;
        }
      }
    } catch (e) {
      debugPrint("Google Places search error: $e");
    }

    // Fallback to OpenStreetMap Nominatim
    try {
      final url = "https://nominatim.openstreetmap.org/search";
      final response = await _dio.get(
        url,
        queryParameters: {
          'q': cleanQuery,
          'format': 'json',
          'limit': 20,
          'addressdetails': 1,
          'featuretype': 'settlement',
        },
        options: Options(
          headers: {
            'User-Agent': 'NexSpace-App/1.0',
          },
        ),
      );

      final List data = response.data ?? [];
      final results = data.where((place) {
        final addressType = (place['addresstype'] ?? place['type'] ?? '').toString().toLowerCase();
        final placeClass = (place['class'] ?? '').toString().toLowerCase();
        final rank = int.tryParse(place['place_rank']?.toString() ?? '') ?? 0;

        // Keep explicitly designated city, town, or municipality
        if (addressType == 'city' || addressType == 'town' || addressType == 'municipality') {
          return true;
        }

        // Rank 16 designates standard cities/towns in Nominatim
        if (rank == 16) {
          return true;
        }

        // Filter out smaller subdivisions, villages, and streets
        final excludedTypes = {
          'village', 'hamlet', 'suburb', 'neighbourhood', 'neighbourhood_level',
          'isolated_dwelling', 'croft', 'road', 'street', 'highway', 'locality'
        };
        if (excludedTypes.contains(addressType)) {
          return false;
        }

        // Avoid matching whole countries or states
        if (addressType == 'country' || addressType == 'state' || (placeClass == 'boundary' && (addressType == 'country' || addressType == 'state'))) {
          return false;
        }

        // Allow other administrative areas that are of rank <= 16 (city level or broader local divisions)
        return rank > 0 && rank <= 16;
      }).map((place) => {
        'is_google': false,
        'display_name': place['display_name'] ?? '',
        'name': place['name'] ?? 
            place['address']?['city'] ?? 
            place['address']?['town'] ?? 
            place['address']?['village'] ?? 
            place['display_name'] ?? '',
        'lat': place['lat']?.toString() ?? '',
        'lon': place['lon']?.toString() ?? '',
      }).take(5).toList();

      if (mounted) {
        setState(() {
          _searchResults = results;
          _searching = false;
        });
      }
    } catch (e) {
      debugPrint("OSM search error: $e");
      if (mounted) {
        setState(() {
          _searching = false;
        });
      }
    }
  }

  Future<void> _selectCity(Map<String, dynamic> place) async {
    FocusScope.of(context).unfocus();
    final name = place['name'] ?? '';
    widget.onBordingProvider.locationNameController.text = name;

    if (place['is_google'] == true) {
      final placeId = place['place_id'] ?? '';
      if (mounted) setState(() => _searching = true);
      try {
        final detailsUrl = "https://maps.googleapis.com/maps/api/place/details/json";
        final response = await _dio.get(
          detailsUrl,
          queryParameters: {
            'place_id': placeId,
            'fields': 'geometry',
            'key': Config.googleMapsKey,
          },
        );

        if (response.data != null && response.data['status'] == 'OK') {
          final loc = response.data['result']?['geometry']?['location'];
          if (loc != null) {
            widget.onBordingProvider.lat = double.tryParse(loc['lat']?.toString() ?? '') ?? 0.0;
            widget.onBordingProvider.long = double.tryParse(loc['lng']?.toString() ?? '') ?? 0.0;
          }
        }
      } catch (e) {
        debugPrint("Google Place details error: $e");
      } finally {
        if (mounted) {
          setState(() {
            _searching = false;
            _searchResults = [];
          });
        }
      }
    } else {
      // OSM selection
      widget.onBordingProvider.lat = double.tryParse(place['lat']?.toString() ?? '') ?? 0.0;
      widget.onBordingProvider.long = double.tryParse(place['lon']?.toString() ?? '') ?? 0.0;
      setState(() {
        _searchResults = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 120, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)?.translate("Where are you based? 📍") ??
                "Where are you based? 📍",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizBoxH(size: 0.012),
          Text(
            AppLocalizations.of(context)?.translate(
                    "Your city helps us show more relevant people and communities.") ??
                "Your city helps us show more relevant people and communities.",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: LColors.textSecondary),
          ),
          const SizBoxH(size: 0.024),

          // Error notification if geolocation fails
          if (_locationError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _locationError!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.orange.shade700),
                    ),
                  ),
                ],
              ),
            ),

          // Search Field
          const Text(
            "City",
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: widget.onBordingProvider.locationNameController,
            focusNode: _searchFocusNode,
            textCapitalization: TextCapitalization.words,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              fillColor: Theme.of(context).cardColor,
              filled: true,
              hintText: 'Search city...',
              prefixIcon: const Icon(Icons.search, color: LColors.teal),
              suffixIcon: _detectingLocation
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: LColors.teal,
                        ),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.my_location, color: LColors.teal),
                      onPressed: () => _detectLocation(),
                      tooltip: 'Detect my location',
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).dividerTheme.color!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).dividerTheme.color!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: LColors.teal),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
            ),
            onChanged: _onSearchChanged,
          ),

          // Search Results Dropdown List
          if (_searching)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: LColors.teal,
                  ),
                ),
              ),
            ),

          if (_searchResults.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerTheme.color!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: _searchResults.map<Widget>((place) {
                  final String displayName = place['display_name'] ?? '';
                  
                  return InkWell(
                    onTap: () => _selectCity(place as Map<String, dynamic>),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: LColors.teal, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              displayName,
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
