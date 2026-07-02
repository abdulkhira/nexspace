import 'package:nexspace/data/models/browse_users_model.dart';

abstract class ConnectionStates {}

class ConnectionInitState extends ConnectionStates {}

class ConnectionLoadingState extends ConnectionStates {}

class ConnectionErrorState extends ConnectionStates {
  final String error;
  ConnectionErrorState(this.error);
}

class ConnectionCompleteState extends ConnectionStates {
  final List<BrowseUser>? receivedRequests;
  final List<BrowseUser>? sentRequests;

  ConnectionCompleteState({
    this.receivedRequests,
    this.sentRequests,
  });

  ConnectionCompleteState copyWith({
    List<BrowseUser>? receivedRequests,
    List<BrowseUser>? sentRequests,
  }) {
    return ConnectionCompleteState(
      receivedRequests: receivedRequests ?? this.receivedRequests,
      sentRequests: sentRequests ?? this.sentRequests,
    );
  }
}
