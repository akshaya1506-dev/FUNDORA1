import 'package:material_ui/material_ui.dart';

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
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color(0xFF0F766E)),
      ),
      home: const FundoraHomePage(),
    );
  }
}

class FundoraHomePage extends StatelessWidget {
  const FundoraHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FUNDORA'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: .center,
            children: [
              Image.asset(
                'assets/images/fundora_logo.png',
                width: 320,
                semanticLabel: 'FUNDORA logo',
              ),
              const SizedBox(height: 16),
              const Text(
                'Flutter frontend ready with C++20 + SQLite3 backend.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Default API: http://127.0.0.1:8080',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
