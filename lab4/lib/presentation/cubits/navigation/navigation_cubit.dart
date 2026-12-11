import 'package:flutter_bloc/flutter_bloc.dart';

enum AppTab { home, discover, favorites }

/// Tine minte tab-ul activ din bara de navigare de jos.
class NavigationCubit extends Cubit<AppTab> {
  NavigationCubit() : super(AppTab.home);

  void goTo(AppTab tab) => emit(tab);
}
