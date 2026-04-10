import 'package:equatable/equatable.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EarningsPoint extends Equatable {
  const EarningsPoint({required this.label, required this.amount});

  final String label;
  final double amount;

  @override
  List<Object?> get props => [label, amount];
}

class EarningsState extends Equatable {
  const EarningsState({
    this.daily = const [],
    this.weekly = const [],
  });

  final List<EarningsPoint> daily;
  final List<EarningsPoint> weekly;

  @override
  List<Object?> get props => [daily, weekly];
}

class EarningsCubit extends Cubit<EarningsState> {
  EarningsCubit() : super(const EarningsState());

  void load(BuildContext context) {
    final l10n = context.l10n;
    final daily = [
      EarningsPoint(label: l10n.mon, amount: 120),
      EarningsPoint(label: l10n.tue, amount: 95),
      EarningsPoint(label: l10n.wed, amount: 210),
      EarningsPoint(label: l10n.thu, amount: 140),
      EarningsPoint(label: l10n.fri, amount: 260),
      EarningsPoint(label: l10n.sat, amount: 180),
      EarningsPoint(label: l10n.sun, amount: 90),
    ];
    final weekly = [
      EarningsPoint(label: l10n.weekShort('1'), amount: 820),
      EarningsPoint(label: l10n.weekShort('2'), amount: 940),
      EarningsPoint(label: l10n.weekShort('3'), amount: 1100),
      EarningsPoint(label: l10n.weekShort('4'), amount: 980),
    ];
    emit(EarningsState(daily: daily, weekly: weekly));
  }
}

