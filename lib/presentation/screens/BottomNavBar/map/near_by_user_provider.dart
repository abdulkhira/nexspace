import 'package:flutter/material.dart';

class NearByUserProvider extends ChangeNotifier {
  List<String> _nearByUsers = [];

  List<String> get nearByUsers => _nearByUsers;

  void updateNearByUsers(List<String> users) {
    _nearByUsers = users;
    notifyListeners();
  }
}
