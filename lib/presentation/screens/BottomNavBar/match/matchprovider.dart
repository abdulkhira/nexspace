import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MatchProvider extends ChangeNotifier {
  int selectIndex = 0;

  updateIndex(int index) {
    selectIndex = index;
    notifyListeners();
  }

  matchInit(context) {
    MatchCubit matchCubit = BlocProvider.of<MatchCubit>(context, listen: false);
    matchCubit.loadingState();
    matchCubit.getConnectedUsers(context, filters: matchCubit.getActiveFilters(), forceRefresh: true).then((browseUsersModel) {
      matchCubit.completeState(browseUsersModel);
      notifyListeners();
    });
  }

  callAllApi(context) {
    MatchCubit matchCubit = BlocProvider.of<MatchCubit>(context, listen: false);
    matchCubit.getConnectedUsers(context, filters: matchCubit.getActiveFilters()).then((browseUsersModel) {
      matchCubit.completeState(browseUsersModel);
      notifyListeners();
    });
  }
}
