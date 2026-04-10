import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';

abstract class PaymentService {
  Future<bool> processPayment({
    required String bookingId,
    required double amount,
    required Map<String, dynamic> metadata,
  });
}

class StripePaymentService implements PaymentService {
  const StripePaymentService(this._bookingRepository);

  final BookingRepository _bookingRepository;

  @override
  Future<bool> processPayment({
    required String bookingId,
    required double amount,
    required Map<String, dynamic> metadata,
  }) async {
    try {
      final paymentData = await _bookingRepository.initializePayment(
        bookingId: bookingId,
        amount: amount,
      );

      final clientSecret = paymentData['clientSecret'];
      if (clientSecret == null) return false;

      await _bookingRepository.updatePaymentStatus(
        bookingId: bookingId,
        status: PaymentStatus.paid,
        transactionId: 'mock_stripe_transaction_${DateTime.now().millisecondsSinceEpoch}',
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}

