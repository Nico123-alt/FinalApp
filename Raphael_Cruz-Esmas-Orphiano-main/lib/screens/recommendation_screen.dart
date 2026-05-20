import 'package:flutter/material.dart';
import '../widgets/calorie_row.dart';

class RecommendationsScreen extends StatelessWidget {
  static const Color _accentColor = Color(0xFF35E8AE);

  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : Colors.black54;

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
                        'Recommendations',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Healthy picks for today',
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
            ),
            const SizedBox(height: 26),
            _buildSectionHeader(
              context,
              'Healthy Foods',
              Icons.restaurant_rounded,
            ),
            const SizedBox(height: 10),
            _buildFoodCard(
              context,
              'Avocado & Whole Toast',
              'Rich in healthy fats and high fiber.',
            ),
            _buildFoodCard(
              context,
              'Grilled Salmon & Quinoa',
              'High protein and rich in Omega-3.',
            ),
            _buildFoodCard(
              context,
              'Mixed Berry Yogurt Parfait',
              'Packed with antioxidants and probiotics.',
            ),
            const SizedBox(height: 24),

            _buildSectionHeader(
              context,
              "Today's Calorie Intake",
              Icons.calculate_rounded,
            ),
            const SizedBox(height: 10),
            _buildSurfaceCard(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daily estimates by weight class',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Divider(color: isDark ? const Color(0xFF222323) : null),
                  const CalorieRow(
                    weightRange: '50 - 60 kg',
                    calories: '1,600 - 1,900 kcal',
                  ),
                  const CalorieRow(
                    weightRange: '61 - 75 kg',
                    calories: '1,900 - 2,300 kcal',
                  ),
                  const CalorieRow(
                    weightRange: '76 - 90 kg',
                    calories: '2,300 - 2,700 kcal',
                  ),
                  const CalorieRow(
                    weightRange: '90+ kg',
                    calories: '2,700+ kcal',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionHeader(
              context,
              'Workout Routines',
              Icons.fitness_center_rounded,
            ),
            const SizedBox(height: 10),
            _buildWorkoutCard(
              context,
              'Cardio Blast',
              '30 Mins',
              'HIIT, Jumping Jacks, Running',
              const Color(0xFFFFB86B),
            ),
            _buildWorkoutCard(
              context,
              'Strength Training',
              '45 Mins',
              'Squats, Push-ups, Dumbbell rows',
              const Color(0xFF7BA7FF),
            ),
            _buildWorkoutCard(
              context,
              'Yoga & Flexibility',
              '20 Mins',
              'Sun salutations, Deep stretching',
              _accentColor,
            ),
            Text(
              'Recommendations are general wellness guidance.',
              style: TextStyle(
                color: mutedColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurfaceCard(BuildContext context, {required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF050606) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFF222323) : const Color(0xFFE1E7E5),
        ),
      ),
      child: child,
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, color: _accentColor, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  Widget _buildFoodCard(
    BuildContext context,
    String title,
    String description,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : Colors.black54;

    return _buildSurfaceCard(
      context,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.eco_rounded, color: _accentColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(description, style: TextStyle(color: mutedColor)),
      ),
    );
  }

  Widget _buildWorkoutCard(
    BuildContext context,
    String title,
    String duration,
    String description,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : Colors.black54;

    return _buildSurfaceCard(
      context,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.play_circle_fill_rounded, color: color, size: 34),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              duration,
              style: TextStyle(
                fontSize: 12,
                color: mutedColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        subtitle: Text(description, style: TextStyle(color: mutedColor)),
      ),
    );
  }
}
