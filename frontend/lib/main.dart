import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';

void main() {
  runApp(const FundoraApp());
}

class FundoraApp extends StatelessWidget {
  const FundoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FUNDORA',
      debugShowCheckedModeBanner: false,
      theme: FundoraTheme.lightTheme,
      home: const FundoraHomePage(),
    );
  }
}

class FundoraHomePage extends StatelessWidget {
  const FundoraHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      appBar: AppBar(
        title: const Text(
          'FUNDORA',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Image.asset(
                      'assets/images/fundora_logo.png',
                      width: 300,
                      semanticLabel: 'FUNDORA logo',
                    ),
                    const SizedBox(height: 20),
                    const Chip(
                      label: Text('Community Finance Platform'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Flutter frontend ready with C++20 + SQLite3 backend.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Default API: http://127.0.0.1:8080',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: FundoraColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const LinearProgressIndicator(
                      value: 0.68,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton(
                          onPressed: () {},
                          child: const Text('Explore Campaigns'),
                        ),
                        OutlinedButton(
                          onPressed: () {},
                          child: const Text('Connect Backend'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
