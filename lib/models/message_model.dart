class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String text;
  final DateTime sentAt;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.text,
    required this.sentAt,
    this.isRead = false,
  });

  factory MessageModel.fromMap(Map<String, dynamic> m, String id) =>
      MessageModel(
        id: id,
        senderId: m['senderId'] ?? '',
        senderName: m['senderName'] ?? '',
        receiverId: m['receiverId'] ?? '',
        text: m['text'] ?? '',
        sentAt: DateTime.tryParse(m['sentAt'] ?? '') ?? DateTime.now(),
        isRead: m['isRead'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'senderId': senderId,
        'senderName': senderName,
        'receiverId': receiverId,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
        'isRead': isRead,
      };
}
