import 'package:flutter/material.dart';
import 'package:weider/core/theme/fonts/text_styles.dart';

extension TextStyleOnContext on BuildContext {

  TextStyle get reg10 => TextStyles.reg10;
  TextStyle get reg12 => TextStyles.reg12;
  TextStyle get reg16 => TextStyles.reg16;
  TextStyle get med12 => TextStyles.med12;
  TextStyle get med14 => TextStyles.med14;
  TextStyle get semiB14 => TextStyles.semiB14;
  TextStyle get semiB16 => TextStyles.semiB16;
  TextStyle get semiB18 => TextStyles.semiB18;
  TextStyle get semiB20 => TextStyles.semiB20;
  TextStyle get b32 => TextStyles.b32;
  TextStyle get extraB40 => TextStyles.extraB40;



  // double _deviceFontScale() {
  //   return switch (deviceType) {
  //     DeviceType.desktop => 1.5,
  //     DeviceType.tablet => 1.25,
  //     DeviceType.mobile => 1,
  //   };
  // }

  // double _textScale(double fontSize) {
  //   // final scaler = MediaQuery.maybeTextScalerOf(this);
  //   // log("scaler = $scaler");
  //   // final limitedScaler = scaler?.clamp(minScaleFactor: 1, maxScaleFactor: 1.1);
  //   // // log(limitedScaler.toString());
  //   // log("${limitedScaler?.scale(fontSize) ?? fontSize}");
  //   // return limitedScaler?.scale(fontSize) ??
  //   //     fontSize; //* هي اللي بيتظهر ال scaler
  //   return fontSize;
  // }

  // TextStyle _scaled(TextStyle? style, double defaultSize) {
  //   final size = style?.fontSize ?? defaultSize;
  //   final scaledSize = _textScale(size) * _deviceFontScale();
  //   // final scaledSize = _textScale(size) * _deviceFontScale();
  //   // log("TextScaler = ${_textScale(size)}");
  //   return (style ?? const TextStyle()).copyWith(fontSize: scaledSize);
  // }



  // //! Hint if (application became bigger and font sized became more , use the map ↓ )

  // Map<String, TextStyle> get allTextStyles => {
  //   'med12': _scaled(_textExtension?.med12, 12),
  //   'med14': _scaled(_textExtension?.med14, 14),
  //   'semiB14': _scaled(_textExtension?.semiB14, 14),
  //   'reg12': _scaled(_textExtension?.reg12, 12),
  //   'semiB16': _scaled(_textExtension?.semiB16, 16),
  //   'semiB18': _scaled(_textExtension?.semiB18, 18),
  // };
}
