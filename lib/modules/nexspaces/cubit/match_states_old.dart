import 'package:nexspace/data/models/browse_users_model.dart';

class MatchStates {}

class MatchInitState extends MatchStates {}

class MatchLoadingState extends MatchStates {}

class MatchErrorState extends MatchStates {
  String error;
  MatchErrorState(this.error);
}

class MatchCompleteState extends MatchStates {
  BrowseUsersModel browseUsersModel;
  MatchCompleteState(this.browseUsersModel);
}
