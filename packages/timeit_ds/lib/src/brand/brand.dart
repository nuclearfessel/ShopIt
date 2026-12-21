import 'package:flutter/material.dart';

import '../tokens/size_component.dart';
import '../tokens/space.dart';

/// TimeIt brand assets shipped with the design system package.
abstract final class TimeItBrand {
  static const String package = 'timeit_ds';

  /// Interlocking Lanes mark on light cream — OS / empty-state mark.
  static const String markColorAsset = 'assets/brand/timeit-mark-color.png';

  /// Color mark (launcher / empty / app bar).
  static Widget markColor({
    double? size,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      markColorAsset,
      package: package,
      height: size,
      width: size,
      fit: fit,
      filterQuality: FilterQuality.high,
    );
  }

  /// Home app-bar title: mark + product name (matches shipped Home).
  static Widget appBarTitle({String name = 'TimeIt'}) {
    return Row(
      children: [
        markColor(size: TimeItSize.appBarMark),
        const SizedBox(width: TimeItSpace.s2 + 2),
        Text(name),
      ],
    );
  }
}
