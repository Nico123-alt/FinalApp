import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/weight_tracker_controller.dart';

class WeightTrackerScreen extends StatefulWidget {
  const WeightTrackerScreen({super.key});

  @override
  State<WeightTrackerScreen> createState() => _WeightTrackerScreenState();
}

class _WeightTrackerScreenState extends State<WeightTrackerScreen> {
  final controller = WeightTrackerController();

  @override
  void initState() {
    super.initState();
    controller.loadEntries().then((_) {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF6FAF8),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 96),
          children: [
            Row(
              children: [
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? const Color(0xFF111212)
                        : const Color(0xFFEAF4F0),
                    foregroundColor: isDark ? Colors.white : Colors.black,
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weight & BMI Tracker',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Track your weight & BMI over time',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ), //Title
            const SizedBox(height: 26),
            //1st Start
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TOP TEXT
                  const Text(
                    'Latest Entry',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    controller.latestDate,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),

                  const SizedBox(height: 28),

                  // WEIGHT + BMI + STATUS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // WEIGHT
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                controller.latestEntry?.weight.toStringAsFixed(
                                      0,
                                    ) ??
                                    '--',
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(width: 4),

                              const Padding(
                                padding: EdgeInsets.only(bottom: 6),
                                child: Text(
                                  'kg',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Weight',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),

                      // BMI
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.latestEntry?.bmi.toStringAsFixed(1) ??
                                '--',
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'BMI',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),

                      // STATUS
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),

                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E3A34)
                              : const Color(0xFFDDF8EA),

                          borderRadius: BorderRadius.circular(30),
                        ),

                        child: Text(
                          controller.bmiStatus,

                          style: TextStyle(
                            fontWeight: FontWeight.bold,

                            color: isDark
                                ? const Color(0xFF7CFFD0)
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ), //1st End
            const SizedBox(height: 10),
            Container(
              //2nd Start
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade300),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TITLE ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Progress Overview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        Icons.analytics_rounded,
                        color: Color(0xFF35E0A1),
                        size: 40,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    height: 220,
                    child: controller.entries.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 60),
                              child: Text(
                                'No entries yet',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            height: 220,
                            child: LineChart(
                              LineChartData(
                                gridData: FlGridData(show: false),

                                borderData: FlBorderData(
                                  show: true,
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                ),

                                titlesData: FlTitlesData(
                                  topTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),

                                  rightTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),

                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 30,
                                    ),
                                  ),

                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,

                                      interval: 1,

                                      reservedSize: 42,

                                      getTitlesWidget: (value, meta) {
                                        final dates = controller.chartDates;

                                        int index = value.toInt();

                                        if (index < 0 ||
                                            index >= dates.length) {
                                          return const SizedBox();
                                        }

                                        return SideTitleWidget(
                                          axisSide: meta.axisSide,

                                          child: Transform.rotate(
                                            angle: -0.4,

                                            child: Text(
                                              dates[index],
                                              style: const TextStyle(
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                minX: 0,
                                maxX: (controller.chartDates.length - 1)
                                    .toDouble(),

                                minY:
                                    controller.entries
                                        .map((e) => e.weight)
                                        .reduce((a, b) => a < b ? a : b) -
                                    1,

                                maxY:
                                    controller.entries
                                        .map((e) => e.weight)
                                        .reduce((a, b) => a > b ? a : b) +
                                    1,

                                lineBarsData: [
                                  LineChartBarData(
                                    isCurved: controller.entries.length > 2,

                                    color: const Color(0xFF35E0A1),

                                    barWidth: 4,

                                    dotData: FlDotData(show: true),

                                    spots: controller.chartSpots,
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ), //2nd End
            const SizedBox(height: 10),
            Container(
              //3rd Start
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade300),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TITLE
                  const Text(
                    'Add New Entry',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 24),

                  // INPUTS
                  Row(
                    children: [
                      // WEIGHT FIELD
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Weight (kg)',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: controller.weightController,
                              keyboardType: TextInputType.number,

                              decoration: InputDecoration(
                                hintText: 'e.g. 72.4',
                                hintStyle: TextStyle(
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black38,
                                ),

                                filled: true,
                                fillColor: isDark
                                    ? const Color(0xFF111212)
                                    : Colors.white,

                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 18,
                                ),

                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),

                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),

                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF35E0A1),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 14),

                      // HEIGHT FIELD
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Height (cm)',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: controller.heightController,
                              keyboardType: TextInputType.number,

                              decoration: InputDecoration(
                                hintText: 'e.g. 180',
                                hintStyle: TextStyle(
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black38,
                                ),

                                filled: true,
                                fillColor: isDark
                                    ? const Color(0xFF111212)
                                    : Colors.white,

                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 18,
                                ),

                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),

                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),

                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF35E0A1),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 58,

                    child: ElevatedButton(
                      onPressed: () async {
                        await controller.saveEntry();
                        setState(() {});
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF35E0A1),

                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),

                      child: const Text(
                        'Save Entry',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ), //3rd End
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
