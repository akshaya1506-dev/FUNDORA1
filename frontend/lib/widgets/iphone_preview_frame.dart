import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Renders its [child] inside a realistic iPhone-style device frame for
/// browser preview mode, scaling cleanly to fit the available viewport.
class IphonePreviewFrame extends StatelessWidget {
  const IphonePreviewFrame({
    super.key,
    required this.child,
    this.deviceWidth = 393,
    this.deviceHeight = 852,
  });

  final Widget child;
  final double deviceWidth;
  final double deviceHeight;

  @override
  Widget build(BuildContext context) {
    const double bezel = 12;
    const double outerWidth = 393 + bezel * 2;
    const double outerHeight = 852 + bezel * 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth - 32 : outerWidth;
        final availableHeight =
            constraints.maxHeight.isFinite ? constraints.maxHeight - 24 : outerHeight;
        final scaleW = availableWidth / outerWidth;
        final scaleH = availableHeight / outerHeight;
        final scale = (scaleW < scaleH ? scaleW : scaleH).clamp(0.45, 1.0);

        return Center(
          child: SizedBox(
            width: outerWidth * scale,
            height: outerHeight * scale,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: outerWidth + 8,
                height: outerHeight,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Left side silent + volume buttons
                    Positioned(
                      left: 0,
                      top: 150,
                      child: _SideButton(height: 30),
                    ),
                    Positioned(
                      left: 0,
                      top: 205,
                      child: _SideButton(height: 54),
                    ),
                    Positioned(
                      left: 0,
                      top: 272,
                      child: _SideButton(height: 54),
                    ),
                    // Right side power button
                    Positioned(
                      right: 0,
                      top: 220,
                      child: _SideButton(height: 76),
                    ),
                    // Main titanium body
                    Container(
                      width: outerWidth,
                      height: outerHeight,
                      padding: const EdgeInsets.all(bezel),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(56),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF2B243A),
                            Color(0xFF130E1D),
                            Color(0xFF251D35),
                          ],
                        ),
                        border: Border.all(
                          color: const Color(0xFF6B5D8A),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: FundoraColors.royalPurple
                                .withValues(alpha: 0.34),
                            blurRadius: 42,
                            offset: const Offset(0, 22),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(44),
                        child: ColoredBox(
                          color: FundoraColors.warmIvory,
                          child: Column(
                            children: [
                              // Status bar + Dynamic Island
                              Container(
                                height: 48,
                                color: FundoraColors.royalPurple,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '9:41',
                                      style: TextStyle(
                                        color: FundoraColors.warmIvory,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    _DynamicIsland(),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.signal_cellular_alt,
                                          color: FundoraColors.warmIvory,
                                          size: 14,
                                        ),
                                        SizedBox(width: 4),
                                        Icon(
                                          Icons.wifi,
                                          color: FundoraColors.warmIvory,
                                          size: 14,
                                        ),
                                        SizedBox(width: 4),
                                        Icon(
                                          Icons.battery_full,
                                          color: FundoraColors.warmIvory,
                                          size: 15,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Embedded app viewport with mobile MediaQuery
                              Expanded(
                                child: MediaQuery(
                                  data: MediaQuery.of(context).copyWith(
                                    size: Size(deviceWidth, deviceHeight - 76),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: child,
                                ),
                              ),
                              // Home indicator bar
                              Container(
                                height: 24,
                                color: FundoraColors.warmIvory,
                                alignment: Alignment.center,
                                child: Container(
                                  width: 132,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: FundoraColors.royalPurple
                                        .withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DynamicIsland extends StatelessWidget {
  const _DynamicIsland();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        width: 9,
        height: 9,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Color(0xFF3E355C), Color(0xFF0A0812)],
          ),
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF473A63),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
