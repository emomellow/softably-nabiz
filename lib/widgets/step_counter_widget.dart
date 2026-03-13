import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';

class SoftablyStepCounter extends StatefulWidget {
  const SoftablyStepCounter({super.key});

  @override
  State<SoftablyStepCounter> createState() => _SoftablyStepCounterState();
}

class _SoftablyStepCounterState extends State<SoftablyStepCounter> {
  late Stream<StepCount> _stepCountStream;
  String _steps = '0';
  int _goal = 10000; // Günlük hedef

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  void onStepCount(StepCount event) {
    setState(() {
      _steps = event.steps.toString();
    });
  }

  void onStepCountError(error) {
    setState(() {
      _steps = '0'; // Sensör hatası durumunda
    });
  }

  void initPlatformState() {
    _stepCountStream = Pedometer.stepCountStream;
    _stepCountStream.listen(onStepCount).onError(onStepCountError);
  }

  @override
  Widget build(BuildContext context) {
    int currentSteps = int.parse(_steps);
    double progress = (currentSteps / _goal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.orange.withOpacity(0.1), blurRadius: 20, spreadRadius: 5)
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Arka plan halkası
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: 1,
                  strokeWidth: 12,
                  color: Colors.orange.shade50,
                ),
              ),
              // İlerleme halkası
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  color: Colors.orange.shade800,
                ),
              ),
              // İçerik
              Column(
                children: [
                  Icon(Icons.directions_run_rounded, size: 40, color: Colors.orange.shade800),
                  Text(
                    _steps,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Hedef: $_goal",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoTile(Icons.local_fire_department_rounded, "${(currentSteps * 0.04).toStringAsFixed(1)}", "kcal"),
              _infoTile(Icons.straighten_rounded, "${(currentSteps * 0.00075).toStringAsFixed(2)}", "km"),
              _infoTile(Icons.timer_rounded, "${(currentSteps / 100).toInt()}", "dk"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String value, String unit) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey.shade400, size: 20),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(unit, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}