import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';

class StudentsScreen extends StatelessWidget {
  const StudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ALUMNOS'),
        leading: BackButton(onPressed: () => context.go('/admin')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/admin/students/create'),
        backgroundColor: AppColors.neonGreen,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'student')
            .orderBy('name')
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.neonGreen),
            );
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people_outline, size: 64, color: AppColors.greyDark),
                  const SizedBox(height: 16),
                  Text('Sin alumnos aún',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            );
          }
          final students = snap.data!.docs
              .map((d) => UserModel.fromMap(d.data() as Map<String, dynamic>, d.id))
              .toList();
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: students.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _StudentTile(student: students[i]),
          );
        },
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  final UserModel student;
  const _StudentTile({required this.student});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.neonGreen.withOpacity(0.15),
          backgroundImage: student.photoUrl != null
              ? NetworkImage(student.photoUrl!)
              : null,
          child: student.photoUrl == null
              ? Text(
                  student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                      color: AppColors.neonGreen, fontWeight: FontWeight.w700),
                )
              : null,
        ),
        title: Text(student.name,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(student.email,
            style: Theme.of(context).textTheme.bodyMedium),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.grey),
          color: AppColors.surfaceLight,
          onSelected: (val) => _handleAction(context, val),
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Editar')),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Eliminar', style: TextStyle(color: AppColors.error)),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, String action) {
    if (action == 'delete') {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Eliminar alumno'),
          content: Text('¿Eliminar a ${student.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(student.uid)
                    .delete();
              },
              child: const Text('Eliminar',
                  style: TextStyle(color: AppColors.error)),
            ),
          ],
        ),
      );
    }
  }
}
