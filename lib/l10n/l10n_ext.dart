import 'package:fixit_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension FixItL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  String formatPrice(double? price) {
    if (price == null) return '--';
    return l10n.priceAmount(price.toStringAsFixed(2));
  }

  String formatDistance(double? meters) {
    if (meters == null) return '--';
    final km = meters / 1000;
    return l10n.kmShort(km.toStringAsFixed(1));
  }

  String formatDuration(double? seconds) {
    if (seconds == null) return '--';
    final mins = (seconds / 60).ceil();
    return l10n.minutesShort(mins.toString());
  }

  String formatRating(double? rating) {
    if (rating == null || rating == 0) return '--';
    return rating.toStringAsFixed(1);
  }

  String formatDate(DateTime date) {
    return DateFormat.yMMMd(Localizations.localeOf(this).toString()).format(date);
  }

  String formatDateTime(DateTime date) {
    return DateFormat.yMMMd(Localizations.localeOf(this).toString())
        .add_jm()
        .format(date);
  }
}

