import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const AnimalToonApp());

class AnimalToonApp extends StatelessWidget {
  const AnimalToonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animal Toon Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7357D9)),
        useMaterial3: true,
      ),
      home: const EditorPage(),
    );
  }
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  File? _character;
  final List<Offset> _joints = [];
  double _frame = 0;
  bool _showRig = true;
  String _tool = 'Select';

  Future<void> _importPng() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );
    if (file != null) {
      setState(() {
        _character = File(file.path);
        _joints.clear();
      });
    }
  }

  void _canvasTap(TapDownDetails details, Size size) {
    if (_tool != 'Add bone') return;
    final p = details.localPosition;
    setState(() => _joints.add(Offset(p.dx / size.width, p.dy / size.height)));
  }

  void _showExportInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('MP4 export — coming in V1.5'),
        content: const Text(
          'This starter version supports PNG import, a character workspace, '
          'bone-joint placement and a basic timeline. The next development '
          'stage will add connected bones, inverse kinematics, keyframes '
          'and MP4 rendering.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animal Toon Studio'),
        actions: [
          IconButton(
            tooltip: 'Export video',
            onPressed: _showExportInfo,
            icon: const Icon(Icons.video_file_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Material(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    _toolButton(Icons.image_outlined, 'Import', _importPng),
                    _toolButton(Icons.near_me_outlined, 'Select',
                        () => setState(() => _tool = 'Select')),
                    _toolButton(Icons.account_tree_outlined, 'Add bone',
                        () => setState(() => _tool = 'Add bone')),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Show/hide rig points',
                      onPressed: () => setState(() => _showRig = !_showRig),
                      icon: Icon(_showRig
                          ? Icons.visibility
                          : Icons.visibility_off),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    return GestureDetector(
                      onTapDown: (d) => _canvasTap(d, size),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9ECF2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blueGrey.shade100),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_character != null)
                              Center(
                                child: Image.file(
                                  _character!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text(
                                    'Could not load this image.',
                                  ),
                                ),
                              )
                            else
                              const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.pets,
                                        size: 58, color: Colors.blueGrey),
                                    SizedBox(height: 12),
                                    Text(
                                      'Import a transparent PNG character',
                                      style: TextStyle(
                                        color: Colors.blueGrey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      'Choose Import to get started',
                                      style: TextStyle(color: Colors.blueGrey),
                                    ),
                                  ],
                                ),
                              ),
                            if (_showRig)
                              CustomPaint(
                                painter: JointPainter(_joints),
                                size: Size.infinite,
                              ),
                            Positioned(
                              left: 10,
                              bottom: 10,
                              child: Chip(
                                label: Text('Tool: $_tool'),
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  const Text('Timeline',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('${_frame.toStringAsFixed(0)} / 60 frames'),
                ],
              ),
            ),
            Slider(
              value: _frame,
              min: 0,
              max: 60,
              divisions: 60,
              label: 'Frame ${_frame.toInt()}',
              onChanged: (v) => setState(() => _frame = v),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _frame = 0),
                      icon: const Icon(Icons.skip_previous),
                      label: const Text('Start'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _showExportInfo,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Preview'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showExportInfo,
                      icon: const Icon(Icons.movie_creation_outlined),
                      label: const Text('Export'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolButton(IconData icon, String label, VoidCallback onPressed) {
    final selected = _tool == label;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 19),
        label: Text(label),
        style: TextButton.styleFrom(
          backgroundColor:
              selected ? Theme.of(context).colorScheme.secondaryContainer : null,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

class JointPainter extends CustomPainter {
  final List<Offset> joints;
  JointPainter(this.joints);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFFDB4B54)
      ..strokeWidth = 2.5;
    final point = Paint()
      ..color = const Color(0xFFDB4B54)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < joints.length; i++) {
      final p = Offset(joints[i].dx * size.width, joints[i].dy * size.height);
      if (i > 0) {
        final prev =
            Offset(joints[i - 1].dx * size.width, joints[i - 1].dy * size.height);
        canvas.drawLine(prev, p, line);
      }
      canvas.drawCircle(p, 6, point);
      canvas.drawCircle(
        p,
        9,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant JointPainter oldDelegate) =>
      oldDelegate.joints != joints;
}
