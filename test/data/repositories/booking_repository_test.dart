import 'package:dio/dio.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'booking_repository_test.mocks.dart';

@GenerateMocks([Dio])
void main() {
  late BookingRepository repository;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    repository = BookingRepository(mockDio);
  });

  group('BookingRepository', () {
    test('updateStatus should use PUT /bookings/status and correct keys', () async {
      final bookingId = '123';
      final status = BookingStatus.completed;
      final estimatedHours = 2.5;

      final mockResponse = {
        'data': {
          'id': bookingId,
          'status': 'completed',
        }
      };

      when(mockDio.put<Map<String, dynamic>>(
        any,
        data: anyNamed('data'),
      )).thenAnswer((_) async => Response(
            data: mockResponse,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/bookings/status'),
          ));

      await repository.updateStatus(
        bookingId: bookingId,
        status: status,
        estimatedHours: estimatedHours,
      );

      verify(mockDio.put<Map<String, dynamic>>(
        '/bookings/status',
        data: argThat(containsPair('hours', estimatedHours), named: 'data'),
      )).called(1);
    });

    test('getBooking should filter from myBookings', () async {
      final bookingId = '123';
      final mockBookingsResponse = {
        'data': [
          {'id': '123', 'serviceType': 'Plumbing'},
          {'id': '456', 'serviceType': 'Electrician'},
        ]
      };

      when(mockDio.get<dynamic>(
        '/bookings/available',
      )).thenAnswer((_) async => Response(
            data: mockBookingsResponse,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/bookings/available'),
          ));

      final booking = await repository.getBooking(bookingId);

      expect(booking.id, bookingId);
      verify(mockDio.get<dynamic>('/bookings/available')).called(1);
    });
  });
}
