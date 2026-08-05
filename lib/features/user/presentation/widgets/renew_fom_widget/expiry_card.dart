import 'package:flutter/material.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/utils/end_date_calc.dart';

class ExpiryCard extends StatelessWidget {
  const ExpiryCard({
    super.key,
    required this.startDate,
    required this.intervals,
  });
  final DateTime startDate;
  final Intervals intervals;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xff34104D), Color(0xff51206D)],
        ),
      ),
      child: Row(
        children: [
          Row(
            children: [
              Icon(Icons.access_time, color: Color(0xffD8A8FF)),
              SizedBox(width: 10),
              Text(
                context.l10n.newExpiryDate,
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          Expanded(
            child: Text(
              textAlign: TextAlign.end,
              calcSubscriptonEndDate(startDate, intervals).toFullYearMonthDay,
              style: TextStyle(
                color: Color(0xffD8A8FF),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
