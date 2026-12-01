
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const AnimalToonStudio());
}

class AnimalToonStudio extends StatelessWidget {
  const AnimalToonStudio({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Animal Toon Studio',
      theme: ThemeData(
        colorSchemeSeed: Colors.orange,
        useMaterial3: true,
      ),
      home: const LionStudio(),
    );
  }
}

class LionStudio extends StatefulWidget {
  const LionStudio({super.key});

  @override
  State<LionStudio> createState() => _LionStudioState();
}

class _LionStudioState extends State<LionStudio>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  String action = 'Stop';
  double speed = 1.0;

  final List<String> actions = [
    'Walk', 'Run', 'Jump', 'Sit',
    'Roar', 'Talk', 'Dance', 'Stop'
  ];

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  void playAction(String name) {
    setState(() {
      action = name;
    });

    if (name == 'Stop' || name == 'Sit') {
      controller.stop();
      controller.value = 0;
    } else {
      controller.duration = Duration(
        milliseconds: (700 / speed).round(),
      );
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget actionButton(String name) {
    return SizedBox(
      width: 105,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              action == name ? Colors.orange : Colors.blueGrey,
          foregroundColor: Colors.white,
        ),
        onPressed: () => playAction(name),
        child: Text(name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animal Toon Studio'),
        backgroundColor: Colors.orange,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            const Text(
              'Select Character',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: DropdownButtonFormField<String>(
                value: 'Lion',
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Animal',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Lion',
                    child: Text('🦁 Lion'),
                  ),
                ],
                onChanged: (value) {},
              ),
            ),

            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F3DC),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.green,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: AnimatedBuilder(
                    animation: controller,
                    builder: (context, child) {
                      final t = controller.value;
                      final wave = math.sin(t * 2 * math.pi);

                      double x = 0;
                      double y = 0;
                      double rotation = 0;
                      double scale = 1;

                      if (action == 'Walk') {
                        x = wave * 8;
                        y = wave.abs() * -8;
                      } else if (action == 'Run') {
                        x = wave * 16;
                        y = wave.abs() * -15;
                      } else if (action == 'Jump') {
                        y = -wave.abs() * 100;
                      } else if (action == 'Sit') {
                        y = 25;
                        rotation = 0.08;
                      } else if (action == 'Roar') {
                        scale = 1 + wave.abs() * 0.07;
                      } else if (action == 'Talk') {
                        scale = 1 + wave.abs() * 0.025;
                      } else if (action == 'Dance') {
                        rotation = wave * 0.18;
                      }

                      return Transform.translate(
                        offset: Offset(x, y),
                        child: Transform.rotate(
                          angle: rotation,
                          child: Transform.scale(
                            scale: scale,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/lion/01_full_lion_reference.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) {
                        return const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_not_supported,
                              size: 65,
                            ),
                            Text('Lion image not found'),
                            Text('Check assets/lion folder'),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            Text(
              'Current Action: $action',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text('Animation Actions'),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: actions
                  .map((name) => actionButton(name))
                  .toList(),
            ),

            const SizedBox(height: 12),

            Text('Animation Speed: ${speed.toStringAsFixed(1)}x'),

            Slider(
              value: speed,
              min: 0.5,
              max: 2.0,
              divisions: 3,
              label: '${speed.toStringAsFixed(1)}x',
              onChanged: (value) {
                setState(() {
                  speed = value;
                });

                if (action != 'Stop' && action != 'Sit') {
                  controller.duration = Duration(
                    milliseconds: (700 / speed).round(),
                  );
                }
              },
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
