import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

mixin SubscriptionMixin<T> on BlocBase<T> {
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  void trackSubscription(StreamSubscription<dynamic> subscription) {
    _subscriptions.add(subscription);
  }

  Future<void> cancelSubscriptions() async {
    final subs = List<StreamSubscription<dynamic>>.from(_subscriptions);
    _subscriptions.clear();
    for (final sub in subs) {
      await sub.cancel();
    }
  }

  @override
  Future<void> close() async {
    await cancelSubscriptions();
    return super.close();
  }
}

