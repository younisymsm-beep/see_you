import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'chat_screen.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});
  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final myUid = AuthService().currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(t.tr('contacts'))),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: t.tr('search_name'),
                prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final users = snap.data!.docs
                      .where((d) => d.id != myUid)
                      .map((d) => d.data() as Map<String, dynamic>)
                      .where((u) => (u['name'] ?? '').toString().toLowerCase().contains(_search))
                      .toList();

                  final onlineUsers = users.where((u) => u['isOnline'] == true).toList();
                  final offlineUsers = users.where((u) => u['isOnline'] != true).toList();

                  return ListView(
                    children: [
                      if (onlineUsers.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text('${t.tr('online_now')} (${onlineUsers.length})', style: const TextStyle(color: AppTheme.primaryGreen)),
                        ),
                        ...onlineUsers.map((u) => _userTile(u, true, t)),
                      ],
                      if (offlineUsers.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text('${t.tr('other_users')} (${offlineUsers.length})', style: const TextStyle(color: AppTheme.textSecondary)),
                        ),
                        ...offlineUsers.map((u) => _userTile(u, false, t)),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userTile(Map<String, dynamic> u, bool isOnline, AppLocalizations t) {
    return ListTile(
      leading: Stack(
        children: [
          const CircleAvatar(backgroundColor: AppTheme.surface, child: Icon(Icons.person)),
          if (isOnline)
            const Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(radius: 5, backgroundColor: AppTheme.primaryGreen),
            ),
        ],
      ),
      title: Text(u['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(isOnline ? t.tr('online_now') : (u['email'] ?? ''), style: TextStyle(color: isOnline ? AppTheme.primaryGreen : AppTheme.textSecondary)),
      trailing: const Icon(Icons.chat_bubble_outline, color: AppTheme.textSecondary),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatScreen(receiverId: u['uid'], receiverName: u['name'] ?? '')),
      ),
    );
  }
}
