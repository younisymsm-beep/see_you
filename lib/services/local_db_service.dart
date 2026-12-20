import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/message_model.dart';

class LocalDbService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'see_you_chat.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE messages(
            id TEXT PRIMARY KEY,
            chatId TEXT,
            senderId TEXT,
            receiverId TEXT,
            type TEXT,
            text TEXT,
            storagePath TEXT,
            localPath TEXT,
            isDownloaded INTEGER,
            isDeleted INTEGER,
            timestamp INTEGER
          )
        ''');
      },
    );
  }

  static Future<void> insertOrUpdateMessage(MessageModel msg) async {
    final db = await database;
    await db.insert('messages', msg.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<MessageModel>> getMessages(String chatId) async {
    final db = await database;
    final maps = await db.query('messages', where: 'chatId = ?', whereArgs: [chatId], orderBy: 'timestamp ASC');
    return maps.map((e) => MessageModel.fromMap(e)).toList();
  }

  static Future<MessageModel?> getMessageById(String id) async {
    final db = await database;
    final maps = await db.query('messages', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return MessageModel.fromMap(maps.first);
    return null;
  }

  static Future<void> deleteMessageLocal(String id) async {
    final db = await database;
    await db.delete('messages', where: 'id = ?', whereArgs: [id]);
  }
}
