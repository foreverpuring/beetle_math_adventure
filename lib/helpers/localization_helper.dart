import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import '../models/game_state.dart';

/// Returns the localized full name for a BeetleEvolution stage.
String getEvolutionName(BeetleEvolution evolution, AppLocalizations l10n) {
  switch (evolution) {
    case BeetleEvolution.baby:
      return l10n.evolutionBaby;
    case BeetleEvolution.young:
      return l10n.evolutionYoung;
    case BeetleEvolution.adult:
      return l10n.evolutionAdult;
    case BeetleEvolution.golden:
      return l10n.evolutionGolden;
    case BeetleEvolution.legendary:
      return l10n.evolutionLegendary;
  }
}

/// Returns the localized short name for a BeetleEvolution stage.
String getEvolutionShortName(BeetleEvolution evolution, AppLocalizations l10n) {
  switch (evolution) {
    case BeetleEvolution.baby:
      return l10n.evolutionBabyShort;
    case BeetleEvolution.young:
      return l10n.evolutionYoungShort;
    case BeetleEvolution.adult:
      return l10n.evolutionAdultShort;
    case BeetleEvolution.golden:
      return l10n.evolutionGoldenShort;
    case BeetleEvolution.legendary:
      return l10n.evolutionLegendaryShort;
  }
}

/// Returns the localized location string for a TravelPhoto.
String getPhotoLocation(String photoId, AppLocalizations l10n) {
  switch (photoId) {
    case 'paris':
      return l10n.photoParisLocation;
    case 'tokyo':
      return l10n.photoTokyoLocation;
    case 'newyork':
      return l10n.photoNewyorkLocation;
    case 'sydney':
      return l10n.photoSydneyLocation;
    case 'rome':
      return l10n.photoRomeLocation;
    case 'cairo':
      return l10n.photoCairoLocation;
    case 'rio':
      return l10n.photoRioLocation;
    case 'london':
      return l10n.photoLondonLocation;
    default:
      return photoId;
  }
}

/// Returns the localized description string for a TravelPhoto.
String getPhotoDescription(String photoId, AppLocalizations l10n) {
  switch (photoId) {
    case 'paris':
      return l10n.photoParisDescription;
    case 'tokyo':
      return l10n.photoTokyoDescription;
    case 'newyork':
      return l10n.photoNewyorkDescription;
    case 'sydney':
      return l10n.photoSydneyDescription;
    case 'rome':
      return l10n.photoRomeDescription;
    case 'cairo':
      return l10n.photoCairoDescription;
    case 'rio':
      return l10n.photoRioDescription;
    case 'london':
      return l10n.photoLondonDescription;
    default:
      return photoId;
  }
}
