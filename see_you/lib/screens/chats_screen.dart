import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'new_group_screen.dart';
import 'chat_screen.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});
  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  int _filter = 0; // 0: all, 1: unread, 2: online
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final myUid = AuthService().currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.tr('chats')),
        actions: [
          IconButton(icon: const Icon(Icons.camera_alt_outlined), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewGroupScreen())),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: CircleAvatar(
              backgroundColor: AppTheme.primaryGreen,
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.black),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: t.tr('search_chats'),
                prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _chip(0, t.tr('all')),
                const SizedBox(width: 8),
                _chip(1, t.tr('unread')),
                const SizedBox(width: 8),
                _chip(2, t.tr('online')),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('chats')
                    .where('participants', arrayContains: myUid)
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snap.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final isGroup = data['isGroup'] == true;
                      final title = isGroup ? (data['groupName'] ?? 'Group') : 'Chat';
                      if (_search.isNotEmpty && !title.toLowerCase().contains(_search)) {
                        return const SizedBox.shrink();
                      }
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.surface,
                          child: Icon(isGroup ? Icons.group : Icons.person, color: Colors.white),
                        ),
                        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(data['lastMessage'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                        onTap: () {
                          final participants = List<String>.from(data['participants'] ?? []);
                          final otherId = participants.firstWhere((id) => id != myUid, orElse: () => myUid);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(receiverId: otherId, receiverName: title),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(int i, String label) {
    final selected = _filter == i;
    return GestureDetector(
      onTap: () => setState(() => _filter = i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.darkGreen : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? AppTheme.primaryGreen : AppTheme.textSecondary, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
