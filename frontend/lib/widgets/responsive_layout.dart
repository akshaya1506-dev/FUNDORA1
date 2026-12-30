import 'package:material_ui/material_ui.dart';

enum FundoraScreenSize { mobile, tablet, desktop }

abstract final class FundoraBreakpoints {
  static const double tablet = 650;
  static const double desktop = 1100;

  static FundoraScreenSize classify(double width) {
    if (width >= desktop) {
      return FundoraScreenSize.desktop;
    }
    if (width >= tablet) {
      return FundoraScreenSize.tablet;
    }
    return FundoraScreenSize.mobile;
  }
}

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = FundoraBreakpoints.classify(constraints.maxWidth);
        return switch (size) {
          FundoraScreenSize.desktop =>
            (desktop ?? tablet ?? mobile)(context),
          FundoraScreenSize.tablet => (tablet ?? mobile)(context),
          FundoraScreenSize.mobile => mobile(context),
        };
      },
    );
  }
}
