import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/measurement.dart';

class MeasurementChart extends StatelessWidget {
  final List<Measurement> data;
  final Color color;

  const MeasurementChart({super.key, required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    // Grafikte en fazla son 7 veriyi gösterelim
    List<Measurement> chartData = data.reversed.toList();
    if (chartData.length > 7) {
      chartData = chartData.sublist(chartData.length - 7);
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false), // Sade görünüm için başlıkları kapattık
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: chartData.asMap().entries.map((e) {
                // Değer içindeki sayısal kısmı ayıkla (Örn: "12/8" -> 12 veya "110" -> 110)
                double val = double.tryParse(e.value.value.split('/')[0]) ?? 0;
                return FlSpot(e.key.toDouble(), val);
              }).toList(),
              isCurved: true,
              color: color,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: color.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}