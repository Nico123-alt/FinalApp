import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/weight_entry_model.dart';
import '../services/weight_tracker_service.dart';

class WeightTrackerController extends ChangeNotifier {
  WeightTrackerController({WeightTrackerService? weightTrackerService})
    : _weightTrackerService = weightTrackerService ?? WeightTrackerService();

  final WeightTrackerService _weightTrackerService;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  List<WeightEntryModel> entries = [];

  WeightEntryModel? get latestEntry {
    if (entries.isEmpty) return null;
    return entries.last;
  }

  String get bmiStatus {
    final bmi = latestEntry?.bmi;
    if (bmi == null) return '--';

    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Future<void> saveEntry() async {
    final weight = double.tryParse(weightController.text);
    final height = double.tryParse(heightController.text);

    if (weight == null || height == null || weight <= 0 || height <= 0) {
      return;
    }

    await _weightTrackerService.saveEntry(
      weight: weight,
      heightCentimeters: height,
    );
    await loadEntries();

    weightController.clear();
    heightController.clear();
    notifyListeners();
  }

  Future<void> loadEntries() async {
    entries = await _weightTrackerService.loadEntries();
    notifyListeners();
  }

  List<FlSpot> get chartSpots {
    if (entries.length == 1) {
      return [FlSpot(0, entries.first.weight), FlSpot(1, entries.first.weight)];
    }

    return [
      for (var i = 0; i < entries.length; i++)
        FlSpot(i.toDouble(), entries[i].weight),
    ];
  }

  List<String> get chartDates {
    return entries
        .map((entry) => '${entry.date.month}/${entry.date.day}')
        .toList();
  }

  String get latestDate {
    final date = latestEntry?.date;
    if (date == null) return '--';

    return '${_monthName(date.month)} ${date.day}, ${date.year}';
  }

  String _monthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month];
  }

  @override
  void dispose() {
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }
}
