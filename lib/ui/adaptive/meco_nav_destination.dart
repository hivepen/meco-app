import 'package:flutter/widgets.dart';
import '../app_icons.dart';

enum NavDestinationId { home, accounts, network, settings }

class MecoNavDestination {
  final NavDestinationId id;
  final String labelKey;
  final IconData iconToken;
  final String macosSfSymbol;
  final int shortcutDigit;

  const MecoNavDestination({
    required this.id,
    required this.labelKey,
    required this.iconToken,
    required this.macosSfSymbol,
    required this.shortcutDigit,
  });

  static final List<MecoNavDestination> destinations = [
    MecoNavDestination(
      id: NavDestinationId.home,
      labelKey: 'Inicio',
      iconToken: AppIcons.home,
      macosSfSymbol: 'house.fill',
      shortcutDigit: 1,
    ),
    MecoNavDestination(
      id: NavDestinationId.accounts,
      labelKey: 'Cuentas',
      iconToken: AppIcons.accounts,
      macosSfSymbol: 'person.2.fill',
      shortcutDigit: 2,
    ),
    MecoNavDestination(
      id: NavDestinationId.network,
      labelKey: 'Red',
      iconToken: AppIcons.network,
      macosSfSymbol: 'wifi',
      shortcutDigit: 3,
    ),
    MecoNavDestination(
      id: NavDestinationId.settings,
      labelKey: 'Ajustes',
      iconToken: AppIcons.settings,
      macosSfSymbol: 'gearshape.fill',
      shortcutDigit: 4,
    ),
  ];
}
