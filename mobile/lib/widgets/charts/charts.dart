import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Horizontal bar chart (no external chart dependency).
class MetricBars extends StatelessWidget {
  final String title;
  final Map<String, double> values;
  final String highlight;
  final bool lowerIsBetter;
  final int decimals;
  const MetricBars({super.key, required this.title, required this.values, required this.highlight,
      this.lowerIsBetter = true, this.decimals = 4});

  @override
  Widget build(BuildContext context) {
    final maxV = values.values.fold<double>(0, (a, b) => b.abs() > a ? b.abs() : a);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      for (final e in values.entries)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            SizedBox(width: 112, child: Text(e.key, style: const TextStyle(fontSize: 12), maxLines: 2)),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: maxV == 0 ? 0 : (e.value.abs() / maxV).clamp(0.02, 1.0),
                  minHeight: 14,
                  backgroundColor: Colors.grey.withAlpha(40),
                  color: e.key == highlight ? AppColors.blue : Colors.blueGrey.shade300,
                ),
              ),
            ),
            SizedBox(width: 62, child: Text(e.value.toStringAsFixed(decimals), textAlign: TextAlign.end, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
          ]),
        ),
    ]);
  }
}

/// Predicted range band + predicted marker + asking-price marker.
class PriceComparisonBar extends StatelessWidget {
  final double low, predicted, high, asking;
  final Color askingColor;
  const PriceComparisonBar({super.key, required this.low, required this.predicted, required this.high,
      required this.asking, required this.askingColor});

  @override
  Widget build(BuildContext context) {
    final maxV = [high, asking].reduce((a, b) => a > b ? a : b) * 1.15;
    final minV = ([low, asking].reduce((a, b) => a < b ? a : b)) * 0.85;
    return LayoutBuilder(builder: (context, c) {
      double x(double v) => (v - minV) / (maxV - minV) * c.maxWidth;
      return SizedBox(
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 26, child: Container(height: 12, decoration: BoxDecoration(color: Colors.grey.withAlpha(50), borderRadius: BorderRadius.circular(6)))),
          Positioned(left: x(low), width: (x(high) - x(low)).clamp(4.0, c.maxWidth), top: 26,
              child: Container(height: 12, decoration: BoxDecoration(color: AppColors.blue.withAlpha(110), borderRadius: BorderRadius.circular(6)))),
          Positioned(left: x(predicted) - 2, top: 20, child: Container(width: 4, height: 24, color: AppColors.blue)),
          Positioned(left: x(asking) - 9, top: 4, child: Icon(Icons.arrow_drop_down_circle, color: askingColor, size: 18)),
          Positioned(left: x(asking) - 1.5, top: 22, child: Container(width: 3, height: 20, color: askingColor)),
        ]),
      );
    });
  }
}
