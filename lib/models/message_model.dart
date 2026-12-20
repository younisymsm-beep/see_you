class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String type; // 'text', 'image', 'audio'
  final String text;
  final String storagePath;
  final String localPath;
  final bool isDownloaded;
  final bool isDeleted;
  final int timestamp;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.type,
    required this.text,
    this.storagePath = '',
    this.localPath = '',
    this.isDownloaded = false,
    this.isDeleted = false,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'type': type,
      'text': text,
      'storagePath': storagePath,
      'localPath': localPath,
      'isDownloaded': isDownloaded ? 1 : 0,
      'isDeleted': isDeleted ? 1 : 0,
      'timestamp': timestamp,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] ?? '',
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      type: map['type'] ?? 'text',
      text: map['text'] ?? '',
      storagePath: map['storagePath'] ?? '',
      localPath: map['localPath'] ?? '',
      isDownloaded: map['isDownloaded'] == 1 || map['isDownloaded'] == true,
      isDeleted: map['isDeleted'] == 1 || map['isDeleted'] == true,
      timestamp: map['timestamp'] ?? 0,
    );
  }
}
