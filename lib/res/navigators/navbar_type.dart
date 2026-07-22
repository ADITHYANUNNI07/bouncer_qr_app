import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

enum NavbarType {
  home(
    'Home',
    AssetConstants.home,
    AssetConstants.homeFill,
    RoutesPath.dashboardScreen,
  ),
  event(
    'Events',
    AssetConstants.event,
    AssetConstants.event,
    RoutesPath.eventScreen,
  ),
  history(
    'History',
    AssetConstants.recent,
    AssetConstants.clockFill,
    RoutesPath.historyScreen,
  ),
  account(
    'Account',
    AssetConstants.profile,
    AssetConstants.profile,
    RoutesPath.profileScreen,
  );

  final String label;
  final String outlineIcon;
  final String filledIcon;
  final String route;

  const NavbarType(this.label, this.outlineIcon, this.filledIcon, this.route);
}
