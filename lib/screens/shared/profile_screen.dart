import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_provider.dart';
import '../../models/user_model.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/krypthon_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  File? _newPhoto;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().user;
    _nameCtrl.text = user?.name ?? '';
    _phoneCtrl.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final img = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 600,
    );
    if (img != null) setState(() => _newPhoto = File(img.path));
  }

  Future<void> _save() async {
    final provider = context.read<AppProvider>();
    final user = provider.user!;
    setState(() => _loading = true);
    try {
      String? photoUrl = user.photoUrl;

      if (_newPhoto != null) {
        photoUrl =
            await StorageService().uploadProfilePhoto(user.uid, _newPhoto!);
      }

      final updates = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        if (photoUrl != null) 'photoUrl': photoUrl,
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update(updates);

      // Notify provider to refresh user
      await provider.refreshUser();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendTestNotification() async {
    final user = context.read<AppProvider>().user!;
    await NotificationService.instance.sendNotification(
      toUid: user.uid,
      title: 'KRYPTHON FITNESS',
      body: '¡Notificación de prueba enviada!',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notificación enviada')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('MI PERFIL')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            GestureDetector(
              onTap: _pickPhoto,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 54,
                    backgroundColor: AppColors.surfaceLight,
                    backgroundImage: _newPhoto != null
                        ? FileImage(_newPhoto!)
                        : user.photoUrl != null
                            ? NetworkImage(user.photoUrl!) as ImageProvider
                            : null,
                    child: (_newPhoto == null && user.photoUrl == null)
                        ? Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: AppColors.neonGreen,
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.neonGreen,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.background, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 14, color: AppColors.background),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Text(
              user.isAdmin ? 'ADMIN / ENTRENADOR' : 'ALUMNO',
              style: const TextStyle(
                color: AppColors.neonGreen,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 28),

            // Form
            KrypthonTextField(
              label: 'Nombre completo',
              prefixIcon: Icons.badge_outlined,
              controller: _nameCtrl,
            ),
            const SizedBox(height: 14),
            KrypthonTextField(
              label: 'Teléfono',
              prefixIcon: Icons.phone_outlined,
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),

            // Email (read-only)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.email_outlined, color: AppColors.greyDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Email',
                            style: TextStyle(
                                color: AppColors.grey, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(user.email,
                            style: const TextStyle(color: AppColors.white)),
                      ],
                    ),
                  ),
                  const Icon(Icons.lock_outline,
                      color: AppColors.greyDark, size: 16),
                ],
              ),
            ),

            const SizedBox(height: 28),
            NeonButton(
              label: 'GUARDAR CAMBIOS',
              icon: Icons.check,
              isLoading: _loading,
              onPressed: _save,
            ),

            const SizedBox(height: 16),

            // Test notification (admin only)
            if (user.isAdmin)
              OutlinedButton.icon(
                onPressed: _sendTestNotification,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.neonGreen),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.notifications_outlined,
                    color: AppColors.neonGreen, size: 18),
                label: const Text('Enviar notificación de prueba',
                    style: TextStyle(color: AppColors.neonGreen)),
              ),

            const SizedBox(height: 16),

            // Sign out
            OutlinedButton.icon(
              onPressed: () => context.read<AppProvider>().signOut(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.logout, color: AppColors.error, size: 18),
              label: const Text('Cerrar sesión',
                  style: TextStyle(color: AppColors.error)),
            ),
          ],
        ),
      ),
    );
  }
}
