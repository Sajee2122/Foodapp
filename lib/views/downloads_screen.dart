import 'package:material_ui/material_ui.dart';

import 'downloads_section.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [DownloadsSection()],
        ),
      ),
    );
  }
}
