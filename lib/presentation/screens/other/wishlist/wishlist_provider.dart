import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/api_cache.dart';
import 'package:nexspace/data/models/wishlist_model.dart';
import 'package:nexspace/main.dart';
import 'package:fluttertoast/fluttertoast.dart';

class WishlistProvider extends ChangeNotifier {
  List<WishlistUser> wishlist = [];
  bool isLoading = false;
  bool hasNewItem = false;

  void clearNewItemBadge() {
    if (hasNewItem) {
      hasNewItem = false;
      notifyListeners();
    }
  }

  /*
  |--------------------------------------------------------------------------
  | Fetch Wishlist From API
  |--------------------------------------------------------------------------
  */

  Future<void> fetchWishlist({bool forceRefresh = false}) async {
    if (wishlist.isEmpty) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await for (final data in dioClient.swrPost(
        "${Config.baseUrlApi}${Config.wishlistList}",
        data: {
          "uid": preferences.uid,
          "sort_by": "created_at",
          "sort_order": "desc", // Latest to oldest
        },
        forceRefresh: forceRefresh,
      )) {
        if (data["Result"] == true) {
          wishlist = (data["Wishlist"] as List).map((e) => WishlistUser.fromJson(e)).toList();
          debugPrint("Wishlist fetched from API. Total items: ${wishlist.length}");
        } else {
          wishlist = [];
          debugPrint("Wishlist error: ${data["ResponseMsg"]}");
        }
        isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Wishlist API error: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  /*
  |--------------------------------------------------------------------------
  | Toggle Wishlist
  |--------------------------------------------------------------------------
  */

  Future<void> toggleWishlist(int profileId) async {
    final index = wishlist.indexWhere((element) => element.profileId == profileId);
    final wasInWishlist = index != -1;
    WishlistUser? removedItem;
    if (wasInWishlist) {
      removedItem = wishlist[index];
      wishlist.removeAt(index);
      notifyListeners();
    } else {
      wishlist.add(WishlistUser(profileId: profileId, name: "", profilePic: ""));
      hasNewItem = true;
      notifyListeners();
    }

    try {
      Response response = await dioClient.post(
        "${Config.baseUrlApi}${Config.wishlistToggle}",
        data: {
          "uid": preferences.uid,
          "profile_id": profileId,
        },
      );

      if (response.statusCode == 200 && response.data["Result"] == true) {
        await ApiCache.invalidate(Config.wishlistList);
        fetchWishlist(forceRefresh: true);
      } else {
        // Revert optimistic update
        if (wasInWishlist && removedItem != null) {
          wishlist.insert(index, removedItem);
        } else {
          wishlist.removeWhere((element) => element.profileId == profileId);
        }
        notifyListeners();
        Fluttertoast.showToast(msg: response.data["ResponseMsg"] ?? "Failed to update wishlist");
      }
    } catch (e) {
      // Revert optimistic update
      if (wasInWishlist && removedItem != null) {
        wishlist.insert(index, removedItem);
      } else {
        wishlist.removeWhere((element) => element.profileId == profileId);
      }
      notifyListeners();
      Fluttertoast.showToast(msg: "Network error updating wishlist");
      debugPrint("Wishlist toggle error: $e");
    }
  }

  /*
  |--------------------------------------------------------------------------
  | Remove Wishlist
  |--------------------------------------------------------------------------
  */

  Future<void> removeWishlist(int profileId) async {
    try {
      Response response = await dioClient.post(
        "${Config.baseUrlApi}${Config.wishlistRemove}",
        data: {
          "uid": preferences.uid,
          "profile_id": profileId,
        },
      );

      if (response.statusCode == 200 && response.data["Result"] == true) {
        wishlist.removeWhere((element) => element.profileId == profileId);
        await ApiCache.invalidate(Config.wishlistList);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Remove wishlist error: $e");
    }
  }

  /*
  |--------------------------------------------------------------------------
  | Check Wishlist
  |--------------------------------------------------------------------------
  */

  bool isInWishlist(int profileId) {
    return wishlist.any((e) => e.profileId == profileId);
  }
}
