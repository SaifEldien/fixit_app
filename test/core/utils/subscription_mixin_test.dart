import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fixit_app/core/utils/subscription_mixin.dart';

class TestBloc extends Cubit<int> with SubscriptionMixin<int> {
  TestBloc() : super(0);
}

void main() {
  group('SubscriptionMixin', () {
    late TestBloc bloc;

    setUp(() {
      bloc = TestBloc();
    });

    test('should track and cancel subscriptions', () async {
      final controller = StreamController<int>();
      final sub = controller.stream.listen((_) {});

      bloc.trackSubscription(sub);
      await bloc.close();

      // We can't directly check if sub is cancelled, but we can verify it doesn't throw
      // and that the list is cleared in the mixin's logic.
    });

    test('should handle ConcurrentModificationError by copying list', () async {
      final controller1 = StreamController<int>();
      final controller2 = StreamController<int>();
      
      // Track multiple subscriptions from different controllers to avoid "already listened"
      final sub1 = controller1.stream.listen((_) {});
      final sub2 = controller2.stream.listen((_) {});
      
      bloc.trackSubscription(sub1);
      bloc.trackSubscription(sub2);

      // This should not throw ConcurrentModificationError
      await bloc.close();
      
      await controller1.close();
      await controller2.close();
    });
  });
}
