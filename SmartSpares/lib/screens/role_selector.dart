import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/app_state.dart';
import 'dashboard_screen.dart';

class RoleSelector extends StatelessWidget {
  const RoleSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<InventoryProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Mode')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Customer Mode'),
                subtitle: const Text('Search parts, see retail pricing and availability'),
                onTap: () {
                  provider.toggleRole(UserRole.customer);
                  Provider.of<AppState>(context, listen: false).setRole(AppUserRole.customer);
                  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const DashboardScreen()));
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.handyman),
                title: const Text('Mechanic Mode'),
                subtitle: const Text('Includes pro pricing and quick reserve for repair'),
                onTap: () {
                  provider.toggleRole(UserRole.mechanic);
                  Provider.of<AppState>(context, listen: false).setRole(AppUserRole.mechanic);
                  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const DashboardScreen()));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
