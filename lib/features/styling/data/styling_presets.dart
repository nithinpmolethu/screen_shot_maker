import 'package:flutter/material.dart';
import '../../../data/models/styling/background_config.dart';
import '../../../data/models/styling/font_config.dart';

class StylingPresets {
  static const List<Map<String, dynamic>> backgrounds = [
    {
      'name': 'Clean White',
      'config': SolidBackground(color: 0xFFFFFFFF),
    },
    {
      'name': 'Soft Gray',
      'config': SolidBackground(color: 0xFFF5F5F5),
    },
    {
      'name': 'Deep Black',
      'config': SolidBackground(color: 0xFF121212),
    },
    {
      'name': 'Ocean Blue',
      'config': LinearGradientBackground(
        colors: [0xFF2196F3, 0xFF0D47A1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    },
    {
      'name': 'Sunset',
      'config': LinearGradientBackground(
        colors: [0xFFFF5722, 0xFFFFC107],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    },
    {
      'name': 'Purple Rain',
      'config': LinearGradientBackground(
        colors: [0xFF9C27B0, 0xFF4A148C],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    },
    {
      'name': 'Soft Green',
      'config': LinearGradientBackground(
        colors: [0xFF4CAF50, 0xFF2E7D32],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    },
    {
      'name': 'Glow',
      'config': RadialGradientBackground(
        colors: [0xFF673AB7, 0xFF311B92],
        radius: 1.0,
      ),
    },
    {
      'name': 'Sunlight',
      'config': RadialGradientBackground(
        colors: [0xFFFFEB3B, 0xFFF57F17],
        radius: 1.2,
      ),
    },
  ];

  static const List<Map<String, dynamic>> fonts = [
    {
      'name': 'Roboto',
      'config': FontConfig(family: 'Roboto', isGoogleFont: false),
    },
    {
      'name': 'Open Sans',
      'config': FontConfig(family: 'Open Sans', isGoogleFont: true),
    },
    {
      'name': 'Montserrat',
      'config': FontConfig(family: 'Montserrat', isGoogleFont: true),
    },
    {
      'name': 'Playfair Display',
      'config': FontConfig(family: 'Playfair Display', isGoogleFont: true),
    },
    {
      'name': 'Lato',
      'config': FontConfig(family: 'Lato', isGoogleFont: true),
    },
  ];
}
