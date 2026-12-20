import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import 'local_db_service.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Dio _dio = Dio();
  final Uuid _uuid = const Uuid();

  String getChatId(String uid1, String uid2) {
    List<String> ids = [uid1, uid2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<String> createGroupChat({
    required String myUid,
    required String groupName,
    required List<String> memberIds,
  }) async {
    final chatId = _uuid.v4();
    final participants = <String>{myUid, ...memberIds}.toList();
    await _firestore.collection('chats').doc(chatId).set({
      'chatId': chatId,
      'isGroup': true,
      'groupName': groupName,
      'participants': participants,
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'createdBy': myUid,
    });
    return chatId;
  }

  Future<void> sendTextMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    String chatId = getChatId(senderId, receiverId);
    String msgId = _uuid.v4();
    MessageModel msg = MessageModel(
      id: msgId,
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      type: 'text',
      text: text,
      isDownloaded: true,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await LocalDbService.insertOrUpdateMessage(msg);
    await _firestore.collection('chats').doc(chatId).set({
      'chatId': chatId,
      'isGroup': false,
      'participants': [senderId, receiverId],
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _firestore.collection('chats').doc(chatId).collection('messages').doc(msgId).set(msg.toMap());
  }

  Future<void> sendMediaMessage({
    required String senderId,
    required String receiverId,
    required File file,
    required String type,
  }) async {
    String chatId = getChatId(senderId, receiverId);
    String msgId = _uuid.v4();
    String ext = type == 'image' ? 'jpg' : 'm4a';
    String storagePath = 'chats/$chatId/$msgId.$ext';

    final dir = await getApplicationDocumentsDirectory();
    final localCopy = await file.copy('${dir.path}/$msgId.$ext');

    UploadTask task = _storage.ref(storagePath).putFile(file);
    TaskSnapshot snap = await task;
    String downloadUrl = await snap.ref.getDownloadURL();

    MessageModel msg = MessageModel(
      id: msgId,
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      type: type,
      text: downloadUrl,
      storagePath: storagePath,
      localPath: localCopy.path,
      isDownloaded: false,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await LocalDbService.insertOrUpdateMessage(msg);
    await _firestore.collection('chats').doc(chatId).collection('messages').doc(msgId).set({
      ...msg.toMap(),
      'localPath': '',
    });
  }

  Future<void> syncIncomingMessage(MessageModel remoteMsg, String currentUserId) async {
    if (remoteMsg.isDeleted) {
      MessageModel? local = await LocalDbService.getMessageById(remoteMsg.id);
      if (local != null && local.localPath.isNotEmpty) {
        final f = File(local.localPath);
        if (await f.exists()) await f.delete();
      }
      await LocalDbService.insertOrUpdateMessage(remoteMsg);
      return;
    }

    if (remoteMsg.receiverId == currentUserId &&
        remoteMsg.type != 'text' &&
        !remoteMsg.isDownloaded &&
        remoteMsg.text.isNotEmpty) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        String ext = remoteMsg.type == 'image' ? 'jpg' : 'm4a';
        String localPath = '${dir.path}/${remoteMsg.id}.$ext';

        await _dio.download(remoteMsg.text, localPath);

        if (await File(localPath).exists()) {
          if (remoteMsg.storagePath.isNotEmpty) {
            await _storage.ref(remoteMsg.storagePath).delete();
          }

          await _firestore
              .collection('chats')
              .doc(remoteMsg.chatId)
              .collection('messages')
              .doc(remoteMsg.id)
              .update({'isDownloaded': 1, 'text': ''});

          MessageModel savedMsg = MessageModel(
            id: remoteMsg.id,
            chatId: remoteMsg.chatId,
            senderId: remoteMsg.senderId,
            receiverId: remoteMsg.receiverId,
            type: remoteMsg.type,
            text: '',
            storagePath: '',
            localPath: localPath,
            isDownloaded: true,
            timestamp: remoteMsg.timestamp,
          );
          await LocalDbService.insertOrUpdateMessage(savedMsg);
        }
      } catch (_) {}
    } else if (remoteMsg.receiverId == currentUserId && remoteMsg.type == 'text') {
      await LocalDbService.insertOrUpdateMessage(remoteMsg);
    }
  }

  Future<void> deleteForEveryone(MessageModel msg) async {
    if (msg.storagePath.isNotEmpty && !msg.isDownloaded) {
      try {
        await _storage.ref(msg.storagePath).delete();
      } catch (_) {}
    }
    if (msg.localPath.isNotEmpty) {
      final f = File(msg.localPath);
      if (await f.exists()) await f.delete();
    }
    await _firestore
        .collection('chats')
        .doc(msg.chatId)
        .collection('messages')
        .doc(msg.id)
        .update({'isDeleted': 1, 'text': '', 'localPath': ''});

    await LocalDbService.insertOrUpdateMessage(MessageModel(
      id: msg.id,
      chatId: msg.chatId,
      senderId: msg.senderId,
      receiverId: msg.receiverId,
      type: msg.type,
      text: '',
      isDeleted: true,
      timestamp: msg.timestamp,
    ));
  }
}
