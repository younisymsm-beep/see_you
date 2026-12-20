import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import '../models/message_model.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/local_db_service.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  const ChatScreen({super.key, required this.receiverId, required this.receiverName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _chatService = ChatService();
  final _msgCtrl = TextEditingController();
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  final _currentUser = AuthService().currentUser!;

  late String _chatId;
  List<MessageModel> _messages = [];
  StreamSubscription? _sub;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _chatId = _chatService.getChatId(_currentUser.uid, widget.receiverId);
    _loadLocalMessages();
    _listenToServer();
  }

  void _loadLocalMessages() async {
    final msgs = await LocalDbService.getMessages(_chatId);
    if (mounted) setState(() => _messages = msgs);
  }

  void _listenToServer() {
    _sub = FirebaseFirestore.instance
        .collection('chats')
        .doc(_chatId)
        .collection('messages')
        .snapshots()
        .listen((snapshot) async {
      for (var change in snapshot.docChanges) {
        if (change.doc.data() != null) {
          final remoteMsg = MessageModel.fromMap(change.doc.data()!);
          await _chatService.syncIncomingMessage(remoteMsg, _currentUser.uid);
        }
      }
      _loadLocalMessages();
    });
  }

  void _sendText() async {
    if (_msgCtrl.text.trim().isEmpty) return;
    await _chatService.sendTextMessage(
      senderId: _currentUser.uid,
      receiverId: widget.receiverId,
      text: _msgCtrl.text.trim(),
    );
    _msgCtrl.clear();
    _loadLocalMessages();
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      await _chatService.sendMediaMessage(
        senderId: _currentUser.uid,
        receiverId: widget.receiverId,
        file: File(picked.path),
        type: 'image',
      );
      _loadLocalMessages();
    }
  }

  void _toggleRecording() async {
    if (_isRecording) {
      final path = await _recorder.stop();
      setState(() => _isRecording = false);
      if (path != null) {
        await _chatService.sendMediaMessage(
          senderId: _currentUser.uid,
          receiverId: widget.receiverId,
          file: File(path),
          type: 'audio',
        );
        _loadLocalMessages();
      }
    } else {
      if (await _recorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        String path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _recorder.start(const RecordConfig(), path: path);
        setState(() => _isRecording = true);
      }
    }
  }

  void _showDeleteOptions(MessageModel msg, AppLocalizations t) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.delete),
            title: Text(t.tr('delete_for_me')),
            onTap: () async {
              await LocalDbService.deleteMessageLocal(msg.id);
              if (mounted) Navigator.pop(context);
              _loadLocalMessages();
            },
          ),
          if (msg.senderId == _currentUser.uid && !msg.isDeleted)
            ListTile(
              leading: const Icon(Icons.delete_forever, color: AppTheme.danger),
              title: Text(t.tr('delete_for_all'), style: const TextStyle(color: AppTheme.danger)),
              onTap: () async {
                await _chatService.deleteForEveryone(msg);
                if (mounted) Navigator.pop(context);
                _loadLocalMessages();
              },
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.receiverName)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg.senderId == _currentUser.uid;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: GestureDetector(
                    onLongPress: () => _showDeleteOptions(msg, t),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isMe ? AppTheme.darkGreen : AppTheme.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: msg.isDeleted
                          ? Text(t.tr('deleted_msg'), style: const TextStyle(fontStyle: FontStyle.italic, color: AppTheme.textSecondary))
                          : msg.type == 'text'
                              ? Text(msg.text)
                              : msg.type == 'image'
                                  ? (msg.localPath.isNotEmpty && File(msg.localPath).existsSync()
                                      ? Image.file(File(msg.localPath), width: 200)
                                      : const CircularProgressIndicator())
                                  : IconButton(
                                      icon: const Icon(Icons.play_arrow, color: AppTheme.primaryGreen),
                                      onPressed: () {
                                        if (msg.localPath.isNotEmpty && File(msg.localPath).existsSync()) {
                                          _player.play(DeviceFileSource(msg.localPath));
                                        }
                                      },
                                    ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.image, color: AppTheme.textSecondary), onPressed: _pickImage),
                IconButton(
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic, color: _isRecording ? AppTheme.danger : AppTheme.textSecondary),
                  onPressed: _toggleRecording,
                ),
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    decoration: InputDecoration(hintText: t.tr('write_msg')),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: AppTheme.primaryGreen,
                  child: IconButton(icon: const Icon(Icons.send, color: Colors.black), onPressed: _sendText),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
