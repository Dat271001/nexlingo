import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../domain/home_season.dart';

extension HomeSeasonPresentation on HomeSeason {
  String get artwork => 'assets/images/seasons/$name.jpg';
  String label(AppLocalizations l) => switch (this) {
    HomeSeason.spring => l.homeSeasonSpring,
    HomeSeason.summer => l.homeSeasonSummer,
    HomeSeason.autumn => l.homeSeasonAutumn,
    HomeSeason.winter => l.homeSeasonWinter,
  };

  String description(AppLocalizations l) => switch (this) {
    HomeSeason.spring => l.homeSeasonSpringDescription,
    HomeSeason.summer => l.homeSeasonSummerDescription,
    HomeSeason.autumn => l.homeSeasonAutumnDescription,
    HomeSeason.winter => l.homeSeasonWinterDescription,
  };
}
