import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Theme-aware full-screen gradient container matching Al-Qari's visual identity.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: context.appColors.backgroundGradient),
      child: child,
    );
  }
}
