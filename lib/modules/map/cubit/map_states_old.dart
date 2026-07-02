import 'package:nexspace/data/models/browse_users_model.dart';

abstract class MapStates {}

class MapInitState extends MapStates {}

class MapLoadingState extends MapStates {}

class MapCompleteState extends MapStates {
  final List<BrowseUser> users;

  MapCompleteState(this.users);
}

class MapErrorState extends MapStates {
  final String error;

  MapErrorState(this.error);
}
