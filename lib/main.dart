import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  // ---------------- Part 1 State ----------------
  String petName = "Your Pet";
  int happinessLevel = 50; // 0..100
  int hungerLevel = 50; // 0..100

  final TextEditingController _nameCtrl = TextEditingController();

  Timer? _hungerTimer;
  Timer? _winTimer;
  DateTime? _happyStart;

  // ---------------- Part 2 (Grad Features) ----------------
  double energyLevel = 0.7; // 0..1
  String activity = "Run";

  @override
  void initState() {
    super.initState();

    // Auto hunger every 30 seconds
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _autoIncreaseHunger();
    });

    // Win checker every 1 second
    _winTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _checkWinCondition();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _nameCtrl.dispose();
    super.dispose();
  }

  // ---------------- Helpers ----------------
  Color _moodColor(int happiness) {
    if (happiness > 70) return Colors.green;
    if (happiness >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodText(int happiness) {
    if (happiness > 70) return "Happy 😊";
    if (happiness >= 30) return "Neutral 😐";
    return "Unhappy 😢";
  }

  void _clampAll() {
    happinessLevel = happinessLevel.clamp(0, 100);
    hungerLevel = hungerLevel.clamp(0, 100);
    energyLevel = energyLevel.clamp(0.0, 1.0);
  }

  void _showDialog(String title, String msg) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // ---------------- Win / Loss Conditions ----------------
  void _checkLossCondition() {
    // Loss: Hunger reaches 100 AND Happiness drops to 10
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _showDialog("Game Over", "Your pet is starving and very unhappy 😵");
    }
  }

  void _checkWinCondition() {
    // Win: Happiness > 80 for 3 minutes
    if (happinessLevel > 80) {
      _happyStart ??= DateTime.now();
      final elapsed = DateTime.now().difference(_happyStart!);
      if (elapsed >= const Duration(minutes: 3)) {
        _showDialog("You Win! 🎉", "Your pet stayed happy (>80) for 3 minutes!");
        _happyStart = null;
      }
    } else {
      _happyStart = null;
    }
  }

  // ---------------- Game Logic ----------------
  void _autoIncreaseHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) hungerLevel = 100;

      if (hungerLevel >= 80) happinessLevel -= 5;

      _clampAll();
      _checkLossCondition();
    });
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      hungerLevel += 5;

      // energy decreases on play
      energyLevel -= 0.08;

      _clampAll();
      _checkLossCondition();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 15;

      // update happiness based on hunger
      if (hungerLevel < 30) {
        happinessLevel -= 10;
      } else {
        happinessLevel += 5;
      }

      // eating boosts energy slightly
      energyLevel += 0.05;

      _clampAll();
      _checkLossCondition();
    });
  }

  // Part 2: Dropdown activity + logic
  void _doSelectedActivity() {
    setState(() {
      switch (activity) {
        case "Sleep":
          energyLevel += 0.25;
          hungerLevel += 8;
          happinessLevel += 2;
          break;
        case "Run":
          happinessLevel += 12;
          hungerLevel += 10;
          energyLevel -= 0.18;
          break;
        case "Train":
          happinessLevel += 6;
          hungerLevel += 8;
          energyLevel -= 0.12;
          break;
      }

      _clampAll();
      _checkLossCondition();
    });
  }

  void _setName() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => petName = name);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Digital Pet")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Name customization
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: "Enter pet name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _setName, child: const Text("Set")),
              ],
            ),

            const SizedBox(height: 16),

            Text("Name: $petName", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 6),
            Text("Mood: ${_moodText(happinessLevel)}",
                style: const TextStyle(fontSize: 18)),

            const SizedBox(height: 16),

            // Pet image tinted based on happiness
            Expanded(
              child: Center(
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    _moodColor(happinessLevel),
                    BlendMode.modulate,
                  ),
                  child: Image.asset(
                    "assets/pet_image.png", // <--- IMPORTANT
                    width: 220,
                    height: 220,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // Stats
            Text("Happiness: $happinessLevel", style: const TextStyle(fontSize: 18)),
            Text("Hunger: $hungerLevel", style: const TextStyle(fontSize: 18)),

            const SizedBox(height: 10),

            // Energy bar (Part 2 feature)
            Row(
              children: [
                const Text("Energy: "),
                Expanded(child: LinearProgressIndicator(value: energyLevel)),
                const SizedBox(width: 8),
                Text("${(energyLevel * 100).round()}%"),
              ],
            ),

            const SizedBox(height: 12),

            // Activity dropdown + Do button (Part 2 features)
            Row(
              children: [
                const Text("Activity: "),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: activity,
                  items: const [
                    DropdownMenuItem(value: "Run", child: Text("Run")),
                    DropdownMenuItem(value: "Sleep", child: Text("Sleep")),
                    DropdownMenuItem(value: "Train", child: Text("Train")),
                  ],
                  onChanged: (v) => setState(() => activity = v ?? "Run"),
                ),
                const Spacer(),
                ElevatedButton(onPressed: _doSelectedActivity, child: const Text("Do")),
              ],
            ),

            const SizedBox(height: 12),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: _playWithPet, child: const Text("Play")),
                ElevatedButton(onPressed: _feedPet, child: const Text("Feed")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
