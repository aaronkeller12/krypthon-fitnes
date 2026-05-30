import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class MessageService {
  final _col = FirebaseFirestore.instance.collection('messages');

  // Chat between two users — sorted by sentAt asc for display
  Stream<List<MessageModel>> conversation(String uid1, String uid2) {
    return _col
        .where('senderId', whereIn: [uid1, uid2])
        .orderBy('sentAt')
        .snapshots()
        .map((s) => s.docs
            .map((d) => MessageModel.fromMap(d.data(), d.id))
            .where((m) =>
                (m.senderId == uid1 && m.receiverId == uid2) ||
                (m.senderId == uid2 && m.receiverId == uid1))
            .toList());
  }

  // All conversations for admin — latest message per student
  Stream<List<MessageModel>> latestMessages(String adminUid) {
    return _col
        .where('receiverId', isEqualTo: adminUid)
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => MessageModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> sendMessage(MessageModel msg) async {
    await _col.add(msg.toMap());
  }

  Future<void> markAsRead(String messageId) async {
    await _col.doc(messageId).update({'isRead': true});
  }
}
