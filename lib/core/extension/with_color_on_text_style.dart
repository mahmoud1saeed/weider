import 'package:flutter/material.dart';

extension WithColorOnContext on TextStyle {
  TextStyle withColor(Color color) => copyWith(color: color);
}
