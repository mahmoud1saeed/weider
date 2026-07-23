// import 'package:flutter/material.dart';

// class FadeRoute<T> extends PageRouteBuilder<T> {
//   FadeRoute({required Widget page})
//     : super(
//         pageBuilder: (_, animation, secondaryAnimation) => page,
//         transitionDuration: const Duration(milliseconds: 250),
//         reverseTransitionDuration: const Duration(milliseconds: 250),
//         transitionsBuilder: (_, animation, __, child) {
//           final offset = Tween(begin: const Offset(0.08, 0), end: Offset.zero)
//               .animate(
//                 CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
//               );

//           return SlideTransition(
//             position: offset,
//             child: FadeTransition(opacity: animation, child: child),
//           );
//         }
//       );
// }
