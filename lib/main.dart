import 'package:material_ui/material_ui.dart';
import 'screen_aku/second_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Smart Controller',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: bg,
            colorSchemeSeed: accent),
        home: const WelcomeScreen(),
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                    color: panel, borderRadius: BorderRadius.circular(40)),
                child: const Icon(Icons.settings_remote, size: 76, color: accent),
              ),
              const SizedBox(height: 28),
              const Text('Smart Controller',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('បញ្ជា TV និងម៉ាស៊ីនត្រជាក់'),
              const SizedBox(height: 40),
              FilledButton(
                onPressed: () {
                  feedback();
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SecondScreen()));
                },
                child: const Text('ចាប់ផ្ដើម'),
              ),
              const SizedBox(height: 60),
              const Text('BY: VEASNA',
                  style: TextStyle(color: gold, letterSpacing: 2)),
            ]),
          ),
        ),
      );
}