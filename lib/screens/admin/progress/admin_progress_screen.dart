import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../models/progress_model.dart';
import '../../../models/user_model.dart';
import '../../../services/progress_service.dart';
import '../../../theme/app_theme.dart';

class AdminProgressScreen extends StatefulWidget {
  const AdminProgressScreen({super.key});

  @override
  State<AdminProgressScreen> createState() => _AdminProgressScreenState();
}

class _AdminProgressScreenState extends State<AdminProgressScreen> {
  List<UserModel> _students = [];
  UserModel? _selected;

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
      _students = snap.docs
          .map((d) => UserModel.fromMap(d.data(), d.id))
          .toList();
      if (_students.isNotEmpty) _selected = _students.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PROGRESO ALUMNOS')),
      body: Column(
        children: [
          if (_students.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<UserModel>(
                value: _selected,
                dropdownColor: AppColors.surfaceLight,
                decoration: const InputDecoration(
                  labelText: 'Seleccionar alumno',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                items: _students
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.name),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selected = v),
              ),
            ),
          if (_selected != null)
            Expanded(
              child: StreamBuilder<List<ProgressRecord>>(
                stream: ProgressService().studentProgress(_selected!.uid),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.neonGreen));
                  }
                  final records = snap.data ?? [];
                  if (records.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.trending_up,
                              size: 64, color: AppColors.greyDark),
                          const SizedBox(height: 16),
                          Text('Sin registros de progreso',
                              style:
                                  Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) =>
                        _ProgressCard(record: records[i]),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final ProgressRecord record;
  const _ProgressCard({required this.record});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('dd MMM yyyy', 'es').format(record.date),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: AppColors.neonGreen),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppColors.greyDark, size: 20),
                onPressed: () =>
                    ProgressService().deleteRecord(record.id),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (record.photoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                record.photoUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          if (record.weight != null || record.bodyFat != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (record.weight != null)
                  _MetricChip(
                      label: 'Peso',
                      value: '${record.weight!.toStringAsFixed(1)} kg',
                      color: AppColors.neonGreen),
                if (record.bodyFat != null)
                  _MetricChip(
                      label: '% Grasa',
                      value: '${record.bodyFat!.toStringAsFixed(1)}%',
                      color: Colors.orangeAccent),
                if (record.muscle != null)
                  _MetricChip(
                      label: 'Músculo',
                      value: '${record.muscle!.toStringAsFixed(1)} kg',
                      color: Colors.purpleAccent),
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

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(color: color, fontSize: 10, letterSpacing: 1)),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14)),
        ],
      ),
    );
  }
}
