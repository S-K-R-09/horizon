
import 'package:flutter/material.dart';

String degrees(double value) {
  return '${value.round()}°';
}

String capitalize(String value) {
  if (value.isEmpty) {
    return value;
  }

  return value[0].toUpperCase() + value.substring(1);
}

IconData weatherIcon(String code) {
  final isNight = code.endsWith('n');

  if (code.startsWith('01')) {
    return isNight
        ? Icons.nightlight_round
        : Icons.wb_sunny_rounded;
  }

  if (code.startsWith('02')) {
    return isNight
        ? Icons.nights_stay_rounded
        : Icons.wb_cloudy_rounded;
  }

  if (code.startsWith('03')) {
    return isNight
        ? Icons.nights_stay_rounded
        : Icons.cloud_rounded;
  }

  if (code.startsWith('04')) {
    return Icons.cloud_rounded;
  }

  if (code.startsWith('09') ||
      code.startsWith('10')) {
    return Icons.water_drop_rounded;
  }

  if (code.startsWith('11')) {
    return Icons.thunderstorm_rounded;
  }

  if (code.startsWith('13')) {
    return Icons.ac_unit_rounded;
  }

  if (code.startsWith('50')) {
    return Icons.foggy;
  }

  return Icons.cloud_rounded;
}

Color weatherColor(String code) {
  final isNight = code.endsWith('n');

  if (code.startsWith('01')) {
    return isNight
        ? const Color(0xFF8299C4)
        : const Color(0xFFFFC34A);
  }

  if (code.startsWith('02') ||
      code.startsWith('03')) {
    return isNight
        ? const Color(0xFF8299C4)
        : const Color(0xFF5687C8);
  }

  if (code.startsWith('09') ||
      code.startsWith('10')) {
    return const Color(0xFF367ACB);
  }

  if (code.startsWith('11')) {
    return const Color(0xFF64748B);
  }

  if (code.startsWith('13')) {
    return const Color(0xFF8BBCE8);
  }

  if (code.startsWith('50')) {
    return const Color(0xFF94A3B8);
  }

  return const Color(0xFF5687C8);
}
