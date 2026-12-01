
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const AnimalToonStudio());

class AnimalToonStudio extends StatelessWidget {
  const AnimalToonStudio({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const AnimationScreen(),
    );
  }
}

class AnimationScreen extends StatefulWidget {
  const AnimationScreen({super.key});

  @override
  State<AnimationScreen> createState() => _AnimationScreenState();
}

class _AnimationScreenState extends State<AnimationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  String action = 'Idle';
  double speed = 1;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  void play(String name) {
    setState(() => action = name);
    controller.stop();
    controller.duration =
        Duration(milliseconds: (700 / speed).round());

    if (['Walk', 'Run', 'Roar', 'Talk'].contains(name)) {
      controller.repeat(reverse: true);
    } else if (name == 'Jump') {
      controller.forward(from: 0).then((_) {
        if (mounted && action == 'Jump') controller.reverse();
      });
    } else if (name == 'Sit') {
      controller.forward();
    } else {
      controller.value = 0;
    }
  }

  void stop() {
    controller.stop();
    controller.value = 0;
    setState(() => action = 'Idle');
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget actionButton(String name, IconData icon) {
    return ElevatedButton.icon(
      onPressed: () => play(name),
      icon: Icon(icon, size: 19),
      label: Text(name),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            action == name ? Colors.orange : Colors.blueGrey,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 13),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ANIMAL TOON STUDIO'),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          const Text('MY ANIMATION STUDIO',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Character: Lion | Action: $action'),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xffd8edff),
                borderRadius: BorderRadius.circular(18),
              ),
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: LionPainter(
                      progress: controller.value,
                      action: action,
                    ),
                    child: const SizedBox.expand(),
                  );
                },
              ),
            ),
          ),
          const Text('CHOOSE ANIMATION',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold)),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                actionButton('Walk', Icons.directions_walk),
                actionButton('Run', Icons.directions_run),
                actionButton('Jump', Icons.arrow_upward),
                actionButton('Sit', Icons.chair),
                actionButton('Roar', Icons.volume_up),
                actionButton('Talk', Icons.chat),
                ElevatedButton.icon(
                  onPressed: stop,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Text('Animation Speed'),
          Slider(
            value: speed,
            min: 0.5,
            max: 2,
            divisions: 6,
            label: '${speed.toStringAsFixed(1)}x',
            onChanged: (value) {
              setState(() => speed = value);
              play(action);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class LionPainter extends CustomPainter {
  final double progress;
  final String action;

  LionPainter({required this.progress, required this.action});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 360, size.height / 300);
    canvas.save();
    canvas.translate(
      (size.width - 360 * scale) / 2,
      (size.height - 300 * scale) / 2,
    );
    canvas.scale(scale);

    final ground = Paint()..color = const Color(0xff83bd73);
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(180, 260),
          width: 250,
          height: 20),
      ground,
    );

    final bounce = action == 'Jump'
        ? -65 * math.sin(progress * math.pi)
        : 0.0;

    final bob = (action == 'Walk' || action == 'Run')
        ? math.sin(progress * math.pi * 2) *
            (action == 'Run' ? 12 : 5)
        : 0.0;

    canvas.translate(0, bounce + bob);

    final orange = Paint()..color = const Color(0xffffa629);
    final darkOrange = Paint()..color = const Color(0xffd96c16);
    final brown = Paint()..color = const Color(0xff78421e);
    final black = Paint()..color = Colors.black;
    final cream = Paint()..color = const Color(0xffffe0a3);
    final white = Paint()..color = Colors.white;

    // Tail
    final tail = Path()
      ..moveTo(90, 160)
      ..cubicTo(45, 140, 60, 90, 38, 100);
    canvas.drawPath(
      tail,
      Paint()
        ..color = const Color(0xffffa629)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(36, 99), 10, brown);

    // Body
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(165, 165),
          width: 155,
          height: 90),
      orange,
    );

    // Legs
    final legSwing = (action == 'Walk' || action == 'Run')
        ? math.sin(progress * math.pi * 2) * 17
        : 0.0;

    void leg(double x, double y, double swing) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(swing * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-10, 0, 21, 65),
          const Radius.circular(10),
        ),
        orange,
      );
      canvas.drawOval(
          const Rect.fromLTWH(-13, 53, 28, 15), brown);
      canvas.restore();
    }

    leg(120, 185, legSwing);
    leg(165, 185, -legSwing);
    leg(205, 185, -legSwing);
    leg(220, 185, legSwing);

    // Mane
    canvas.drawCircle(const Offset(250, 110), 67, darkOrange);
    for (int i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      canvas.drawCircle(
        Offset(250 + 64 * math.cos(angle),
            110 + 64 * math.sin(angle)),
        14,
        darkOrange,
      );
    }

    // Face
    canvas.drawCircle(const Offset(250, 110), 48, orange);

    // Ears
    canvas.drawCircle(const Offset(215, 73), 14, orange);
    canvas.drawCircle(const Offset(285, 73), 14, orange);
    canvas.drawCircle(const Offset(215, 73), 7, brown);
    canvas.drawCircle(const Offset(285, 73), 7, brown);

    // Eyes
    canvas.drawCircle(const Offset(233, 103), 6, white);
    canvas.drawCircle(const Offset(267, 103), 6, white);
    canvas.drawCircle(const Offset(235, 104), 3, black);
    canvas.drawCircle(const Offset(269, 104), 3, black);

    // Muzzle
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(250, 131),
          width: 47,
          height: 30),
      cream,
    );
    canvas.drawCircle(const Offset(250, 122), 7, brown);

    // Animated mouth
    double mouthOpen = 0;
    if (action == 'Talk') {
      mouthOpen = 7 + 13 * progress;
    } else if (action == 'Roar') {
      mouthOpen = 10 + 20 * progress;
    }

    if (mouthOpen > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(250, 141),
          width: 23,
          height: mouthOpen,
        ),
        black,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(238, 137)
          ..quadraticBezierTo(250, 149, 262, 137),
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LionPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.action != action;
}
