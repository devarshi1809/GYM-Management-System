import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../widgets/glass_container.dart';
import '../providers/tab_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
  // color scheme available via Theme.of(context).colorScheme when needed
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Welcome back', style: Theme.of(context).textTheme.headlineSmall)),
            SizedBox(width: 120, height: 80, child: Lottie.asset('assets/fitness.json', fit: BoxFit.contain))
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 12, runSpacing: 12, children: [
            GestureDetector(
              onTap: () => Provider.of<TabProvider>(context, listen: false).setIndex(1),
              child: SizedBox(
                width: 200,
                child: GlassContainer(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Total Members'), Text('0', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))]),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => Provider.of<TabProvider>(context, listen: false).setIndex(2),
              child: SizedBox(
                width: 200,
                child: GlassContainer(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Fees Collected'), Text('\$0', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))]),
                ),
              ),
            ),
            SizedBox(
              width: 200,
              child: GlassContainer(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Active Plans'), Text('0', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))]),
              ),
            ),
            GestureDetector(
              onTap: () => Provider.of<TabProvider>(context, listen: false).setIndex(3),
              child: SizedBox(
                width: 200,
                child: GlassContainer(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Today's Attendance"), Text('0', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))]),
                ),
              ),
            ),
          ])
        ]),
      ),
    );
  }
}
