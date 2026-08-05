import 'package:flutter/material.dart';
import 'package:weider/core/constants/intervals/intervals.dart';

import '../../../../../core/theme/app_colors.dart';

class SubscriptionSelector extends StatelessWidget {
  final Intervals selectedPlan;
  final ValueChanged<Intervals> onChanged;

  const SubscriptionSelector({
    super.key,
    required this.selectedPlan,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _item("1 MO", Intervals.month),
        _item("3 MO", Intervals.threeMonth),
        _item("6 MO", Intervals.sixMonth),
        _item("1 YR", Intervals.year),
      ],
    );
  }

  Widget _item(String title, Intervals intervalMonths) {
    final selected = selectedPlan == intervalMonths;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          onTap: () => onChanged(intervalMonths),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: selected
                  ? AppColors.primaryOpacity10
                  : AppColors.surfaceBright,
              border: Border.all(
                color: selected ? AppColors.primary : Colors.white24,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.primaryOpacity20,
                        blurRadius: 15,
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                title,
                style: TextStyle(
                  color: selected ? AppColors.primary : Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
