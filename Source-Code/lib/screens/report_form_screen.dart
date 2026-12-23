import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/constants/seed_data.dart';
import '../core/widgets/category_icon.dart';
import '../models/obstacle_report.dart';
import '../services/location_service.dart';
import '../services/photo_service.dart';
import '../state/access_map_controller.dart';
import 'report_detail_screen.dart';

/// Tab 2: guided barrier submission form with photo, location and auto-authority.
class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({
    super.key,
    required this.controller,
    PhotoService? photoService,
    LocationService? locationService,
  })  : _photoService = photoService,
        _locationService = locationService;

  final AccessMapController controller;
  final PhotoService? _photoService;
  final LocationService? _locationService;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  ObstacleCategory _category = ObstacleCategory.brokenRamp;
  ReportSeverity _severity = ReportSeverity.high;
  String _ward = SeedData.wards.first;
  Uint8List? _photoBytes;
  String? _photoName;
  bool _submitting = false;
  String? _statusMessage;

  late final PhotoService _photoService =
      widget._photoService ?? PhotoService();
  late final LocationService _locationService =
      widget._locationService ?? const LocationService();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _titleController.clear();
    _descriptionController.clear();
    _addressController.clear();
    _latitudeController.clear();
    _longitudeController.clear();
    setState(() {
      _category = ObstacleCategory.brokenRamp;
      _severity = ReportSeverity.high;
      _ward = SeedData.wards.first;
      _photoBytes = null;
      _photoName = null;
      _statusMessage = null;
    });
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    final result = fromCamera
        ? await _photoService.pickFromCamera()
        : await _photoService.pickFromGallery();
    if (!mounted) return;
    setState(() {
      if (result != null) {
        _photoBytes = result.bytes;
        _photoName = result.name;
        _statusMessage = null;
      } else {
        _statusMessage = fromCamera
            ? 'Camera unavailable or cancelled. Try Choose photo.'
            : 'No photo selected. A category illustration will be shown.';
      }
    });
  }

  Future<void> _useGps() async {
    final fix = await _locationService.getCurrentPosition();
    if (!mounted) return;
    setState(() {
      if (fix == null) {
        _statusMessage = 'GPS unavailable. Enter coordinates manually.';
      } else {
        _latitudeController.text = fix.latitude.toStringAsFixed(5);
        _longitudeController.text = fix.longitude.toStringAsFixed(5);
        _statusMessage = 'GPS fix applied. Check the location before submitting.';
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final report = await widget.controller.submitReport(
        category: _category,
        title: _titleController.text,
        description: _descriptionController.text,
        severity: _severity,
        ward: _ward,
        address: _addressController.text,
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
        photoDataBase64: _photoBytes == null ? null : base64Encode(_photoBytes!),
      );
      if (!mounted) return;
      _resetForm();
      final authority = widget.controller.authorityFor(report);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            report.status == ReportStatus.queuedOffline
                ? '${report.id} queued offline - sync in Activity'
                : '${report.id} sent to ${authority.name}',
          ),
        ),
      );
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ReportDetailScreen(
            controller: widget.controller,
            reportId: report.id,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save report: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authority = widget.controller.router.resolve(
      category: _category,
      ward: _ward,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Text(
          'Report an accessibility barrier',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Photos and location go to the responsible authority. '
          'AccessMap does not plan routes.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        if (widget.controller.offlineMode)
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.cloud_off),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Offline mode is on: reports are queued on this device '
                      'until you tap Sync Now in Activity.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 14),
              _SectionLabel(text: '1. What is the barrier?'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in ObstacleCategory.values)
                    ChoiceChip(
                      avatar: Icon(category.icon,
                          size: 16, color: category.color),
                      label: Text(category.shortLabel),
                      selected: _category == category,
                      onSelected: (selected) {
                        if (selected) setState(() => _category = category);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _category.description,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Short title',
                  hintText: 'e.g. Broken kerb ramp at library entrance',
                  prefixIcon: Icon(Icons.title),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().length < 6) {
                    return 'Enter a title of at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Describe the obstacle',
                  hintText: 'What makes it hard or unsafe to use?',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().length < 12) {
                    return 'Add at least 12 characters so the authority can act';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _SectionLabel(text: '2. Impact severity'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final severity in ReportSeverity.values)
                    ChoiceChip(
                      label: Text(severity.label),
                      selected: _severity == severity,
                      onSelected: (selected) {
                        if (selected) setState(() => _severity = severity);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _SectionLabel(text: '3. Attach a photo (optional)'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickPhoto(fromCamera: false),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Choose photo'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickPhoto(fromCamera: true),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Take photo'),
                    ),
                  ),
                ],
              ),
              if (_photoBytes != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _photoBytes!,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _photoName ?? 'Attached photo',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove photo',
                      onPressed: () => setState(() {
                        _photoBytes = null;
                        _photoName = null;
                      }),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _SectionLabel(text: '4. Where is it?'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _ward,
                decoration: const InputDecoration(
                  labelText: 'Ward',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
                items: [
                  for (final ward in SeedData.wards)
                    DropdownMenuItem(value: ward, child: Text(ward)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _ward = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Street / landmark',
                  hintText: 'e.g. Opposite Central Library, main entrance',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 4) {
                    return 'Enter a street name or landmark';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latitudeController,
                      decoration: const InputDecoration(labelText: 'Latitude'),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true, signed: true),
                      validator: (value) => _validateCoordinate(value, 90, 'latitude'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _longitudeController,
                      decoration: const InputDecoration(labelText: 'Longitude'),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true, signed: true),
                      validator: (value) => _validateCoordinate(value, 180, 'longitude'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _useGps,
                icon: const Icon(Icons.my_location),
                label: const Text('Use current GPS location'),
              ),
              const SizedBox(height: 16),
              _SectionLabel(text: '5. Auto-assigned authority'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CategoryIcon(category: _category),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              authority.name,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${authority.department} - ${authority.slaDays}-day target',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Matched by ${_category.shortLabel} + $_ward',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  _statusMessage!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  widget.controller.offlineMode
                      ? 'Save to offline queue'
                      : 'Submit report to authority',
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'Simulated dispatch - no live municipal API is connected.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String? _validateCoordinate(String? value, double limit, String name) {
    final parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null) return 'Enter a valid $name';
    if (parsed < -limit || parsed > limit) {
      return '$name must be between -$limit and $limit';
    }
    return null;
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
