import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'services/api_service.dart';
import 'theme/app_theme.dart';
import 'widgets/iphone_preview_frame.dart';
import 'widgets/responsive_layout.dart';

void main() {
  runApp(const FundoraApp());
}

class FundoraApp extends StatefulWidget {
  const FundoraApp({
    super.key,
    this.enableWebPreview = kIsWeb,
    this.startAuthenticated = false,
    this.apiService,
  });

  /// Shows the interactive iPhone preview frame toolbar on browser platforms.
  final bool enableWebPreview;

  /// Allows tests/previews to open directly into the dashboard if desired.
  final bool startAuthenticated;

  final ApiService? apiService;

  @override
  State<FundoraApp> createState() => _FundoraAppState();
}

class _FundoraAppState extends State<FundoraApp> {
  AuthUser? _currentUser;
  bool _showRegister = false;

  @override
  void initState() {
    super.initState();
    if (widget.startAuthenticated) {
      _currentUser = const AuthUser(
        id: 1,
        fullName: 'Akshaya',
        email: 'akshaya@fundora.local',
        phone: '+919876543210',
      );
    }
  }

  Widget _buildActiveScreen() {
    if (_currentUser == null) {
      if (_showRegister) {
        return FundoraRegisterScreen(
          apiService: widget.apiService,
          onRegisterSuccess: (user) => setState(() {
            _currentUser = user;
            _showRegister = false;
          }),
          onBackToLogin: () => setState(() => _showRegister = false),
        );
      }
      return FundoraLoginScreen(
        apiService: widget.apiService,
        onLoginSuccess: (user) => setState(() => _currentUser = user),
        onNavigateToRegister: () => setState(() => _showRegister = true),
      );
    }
    return FundoraDashboardScreen(
      userName: _currentUser!.fullName,
      userEmail: _currentUser!.email,
      onLogoutConfirmed: () => setState(() {
        _currentUser = null;
        _showRegister = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeScreen = _buildActiveScreen();
    return MaterialApp(
      title: 'FUNDORA',
      debugShowCheckedModeBanner: false,
      theme: FundoraTheme.lightTheme,
      home: widget.enableWebPreview
          ? FundoraWebPreviewShell(child: activeScreen)
          : activeScreen,
    );
  }
}

class FundoraWebPreviewShell extends StatefulWidget {
  const FundoraWebPreviewShell({
    super.key,
    required this.child,
  });

  final Widget child;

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
          return widget.child;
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
                Expanded(
                  child: _showIphoneFrame
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: IphonePreviewFrame(
                            child: widget.child,
                          ),
                        )
                      : widget.child,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
