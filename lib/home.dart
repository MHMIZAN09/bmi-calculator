import 'package:flutter/material.dart';
import 'dart:math';

enum HeightTypes { cm, feetInch }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Controllers
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightCmController = TextEditingController();
  final TextEditingController feetController = TextEditingController();
  final TextEditingController inchController = TextEditingController();

  HeightTypes heightTypes = HeightTypes.cm;

  double? bmiResult;
  String bmiStatus = "";
  Color resultColor = Colors.black;

  void calculateBMI() {
    final weight = double.tryParse(weightController.text);
    double? heightInMeters;

    if (weight == null || weight <= 0) {
      showError("Please enter a valid weight.");
      return;
    }

    if (heightTypes == HeightTypes.cm) {
      final heightCm = double.tryParse(heightCmController.text);
      if (heightCm == null || heightCm <= 0) {
        showError("Please enter a valid height in cm.");
        return;
      }
      heightInMeters = heightCm / 100;
    } else {
      final feet = double.tryParse(feetController.text);
      final inch = double.tryParse(inchController.text);
      if (feet == null || inch == null || (feet <= 0 && inch <= 0)) {
        showError("Please enter valid feet and inch values.");
        return;
      }
      heightInMeters = ((feet * 12) + inch) * 0.0254;
    }

    final bmi = weight / pow(heightInMeters, 2);
    setState(() {
      bmiResult = bmi;
      if (bmi < 18.5) {
        bmiStatus = "Underweight";
        resultColor = Colors.blueAccent;
      } else if (bmi < 24.9) {
        bmiStatus = "Normal";
        resultColor = Colors.green;
      } else if (bmi < 29.9) {
        bmiStatus = "Overweight";
        resultColor = Colors.orangeAccent;
      } else {
        bmiStatus = "Obese";
        resultColor = Colors.redAccent;
      }
    });
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Calculator",style: TextStyle(
          color: Colors.white
        ),),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Weight Input
          TextFormField(
            controller: weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Weight (kg)",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.monitor_weight_outlined),
            ),
          ),

          const SizedBox(height: 20),

          // Height Section
          const Text(
            "Height Unit",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SegmentedButton<HeightTypes>(
            segments: const [
              ButtonSegment<HeightTypes>(
                value: HeightTypes.cm,
                label: Text("CM"),
                icon: Icon(Icons.straighten),
              ),
              ButtonSegment<HeightTypes>(
                value: HeightTypes.feetInch,
                label: Text("Feet/Inch"),
                icon: Icon(Icons.height),
              ),
            ],
            selected: {heightTypes},
            onSelectionChanged: (value) {
              setState(() {
                heightTypes = value.first;
              });
            },
          ),

          const SizedBox(height: 20),

          if (heightTypes == HeightTypes.cm) ...[
            TextFormField(
              controller: heightCmController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Height (cm)",
                border: OutlineInputBorder(),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: feetController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Feet (')",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: inchController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Inch (")',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 30),

          // Calculate Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: calculateBMI,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.deepPurple,
              ),
              child: const Text(
                "Show Result",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Result Section
          if (bmiResult != null) ...[
            Center(
              child: Column(
                children: [
                  const Text(
                    "Your BMI Result:",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    bmiResult!.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: resultColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Status: $bmiStatus",
                    style: TextStyle(
                      fontSize: 20,
                      color: resultColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
