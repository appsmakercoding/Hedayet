import 'package:flutter/material.dart';

import 'service_catalog.dart';

/// সব সেবা এক জায়গায় (হোমের মতোই কার্ড দিয়ে, তবে প্রধান সেবাসহ)।
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = buildServiceSections();
    return Scaffold(
      appBar: AppBar(title: const Text('সকল সেবা', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final s in sections) ...[
            ServiceSectionHeader(title: s.title, color: s.color),
            ServiceGrid(items: s.items),
          ],
        ],
      ),
    );
  }
}
