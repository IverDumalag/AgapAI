import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';

class SessionsTabScreen extends StatelessWidget {
  const SessionsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SessionsTabViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Sessions')),
      body: ListView.builder(
        itemCount: vm.sessions.length,
        itemBuilder: (_, i) => ListTile(
          leading: const Icon(Icons.schedule),
          title: Text(vm.sessions[i]),
        ),
      ),
    );
  }
}
