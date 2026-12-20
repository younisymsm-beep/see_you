import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';

class NewGroupScreen extends StatefulWidget {
  const NewGroupScreen({super.key});
  @override
  State<NewGroupScreen> createState() => _NewGroupScreenState();
}

class _NewGroupScreenState extends State<NewGroupScreen> {
  final _nameCtrl = TextEditingController();
  final Set<String> _selectedIds = {};

  void _create() async {
    if (_nameCtrl.text.trim().isEmpty || _selectedIds.isEmpty) return;
    await ChatService().createGroupChat(
      myUid: AuthService().currentUser!.uid,
      groupName: _nameCtrl.text.trim(),
      memberIds: _selectedIds.toList(),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final myUid = AuthService().currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.tr('new_group')),
        actions: [
          TextButton(
            onPressed: _create,
            child: Text(t.tr('create'), style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(hintText: t.tr('group_name'), prefixIcon: const Icon(Icons.group)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final users = snap.data!.docs.where((d) => d.id != myUid).toList();
                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, i) {
                      final u = users[i].data() as Map<String, dynamic>;
                      final uid = u['uid'] as String;
                      final checked = _selectedIds.contains(uid);
                      return CheckboxListTile(
                        activeColor: AppTheme.primaryGreen,
                        value: checked,
                        title: Text(u['name'] ?? ''),
                        subtitle: Text(u['email'] ?? ''),
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _selectedIds.add(uid);
                            } else {
                              _selectedIds.remove(uid);
                            }
                          });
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
}
