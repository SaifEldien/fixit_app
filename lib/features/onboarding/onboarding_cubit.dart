import 'package:fixit_app/data/local/session_store.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingCubit extends Cubit<int> {
  OnboardingCubit(this._session) : super(0);

  final SessionStore _session;

  void goToPage(int index) => emit(index);

  void next(int lastIndex) {
    if (state < lastIndex) {
      emit(state + 1);
    }
  }

  void back() {
    if (state > 0) emit(state - 1);
  }

  Future<void> complete() async {
    await _session.setOnboardingDone(true);
  }
}

