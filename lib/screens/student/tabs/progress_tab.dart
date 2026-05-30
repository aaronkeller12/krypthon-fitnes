import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/app_provider.dart';
import '../../../models/progress_model.dart';
import '../../../services/progress_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/neon_button.dart';

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AppProvider>().user!.uid;
    return StreamBuilder<List<ProgressRecord>>(
      stream: ProgressService().studentProgress(uid),
      builder: (context, snap) {
        final records = snap.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _CheckInButton(uid: uid),
            const SizedBox(height: 20),
            if (records.isNotEmpty) ...[
              Text('MI HISTORIAL',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        letterSpacing: 2,
                        fontSize: 12,
                        color: AppColors.grey,
                      )),
              const SizedBox(height: 12),
              ...records.map((r) => _RecordCard(record: r)),
            ] else
              Center(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    const Icon(Icons.trending_up,
                        size: 64, color: AppColors.greyDark),
                    const SizedBox(height: 16),
                    Text('Sin registros aún',
                        style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CheckInButton extends StatefulWidget {
  final String uid;
  const _CheckInButton({required this.uid});

  @override
  State<_CheckInButton> createState() => _CheckInButtonState();
}

class _CheckInButtonState extends State<_CheckInButton> {
  final _weightCtrl = TextEditingController();
  final _bodyFatCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  File? _photo;
  bool _loading = false;
  bool _expanded = false;

  @override
  void dispose() {
    _weightCtrl.dispose();
    _bodyFatCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final img = await ImagePicker()
        .pickImage(source: ImageSource.camera, imageQuality: 80);
    if (img != null) setState(() => _photo = File(img.path));
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final svc = ProgressService();
      String? photoUrl;
      if (_photo != null) {
        photoUrl = await svc.uploadPhoto(widget.uid, _photo!);
      }
      await svc.addRecord(ProgressRecord(
        id: '',
        studentUid: widget.uid,
        date: DateTime.now(),
        weight: double.tryParse(_weightCtrl.text),
        bodyFat: double.tryParse(_bodyFatCtrl.text),
        photoUrl: photoUrl,
        notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
      ));
      if (mounted) {
        _weightCtrl.clear();
        _bodyFatCtrl.clear();
        _notesCtrl.clear();
        setState(() {
          _photo = null;
          _expanded = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Check-in registrado!')),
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neonGreen.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
              color: AppColors.neonGreen.withOpacity(0.08), blurRadius: 20)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.camera_alt, color: AppColors.neonGreen),
              const SizedBox(width: 10),
              Text('CHECK-IN HOY',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.neonGreen,
                        letterSpacing: 1.5,
                      )),
              const Spacer(),
              IconButton(
                icon: Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.grey),
                onPressed: () =>
                    setState(() => _expanded = !_expanded),
              ),
            ],
          ),
          if (_expanded) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightCtrl,
                    style: const TextStyle(color: AppColors.white),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Peso (kg)', isDense: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _bodyFatCtrl,
                    style: const TextStyle(color: AppColors.white),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: '% Grasa', isDense: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              style: const TextStyle(color: AppColors.white),
              decoration: const InputDecoration(
                  labelText: 'Notas (opcional)', isDense: true),
            ),
            const SizedBox(height: 12),
            // Photo preview / picker
            GestureDetector(
              onTap: _pickPhoto,
              child: Container(
                height: _photo != null ? 160 : 60,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.cardBorder, style: BorderStyle.solid),
                ),
                child: _photo != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_photo!, fit: BoxFit.cover,
                            width: double.infinity),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              color: AppColors.grey),
                          SizedBox(width: 8),
                          Text('Agregar foto',
                              style: TextStyle(color: AppColors.grey)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            NeonButton(
              label: 'REGISTRAR CHECK-IN',
              icon: Icons.check,
              isLoading: _loading,
              onPressed: _submit,
            ),
          ],
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  final ProgressRecord record;
  const _RecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('dd MMM yyyy', 'es').format(record.date),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.neonGreen,
                ),
          ),
          if (record.photoUrl != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(record.photoUrl!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover),
            ),
          ],
          if (record.weight != null || record.bodyFat != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                if (record.weight != null)
                  _Chip(
                      '${record.weight!.toStringAsFixed(1)} kg',
                      AppColors.neonGreen),
                if (record.bodyFat != null)
                  _Chip(
                      '${record.bodyFat!.toStringAsFixed(1)}% grasa',
                      Colors.orangeAccent),
              ],
            ),
          ],
          if (record.notes != null) ...[
            const SizedBox(height: 8),
            Text(record.notes!,
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style:
              TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }
}
