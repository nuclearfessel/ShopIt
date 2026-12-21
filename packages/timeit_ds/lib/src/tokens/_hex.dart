import 'package:flutter/material.dart';

/// Parse `#RRGGBB` or `#RRGGBBAA` (Figma-style alpha suffix) into a Flutter [Color].
Color timeitHex(String hex) {
  var h = hex.trim();
  if (h.startsWith('#')) h = h.substring(1);
  if (h.length == 6) {
    return Color(int.parse('FF$h', radix: 16));
  }
  if (h.length == 8) {
    final rgb = h.substring(0, 6);
    final aa = h.substring(6, 8);
    return Color(int.parse('$aa$rgb', radix: 16));
  }
  throw FormatException('Expected #RRGGBB or #RRGGBBAA, got $hex');
}
