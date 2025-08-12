import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';

class ExploreTabScreen extends StatelessWidget {
  const ExploreTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreTabViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: ListView.builder(
        itemCount: vm.items.length,
        itemBuilder: (_, i) => ListTile(
          leading: const Icon(Icons.explore),
          title: Text(vm.items[i]),
        ),
      ),
    );
  }
}
