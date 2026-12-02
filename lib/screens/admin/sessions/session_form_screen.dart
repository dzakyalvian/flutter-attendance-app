import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_session_model.dart';
import '../../../models/user_model.dart';
import '../../../services/session_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/date_helpers.dart';
import '../../../utils/error_helper.dart';
import '../../../utils/validators.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_field.dart';

/// Form membuat dan mengedit sesi presensi (FR-15 sampai FR-22).
class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key, required this.user, this.session});

  final UserModel user;
  final AttendanceSessionModel? session;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  late DateTime _startAt;
  late DateTime _endAt;
  late DateTime _checkInOpenAt;
  late DateTime _checkInDeadline;
  late DateTime _checkInCloseAt;
  late DateTime _checkOutOpenAt;
  late DateTime _checkOutDueAt;
  late DateTime _checkOutCloseAt;

  SessionStatus? _savingStatus;

  bool get _isSaving => _savingStatus != null;
  bool get _isEditing => widget.session != null;

  @override
  void initState() {
    super.initState();

    final AttendanceSessionModel? session = widget.session;
    _titleController = TextEditingController(text: session?.title ?? '');
    _descriptionController = TextEditingController(
      text: session?.description ?? '',
    );
    _locationController = TextEditingController(text: session?.location ?? '');

    final DateTime base = DateTime.now().add(const Duration(days: 1));
    final DateTime defaultStart = DateTime(
      base.year,
      base.month,
      base.day,
      8,
      0,
    );

    _startAt = session?.startAt ?? defaultStart;
    _endAt = session?.endAt ?? defaultStart.add(const Duration(hours: 2));
    _checkInOpenAt =
        session?.checkInOpenAt ??
        defaultStart.subtract(const Duration(minutes: 30));
    _checkInDeadline = session?.checkInDeadline ?? defaultStart;
    _checkInCloseAt =
        session?.checkInCloseAt ?? defaultStart.add(const Duration(minutes: 30));
    _checkOutOpenAt =
        session?.checkOutOpenAt ?? defaultStart.add(const Duration(hours: 2));
    _checkOutDueAt =
        session?.checkOutDueAt ??
        defaultStart.add(const Duration(hours: 2, minutes: 15));
    _checkOutCloseAt =
        session?.checkOutCloseAt ??
        defaultStart.add(const Duration(hours: 2, minutes: 45));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime(
    DateTime initial,
    ValueChanged<DateTime> onPicked,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
      helpText: 'Pilih tanggal',
    );
    if (date == null || !mounted) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: 'Pilih waktu',
    );
    if (time == null || !mounted) return;

    onPicked(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  String? _validateSequence() {
    if (!_startAt.isBefore(_endAt)) {
      return 'Waktu mulai harus sebelum waktu selesai.';
    }
    if (_checkInOpenAt.isAfter(_checkInDeadline)) {
      return 'Check-in dibuka harus sebelum batas On Time.';
    }
    if (_checkInDeadline.isAfter(_checkInCloseAt)) {
      return 'Batas On Time harus sebelum check-in ditutup.';
    }
    if (_checkOutOpenAt.isAfter(_checkOutDueAt)) {
      return 'Check-out dibuka harus sebelum target check-out.';
    }
    if (_checkOutDueAt.isAfter(_checkOutCloseAt)) {
      return 'Target check-out harus sebelum check-out ditutup.';
    }
    if (_checkInCloseAt.isAfter(_checkOutCloseAt)) {
      return 'Check-in harus ditutup sebelum check-out ditutup.';
    }
    return null;
  }

  Future<void> _save(SessionStatus status) async {
    if (!_formKey.currentState!.validate()) return;

    final String? sequenceError = _validateSequence();
    if (sequenceError != null) {
      _showMessage(sequenceError);
      return;
    }

    setState(() => _savingStatus = status);

    final DateTime now = DateTime.now();
    final AttendanceSessionModel model = AttendanceSessionModel(
      sessionId: widget.session?.sessionId ?? '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      startAt: _startAt,
      endAt: _endAt,
      checkInOpenAt: _checkInOpenAt,
      checkInDeadline: _checkInDeadline,
      checkInCloseAt: _checkInCloseAt,
      checkOutOpenAt: _checkOutOpenAt,
      checkOutDueAt: _checkOutDueAt,
      checkOutCloseAt: _checkOutCloseAt,
      status: status,
      createdBy: widget.session?.createdBy ?? widget.user.uid,
      createdAt: widget.session?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      await SessionService.instance.save(model);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingStatus = null);
      _showMessage(readableError(error));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Sesi' : 'Buat Sesi')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            const _FormSectionTitle('Informasi Sesi'),
            AppTextField(
              controller: _titleController,
              label: 'Nama Sesi',
              hint: 'Contoh: Rapat Anggota Bulanan',
              prefixIcon: Icons.title,
              textInputAction: TextInputAction.next,
              validator: (String? value) =>
                  Validators.required(value, label: 'Nama sesi'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _descriptionController,
              label: 'Deskripsi',
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              validator: (String? value) =>
                  Validators.required(value, label: 'Deskripsi'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _locationController,
              label: 'Lokasi',
              hint: 'Contoh: Aula Utama',
              prefixIcon: Icons.place_outlined,
              textInputAction: TextInputAction.done,
              validator: (String? value) =>
                  Validators.required(value, label: 'Lokasi'),
            ),
            const _FormSectionTitle('Jadwal Kegiatan'),
            _DateTimeTile(
              label: 'Mulai',
              value: _startAt,
              onTap: () => _pickDateTime(
                _startAt,
                (DateTime value) => setState(() => _startAt = value),
              ),
            ),
            const SizedBox(height: 10),
            _DateTimeTile(
              label: 'Selesai',
              value: _endAt,
              onTap: () => _pickDateTime(
                _endAt,
                (DateTime value) => setState(() => _endAt = value),
              ),
            ),
            const _FormSectionTitle('Jadwal Check-in'),
            _DateTimeTile(
              label: 'Check-in dibuka',
              value: _checkInOpenAt,
              onTap: () => _pickDateTime(
                _checkInOpenAt,
                (DateTime value) => setState(() => _checkInOpenAt = value),
              ),
            ),
            const SizedBox(height: 10),
            _DateTimeTile(
              label: 'Batas On Time',
              value: _checkInDeadline,
              onTap: () => _pickDateTime(
                _checkInDeadline,
                (DateTime value) => setState(() => _checkInDeadline = value),
              ),
            ),
            const SizedBox(height: 10),
            _DateTimeTile(
              label: 'Check-in ditutup',
              value: _checkInCloseAt,
              onTap: () => _pickDateTime(
                _checkInCloseAt,
                (DateTime value) => setState(() => _checkInCloseAt = value),
              ),
            ),
            const _FormSectionTitle('Jadwal Check-out'),
            _DateTimeTile(
              label: 'Check-out dibuka',
              value: _checkOutOpenAt,
              onTap: () => _pickDateTime(
                _checkOutOpenAt,
                (DateTime value) => setState(() => _checkOutOpenAt = value),
              ),
            ),
            const SizedBox(height: 10),
            _DateTimeTile(
              label: 'Target check-out',
              value: _checkOutDueAt,
              onTap: () => _pickDateTime(
                _checkOutDueAt,
                (DateTime value) => setState(() => _checkOutDueAt = value),
              ),
            ),
            const SizedBox(height: 10),
            _DateTimeTile(
              label: 'Check-out ditutup',
              value: _checkOutCloseAt,
              onTap: () => _pickDateTime(
                _checkOutCloseAt,
                (DateTime value) => setState(() => _checkOutCloseAt = value),
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Publikasikan',
              icon: Icons.campaign_outlined,
              isLoading: _savingStatus == SessionStatus.published,
              onPressed: _isSaving
                  ? null
                  : () => _save(SessionStatus.published),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Simpan Draft',
              variant: AppButtonVariant.outline,
              isLoading: _savingStatus == SessionStatus.draft,
              onPressed: _isSaving ? null : () => _save(SessionStatus.draft),
            ),
            const SizedBox(height: 10),
            const Text(
              'Draft tidak terlihat oleh participant. Menyimpan sesi yang '
              'sudah dipublikasikan sebagai Draft akan menariknya kembali.',
              style: TextStyle(fontSize: 11, color: AppColors.neutral),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.event_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.neutral,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateHelpers.formatDate(value)} • '
                      '${DateHelpers.formatTime(value)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.edit_calendar_outlined,
                size: 18,
                color: AppColors.neutral,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
