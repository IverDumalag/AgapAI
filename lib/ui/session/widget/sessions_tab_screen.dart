import 'package:agapai/ui/session/view_model/session_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
