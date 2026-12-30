import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/iphone_preview_frame.dart';
import 'widgets/responsive_layout.dart';

void main() {
  runApp(const FundoraApp());
}

class FundoraApp extends StatelessWidget {
  const FundoraApp({super.key, this.enableWebPreview = kIsWeb});

  /// Shows the interactive iPhone preview frame toolbar on browser platforms.
  final bool enableWebPreview;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FUNDORA',
      debugShowCheckedModeBanner: false,
      theme: FundoraTheme.lightTheme,
      home: enableWebPreview
          ? const FundoraWebPreviewShell()
          : const FundoraDashboardScreen(),
    );
  }
}

class FundoraWebPreviewShell extends StatefulWidget {
  const FundoraWebPreviewShell({super.key});

  @override
  State<FundoraWebPreviewShell> createState() => _FundoraWebPreviewShellState();
}

class _FundoraWebPreviewShellState extends State<FundoraWebPreviewShell> {
  bool _showIphoneFrame = true;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final canFrame = constraints.maxWidth >= 520;
        final breakpoint = FundoraBreakpoints.classify(constraints.maxWidth);
        final modeLabel = switch (breakpoint) {
          FundoraScreenSize.desktop => 'Desktop',
          FundoraScreenSize.tablet => 'Tablet',
          FundoraScreenSize.mobile => 'Mobile',
        };

        if (!canFrame) {
          return const FundoraDashboardScreen();
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF3ECF9),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEDE6F7),
                  FundoraColors.warmIvory,
                  Color(0xFFFFEFE9),
                ],
              ),
            ),
            child: Column(
              children: [
                // Compact browser preview toolbar
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: const BoxDecoration(
                    color: FundoraColors.royalPurple,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'FUNDORA Preview',
                        style: TextStyle(
                          color: FundoraColors.warmIvory,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: FundoraColors.lavender.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _showIphoneFrame ? 'iPhone Frame' : '$modeLabel Web',
                          style: const TextStyle(
                            color: FundoraColors.warmIvory,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment<bool>(
                            value: true,
                            icon: Icon(Icons.phone_iphone, size: 16),
                            label: Text('iPhone'),
                          ),
                          ButtonSegment<bool>(
                            value: false,
                            icon: Icon(Icons.web, size: 16),
                            label: Text('Responsive'),
                          ),
                        ],
                        selected: {_showIphoneFrame},
                        style: ButtonStyle(
                          foregroundColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? FundoraColors.royalPurple
                                : FundoraColors.warmIvory,
                          ),
                          backgroundColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? FundoraColors.warmIvory
                                : Colors.transparent,
                          ),
                          side: const WidgetStatePropertyAll(
                            BorderSide(color: FundoraColors.lavender),
                          ),
                        ),
                        onSelectionChanged: (selection) {
                          setState(() => _showIphoneFrame = selection.first);
                        },
                      ),
                    ],
                  ),
                ),
                // Preview canvas
                Expanded(
                  child: _showIphoneFrame
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: IphonePreviewFrame(
                            child: FundoraDashboardScreen(),
                          ),
                        )
                      : const FundoraDashboardScreen(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
