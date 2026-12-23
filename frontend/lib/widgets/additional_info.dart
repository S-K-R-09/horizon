import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class AdditionalInfo extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const AdditionalInfo({super.key, required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12), decoration: panelDecoration(),
    child: Row(children: [
      Icon(icon, size: 24, color: muted),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: muted)),
        Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ])),
    ]),
  );
}
