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
      theme: ThemeData(
        colorSchemeSeed: Colors.orange,
        useMaterial3: true,
      ),
      home: const LionPartsScreen(),
    );
  }
}

class LionPartsScreen extends StatelessWidget {
  const LionPartsScreen({super.key});

  final List<Map<String, String>> parts = const [
    {
      'name': 'Lion Head',
      'file': 'assets/lion/head_roar_reference.png',
    },
    {
      'name': 'Lion Body',
      'file': 'assets/lion/body_reference_not_separated.png',
    },
    {
      'name': 'Front Leg A',
      'file': 'assets/lion/front_leg_A_reference.png',
    },
    {
      'name': 'Front Leg B',
      'file': 'assets/lion/front_leg_B_reference.png',
    },
    {
      'name': 'Back Leg A',
      'file': 'assets/lion/back_leg_A_reference.png',
    },
    {
      'name': 'Back Leg B',
      'file': 'assets/lion/back_leg_B_reference.png',
    },
    {
      'name': 'Lion Tail',
      'file': 'assets/lion/tail_reference.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animal Toon Studio'),
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'LION CHARACTER PARTS',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: parts.length,
              itemBuilder: (context, index) {
                final part = parts[index];

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          color: const Color(0xFFE7F3DC),
                          padding: const EdgeInsets.all(8),
                          child: Image.asset(
                            part['file']!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) {
                              return const Icon(
                                Icons.broken_image,
                                size: 50,
                                color: Colors.red,
                              );
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          part['name']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
