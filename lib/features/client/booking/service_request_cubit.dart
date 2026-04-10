import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServiceRequestState {
  const ServiceRequestState({
    this.serviceType = '',
    this.description = '',
    this.lat,
    this.lng,
    this.address = '',
    this.technicianId,
    this.technicianName,
    this.technicianImage,
    this.price = 0,
    this.estimatedHours = 1,
    this.imagePaths = const [],
    this.paymentMethod = PaymentMethod.cash,
    this.status = ServiceRequestStatus.editing,
    this.booking,
    this.message,
  });

  final String serviceType;
  final String description;
  final double? lat;
  final double? lng;
  final String address;
  final String? technicianId;
  final String? technicianName;
  final String? technicianImage;
  final double price;
  final double estimatedHours;
  final List<String> imagePaths;
  final PaymentMethod paymentMethod;
  final ServiceRequestStatus status;
  final BookingModel? booking;
  final String? message;

  ServiceRequestState copyWith({
    String? serviceType,
    String? description,
    double? lat,
    double? lng,
    String? address,
    String? technicianId,
    String? technicianName,
    String? technicianImage,
    double? price,
    double? estimatedHours,
    List<String>? imagePaths,
    PaymentMethod? paymentMethod,
    ServiceRequestStatus? status,
    BookingModel? booking,
    String? message,
  }) =>
      ServiceRequestState(
        serviceType: serviceType ?? this.serviceType,
        description: description ?? this.description,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        address: address ?? this.address,
        technicianId: technicianId ?? this.technicianId,
        technicianName: technicianName ?? this.technicianName,
        technicianImage: technicianImage ?? this.technicianImage,
        price: price ?? this.price,
        estimatedHours: estimatedHours ?? this.estimatedHours,
        imagePaths: imagePaths ?? this.imagePaths,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        status: status ?? this.status,
        booking: booking ?? this.booking,
        message: message ?? this.message,
      );
}

enum ServiceRequestStatus { editing, submitting, success, failure }

const kServiceRequestPickLocationMessage = 'msg_pick_location';

class ServiceRequestCubit extends Cubit<ServiceRequestState> {
  ServiceRequestCubit(this._bookings) : super(const ServiceRequestState());

  final BookingRepository _bookings;

  void setCategory(String type) => emit(state.copyWith(serviceType: type));

  void setDescription(String v) => emit(state.copyWith(description: v));

  void setPrice(double v) => emit(state.copyWith(price: v));

  void setEstimatedHours(double v) => emit(state.copyWith(estimatedHours: v));

  void setLocation({required double lat, required double lng, required String address}) {
    emit(state.copyWith(lat: lat, lng: lng, address: address));
  }

  void setImages(List<String> paths) => emit(state.copyWith(imagePaths: paths));

  void setPaymentMethod(PaymentMethod method) => emit(state.copyWith(paymentMethod: method));

  void setTechnician({required String id, String? name, String? image}) => 
      emit(state.copyWith(technicianId: id, technicianName: name, technicianImage: image));

  Future<void> submit() async {
    if (state.serviceType.isEmpty) {
      emit(state.copyWith(
        status: ServiceRequestStatus.failure,
        message: 'Please select a service category',
      ));
      emit(state.copyWith(status: ServiceRequestStatus.editing));
      return;
    }
    final lat = state.lat;
    final lng = state.lng;
    if (lat == null || lng == null) {
      emit(state.copyWith(
        status: ServiceRequestStatus.failure,
        message: kServiceRequestPickLocationMessage,
      ));
      emit(state.copyWith(status: ServiceRequestStatus.editing));
      return;
    }
    emit(state.copyWith(status: ServiceRequestStatus.submitting, message: null));
    try {
      final b = await _bookings.createBooking(
        serviceType: state.serviceType,
        description: state.description,
        lat: lat,
        lng: lng,
        address: state.address.isEmpty ? 'Job site' : state.address,
        technicianId: state.technicianId,
        imagePaths: state.imagePaths.isEmpty ? null : state.imagePaths,
        price: state.price,
        estimatedHours: state.estimatedHours,
        paymentMethod: state.paymentMethod,
      );
      emit(state.copyWith(status: ServiceRequestStatus.success, booking: b));
    } catch (e) {
      emit(state.copyWith(status: ServiceRequestStatus.failure, message: '$e'));
      emit(state.copyWith(status: ServiceRequestStatus.editing));
    }
  }
}

