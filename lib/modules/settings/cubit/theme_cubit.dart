import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/modules/settings/cubit/theme_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:nexspace/modules/settings/cubit/theme_state.dart' show ThemeState;

enum ThemeEvent { toggleDark, toggleLight }

class ThemeBloc extends Cubit<ThemeState> {
  ThemeBloc() : super(ThemeState.lightTheme) {
    getTheme().then((value) {
      if (value == "dark") {
        emit(ThemeState.darkTheme);
      } else {
        emit(ThemeState.lightTheme);
      }
    });
  }

  addTheme(event) {
    switch (event) {
      case ThemeEvent.toggleDark:
        emit(ThemeState.darkTheme);
        break;
      case ThemeEvent.toggleLight:
        emit(ThemeState.lightTheme);
        break;
    }
  }
}

Future<String?> getTheme() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString("ThemeData");
}
