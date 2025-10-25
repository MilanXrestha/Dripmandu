import 'package:flutter_bloc/flutter_bloc.dart';

enum NavBarItem { home, explore, shorts, cart, wishlist }

extension NavBarItemExtension on NavBarItem {
  int get index {
    switch (this) {
      case NavBarItem.home:
        return 0;
      case NavBarItem.explore:
        return 1;
      case NavBarItem.shorts:
        return 2;
      case NavBarItem.cart:
        return 3;
      case NavBarItem.wishlist:
        return 4;
    }
  }
}

class BottomNavCubit extends Cubit<NavBarItem> {
  BottomNavCubit() : super(NavBarItem.home);

  void getNavBarItem(NavBarItem navBarItem) => emit(navBarItem);

  void reset() => emit(NavBarItem.home);
}