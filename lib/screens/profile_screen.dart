import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/member_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Consumer<ThemeProvider>(builder: (context, themeProv, _) {
            return ListTile(
              leading: const Icon(Icons.brightness_6),
              title: const Text('Dark / Light Theme'),
              trailing: Switch(value: themeProv.isDark, onChanged: (_) => themeProv.toggle()),
            );
          }),
          const SizedBox(height: 8),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  await Provider.of<MemberProvider>(context, listen: false).seedSampleData();
                  // ignore: avoid_print
                  print('[Profile] seeded sample data');
                },
                icon: const Icon(Icons.bug_report),
                label: const Text('Seed sample data'),
              ),
          const SizedBox(height: 8),
          ListTile(leading: const Icon(Icons.info), title: const Text('About App'), subtitle: const Text('Gym Management Demo'))
        ]),
      ),
    );
  }
}
