import 'package:flutter/material.dart';
import 'dart:math';

enum WeightUnit { kg, lb }
enum HeightUnit { cm, meter, feetInch }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Controllers
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightCmController = TextEditingController();
  final TextEditingController heightMController = TextEditingController();
  final TextEditingController feetController = TextEditingController();
  final TextEditingController inchController = TextEditingController();

  WeightUnit selectedWeightUnit = WeightUnit.kg;
  HeightUnit selectedHeightUnit = HeightUnit.cm;

  double? bmiResult;
  String bmiStatus = "";
  Color resultColor = Colors.black;

  void calculateBMI() {
    // 1️⃣ Validate weight
    final weightText = weightController.text.trim();
    if (weightText.isEmpty) {
      showError("Weight cannot be empty.");
      return;
    }

    final weight = double.tryParse(weightText);
    if (weight == null || weight <= 0) {
      showError("Please enter a valid positive weight.");
      return;
    }

    // Convert weight to kg if lb
    final weightInKg = selectedWeightUnit == WeightUnit.kg ? weight : weight * 0.453592;

    // 2️⃣ Validate height
    double? heightInMeters;

    switch (selectedHeightUnit) {
      case HeightUnit.cm:
        final heightText = heightCmController.text.trim();
        if (heightText.isEmpty) {
          showError("Height cannot be empty.");
          return;
        }
        final heightCm = double.tryParse(heightText);
        if (heightCm == null || heightCm <= 0) {
          showError("Please enter a valid positive height in cm.");
          return;
        }
        heightInMeters = heightCm / 100;
        break;

      case HeightUnit.meter:
        final heightText = heightMController.text.trim();
        if (heightText.isEmpty) {
          showError("Height cannot be empty.");
          return;
        }
        final heightM = double.tryParse(heightText);
        if (heightM == null || heightM <= 0) {
          showError("Please enter a valid positive height in meters.");
          return;
        }
        heightInMeters = heightM;
        break;

      case HeightUnit.feetInch:
        final feetText = feetController.text.trim();
        final inchText = inchController.text.trim();

        double feet = double.tryParse(feetText) ?? 0;
        double inch = double.tryParse(inchText) ?? 0;

        if (feet <= 0 && inch <= 0) {
          showError("Please enter valid feet and inch values.");
          return;
        }

        // Auto carry inches >= 12
        if (inch >= 12) {
          feet += (inch ~/ 12);
          inch = inch % 12;
        }

        heightInMeters = ((feet * 12) + inch) * 0.0254;
        break;
    }

    // 3️⃣ Calculate BMI
    final bmi = weightInKg / pow(heightInMeters, 2);
    updateBMIStatus(bmi);
  }


  void updateBMIStatus(double bmi) {
    setState(() {
      bmiResult = bmi;
      if (bmi < 18.5) {
        bmiStatus = "Underweight";
        resultColor = Colors.blueAccent;
      } else if (bmi < 25) {
        bmiStatus = "Normal";
        resultColor = Colors.green;
      } else if (bmi < 30) {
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
        title: const Text("BMI Calculator",
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("Weight Unit",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<WeightUnit>(
            segments: const [
              ButtonSegment(value: WeightUnit.kg, label: Text("KG")),
              ButtonSegment(value: WeightUnit.lb, label: Text("LB")),
            ],
            selected: {selectedWeightUnit},
            onSelectionChanged: (v) => setState(() => selectedWeightUnit = v.first),
          ),

          const SizedBox(height: 16),
          TextFormField(
            controller: weightController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: "Weight (${selectedWeightUnit == WeightUnit.kg ? 'kg' : 'lb'})",
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.monitor_weight_outlined),
            ),
          ),

          const SizedBox(height: 20),
          const Text("Height Unit",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<HeightUnit>(
            segments: const [
              ButtonSegment(value: HeightUnit.cm, label: Text("CM")),
              ButtonSegment(value: HeightUnit.meter, label: Text("M")),
              ButtonSegment(value: HeightUnit.feetInch, label: Text("FT/IN")),
            ],
            selected: {selectedHeightUnit},
            onSelectionChanged: (v) => setState(() => selectedHeightUnit = v.first),
          ),

          const SizedBox(height: 16),
          if (selectedHeightUnit == HeightUnit.cm)
            TextFormField(
              controller: heightCmController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Height (cm)",
                border: OutlineInputBorder(),
              ),
            ),
          if (selectedHeightUnit == HeightUnit.meter)
            TextFormField(
              controller: heightMController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Height (m)",
                border: OutlineInputBorder(),
              ),
            ),
          if (selectedHeightUnit == HeightUnit.feetInch)
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: feetController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Inch (")',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),

          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: calculateBMI,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.deepPurple,
              ),
              child: const Text(
                "Calculate BMI",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),

          const SizedBox(height: 30),
          if (bmiResult != null)
            Card(
              elevation: 5,
              margin: const EdgeInsets.only(top: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      "Your BMI Result",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      bmiResult!.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: resultColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Chip(
                      label: Text(
                        bmiStatus,
                        style: const TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      backgroundColor: resultColor,
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
