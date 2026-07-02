import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/main.dart';

String _fullUrl(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
  return '${Config.baseUrl}$raw';
}

class SearchUser {
  final int profileId;
  final String name;
  final String profilePic;
  final String currentRole;
  final String industry;
  final double distanceKm;

  SearchUser({
    required this.profileId,
    required this.name,
    required this.profilePic,
    this.currentRole = '',
    this.industry = '',
    this.distanceKm = 0,
  });

  factory SearchUser.fromJson(Map<String, dynamic> json) {
    return SearchUser(
      profileId: json["id"] != null ? int.tryParse(json["id"].toString()) ?? 0 : 0,
      name: json["name"]?.toString() ?? "",
      profilePic: _fullUrl(json["profile_pic"]?.toString()),
      currentRole: json["current_role"]?.toString() ?? "",
      industry: json["industry"]?.toString() ?? "",
      distanceKm: double.tryParse(json["distance_km"]?.toString() ?? "0") ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": profileId,
        "name": name,
        "profile_pic": profilePic,
        "current_role": currentRole,
        "industry": industry,
        "distance_km": distanceKm,
      };
}

class SearchProvider extends ChangeNotifier {
  List<SearchUser> searchResults = [];
  List<SearchUser> recentSearchResults = [];
  bool isLoading = false;
  String _lastKeyword = '';

  Timer? _debounce;

  void loadRecentSearchResults() {
    final raw = preferences.recentSearchResults;
    if (raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        recentSearchResults = decoded.map((e) => SearchUser.fromJson(e as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint("Error parsing recent search results: $e");
        recentSearchResults = [];
      }
    }
    notifyListeners();
  }

  void clearRecentSearchResults() {
    recentSearchResults.clear();
    preferences.recentSearchResults = '';
    notifyListeners();
  }

  void searchUsers(String keyword) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (keyword.trim().isEmpty) {
      searchResults = [];
      _lastKeyword = '';
      notifyListeners();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      _callSearchApi(keyword.trim());
    });
  }

  Future<void> _callSearchApi(String keyword) async {
    if (keyword == _lastKeyword && searchResults.isNotEmpty) return;
    _lastKeyword = keyword;

    if (searchResults.isEmpty) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await for (final data in dioClient.swrPost(
        "${Config.baseUrlApi}${Config.searchUsers}",
        data: {"uid": preferences.uid, "keyword": keyword},
      )) {
        if (data["Result"] == true) {
          final List rawList = data["SearchResults"] as List? ?? [];
          searchResults = rawList.map((e) => SearchUser.fromJson(e as Map<String, dynamic>)).toList();

          final combined = [
            ...searchResults,
            ...recentSearchResults.where((r) => searchResults.every((s) => s.profileId != r.profileId))
          ];
          recentSearchResults = combined.take(10).toList();
          preferences.recentSearchResults = jsonEncode(recentSearchResults.map((e) => e.toJson()).toList());
        } else {
          searchResults = [];
          debugPrint("Search error: ${data["ResponseMsg"]}");
        }
        isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      searchResults = [];
      debugPrint("Search error: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  void clearResults() {
    searchResults.clear();
    _lastKeyword = '';
    notifyListeners();
  }
}
