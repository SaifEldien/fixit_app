import 'package:fixit_app/l10n/app_localizations.dart';

String localizedCategory(AppLocalizations l10n, String category) {
  switch (category) {
    case 'Plumber':
    case 'Plumbing':
      return l10n.categoryPlumbing;
    case 'Electrician':
    case 'Electrical':
      return l10n.categoryElectrical;
    case 'Carpenter':
    case 'Carpentry':
      return l10n.categoryCarpentry;
    case 'HVAC':
      return l10n.categoryHvac;
    case 'Painter':
    case 'Painting':
      return l10n.categoryPainting;
    case 'Cleaning':
      return l10n.categoryCleaning;
    case 'Other':
      return 'Other';
    default:
      return category;
  }
}

String localizedSpecialization(AppLocalizations l10n, String spec) {
  switch (spec) {
    case 'Plumber':
    case 'Plumbing':
      return l10n.specPlumber;
    case 'Electrician':
    case 'Electrical':
      return l10n.specElectrician;
    case 'Carpenter':
    case 'Carpentry':
      return l10n.specCarpenter;
    case 'HVAC':
      return l10n.specHvacTech;
    case 'Painter':
    case 'Painting':
      return l10n.specPainter;
    case 'General':
      return l10n.specGeneral;
    default:
      return spec;
  }
}

