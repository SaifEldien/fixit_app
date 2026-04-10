part of 'technician_list_bloc.dart';

abstract class TechnicianListState extends Equatable {
  const TechnicianListState();

  @override
  List<Object?> get props => [];
}

class TechnicianListInitial extends TechnicianListState {
  const TechnicianListInitial();
}

class TechnicianListLoading extends TechnicianListState {
  const TechnicianListLoading();
}

class TechnicianListReady extends TechnicianListState {
  const TechnicianListReady({required this.technicians, required this.filter});

  final List<TechnicianCard> technicians;
  final TechnicianListFilter filter;

  @override
  List<Object?> get props => [technicians, filter];
}

class TechnicianListFailure extends TechnicianListState {
  const TechnicianListFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

