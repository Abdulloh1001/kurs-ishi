import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text('Abdulloh'),
            subtitle: Text('abdu@example.com'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.payment_outlined),
            title: Text('To\'lov usullari'),
          ),
          ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Bildirishnomalar'),
          ),
          ListTile(
            leading: Icon(Icons.support_agent_outlined),
            title: Text('Yordam markazi'),
          ),
        ],
      ),
    );
  }
}
