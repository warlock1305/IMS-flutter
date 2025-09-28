import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 50),
            ),
            const SizedBox(height: 16),
            Text(
              'User Profile',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('Role'),
                      subtitle: Text(auth.userRole ?? 'Unknown'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.admin_panel_settings),
                      title: const Text('Permissions'),
                      subtitle: Text(auth.isAdmin ? 'Administrator' : 'Manager'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.security),
                      title: const Text('Access Level'),
                      subtitle: Text(auth.isAdmin ? 'Full Access' : 'Limited Access'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (auth.isAdmin) ...[
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Administrator Features',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.blue.shade800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text('• Manage all products'),
                      const Text('• Manage categories'),
                      const Text('• Manage suppliers'),
                      const Text('• Full system access'),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manager Features',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.green.shade800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text('• View products'),
                      const Text('• Process transactions'),
                      const Text('• Purchase and sell products'),
                      const Text('• View reports'),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
