import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../core/app_provider.dart';
import '../../../models/message_model.dart';
import '../../../models/user_model.dart';
import '../../../services/message_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/message_bubble.dart';

class AdminMessagesScreen extends StatefulWidget {
  const AdminMessagesScreen({super.key});

  @override
  State<AdminMessagesScreen> createState() => _AdminMessagesScreenState();
}

class _AdminMessagesScreenState extends State<AdminMessagesScreen> {
  List<UserModel> _students = [];
  UserModel? _selectedStudent;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'student')
        .get();
    setState(() {
      _students =
          snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList();
      if (_students.isNotEmpty) _selectedStudent = _students.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MENSAJES')),
      body: Column(
        children: [
          if (_students.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonFormField<UserModel>(
                value: _selectedStudent,
                dropdownColor: AppColors.surfaceLight,
                decoration: const InputDecoration(
                  labelText: 'Alumno',
                  prefixIcon: Icon(Icons.person_outline),
                  isDense: true,
                ),
                items: _students
                    .map((s) =>
                        DropdownMenuItem(value: s, child: Text(s.name)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedStudent = v),
              ),
            ),
          if (_selectedStudent != null)
            Expanded(
              child: _ChatView(student: _selectedStudent!),
            ),
        ],
      ),
    );
  }
}

class _ChatView extends StatefulWidget {
  final UserModel student;
  const _ChatView({required this.student});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _svc = MessageService();

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String adminUid, String adminName) {
    if (_ctrl.text.trim().isEmpty) return;
    _svc.sendMessage(MessageModel(
      id: '',
      senderId: adminUid,
      senderName: adminName,
      receiverId: widget.student.uid,
      text: _ctrl.text.trim(),
      sentAt: DateTime.now(),
    ));
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final me = context.read<AppProvider>().user!;
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<MessageModel>>(
            stream: _svc.conversation(me.uid, widget.student.uid),
            builder: (context, snap) {
              final msgs = snap.data ?? [];
              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: msgs.length,
                itemBuilder: (_, i) => MessageBubble(
                  message: msgs[i],
                  isMine: msgs[i].senderId == me.uid,
                ),
              );
            },
          ),
        ),
        _InputBar(
          controller: _ctrl,
          onSend: () => _send(me.uid, me.name),
        ),
      ],
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _InputBar({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Escribe un mensaje...',
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onSend,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.neonGreen,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonGreen.withOpacity(0.4),
                    blurRadius: 12,
                  )
                ],
              ),
              child: const Icon(Icons.send, color: AppColors.background, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
