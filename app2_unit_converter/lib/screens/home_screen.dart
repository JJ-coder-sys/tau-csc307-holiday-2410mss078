import 'package:material_ui/material_ui.dart';

import 'cgpa_tab.dart';
import 'unit_converter_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Unit & CGPA Calculator'),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.swap_horiz_rounded), text: 'Converter'),
              Tab(icon: Icon(Icons.school_outlined), text: 'CGPA'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              UnitConverterTab(),
              CgpaTab(),
            ],
          ),
        ),
      ),
    );
  }
}
