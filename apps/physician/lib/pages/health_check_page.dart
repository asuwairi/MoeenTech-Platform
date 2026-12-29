import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/user.dart';
import '../services/api_service.dart';
import '../utils/app_toast.dart';
import '../utils/horizons.dart';
import '../widgets/live_camera.dart';

class HealthCheckPage extends StatefulWidget {
  final User doctor;
  const HealthCheckPage({super.key, required this.doctor});

  @override
  State<HealthCheckPage> createState() => _HealthCheckPageState();
}

class _HealthCheckPageState extends State<HealthCheckPage> {
  final _patientNameCtrl = TextEditingController();
  final _patientMrnCtrl = TextEditingController();
  int _pain = 3;
  final Set<String> _selectedSymptoms = {};
  final Set<String> _selectedMeds = {};
  final List<Uint8List?> _images = List.filled(4, null);
  final List<String?> _statusKeys = List.filled(4, null);
  final List<bool> _uploading = List.filled(4, false);
  bool _isSubmitting = false;

  static const _symptomKeys = [
    'fever',
    'redness',
    'swelling',
    'open_wound',
    'numbness',
    'itching',
    'fatigue',
    'headache',
  ];

  String _slotStatus(S s, int i) {
    final key = _statusKeys[i];
    if (key == 'uploading') return s.uploading;
    if (key == 'uploaded') return s.imageUploaded;
    return s.noImageCaptured;
  }

  Future<void> _captureImage() async {
    final s = S.of(context);
    final emptyIndex = _images.indexWhere((b) => b == null);
    if (emptyIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.already4Images)),
      );
      return;
    }
    try {
      final bytes = await captureWithCamera(context);
      if (bytes == null || !mounted) return;
      final file = XFile.fromData(
        bytes,
        name: 'capture_$emptyIndex.jpg',
        mimeType: 'image/jpeg',
      );
      await _setImage(emptyIndex, file);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${s.cameraError}: $e')),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    final emptyIndex = _images.indexWhere((b) => b == null);
    if (emptyIndex == -1) return;
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null) return;
    await _setImage(emptyIndex, file);
  }

  Future<void> _setImage(int index, XFile file) async {
    final s = S.of(context);
    final bytes = await file.readAsBytes();
    setState(() {
      _images[index] = bytes;
      _statusKeys[index] = 'uploading';
      _uploading[index] = true;
    });
    await ApiService.instance.uploadImage(file);
    if (!mounted) return;
    setState(() {
      _statusKeys[index] = 'uploaded';
      _uploading[index] = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.imageReadySnack)),
    );
  }

  void _retake() {
    setState(() {
      for (var i = 0; i < 4; i++) {
        _images[i] = null;
        _statusKeys[i] = null;
        _uploading[i] = false;
      }
    });
  }

  Future<void> _submit() async {
    final s = S.of(context);
    final patientName = _patientNameCtrl.text.trim();
    if (patientName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enterPatientNameRequired)),
      );
      return;
    }
    if (!_images.any((b) => b != null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.captureAtLeastOne)),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final id = 'c${MockDb.checks.length + 1}';
    final mrn = _patientMrnCtrl.text.trim().isEmpty
        ? 'MRN-${DateTime.now().millisecondsSinceEpoch % 100000}'
        : _patientMrnCtrl.text.trim();

    final check = HealthCheck(
      id: id,
      doctorId: widget.doctor.id,
      patientName: patientName,
      patientMrn: mrn,
      date: DateTime.now(),
      painLevel: _pain,
      symptoms: _selectedSymptoms.toList(),
      medications: _selectedMeds.toList(),
      imageNote: '${_images.where((b) => b != null).length}',
    );
    MockDb.checks.insert(0, check);

    final riskKey = _computeRiskKey(_pain, _selectedSymptoms);
    final imageCount = _images.where((b) => b != null).length;
    final horizons = HorizonMath.build(
      riskKey: riskKey,
      painLevel: _pain,
      symptoms: _selectedSymptoms.toList(),
    );

    await ApiService.instance.submitHealthCheck({
      'id': 'CASE-${DateTime.now().millisecondsSinceEpoch}',
      'doctorId': widget.doctor.id,
      'physicianName': widget.doctor.name,
      'patientName': patientName,
      'patientMrn': mrn,
      'department': 'Diabetic Foot Clinic',
      'pain': _pain,
      'painLevel': _pain,
      'symptoms': _selectedSymptoms.toList(),
      'medications': _selectedMeds.toList(),
      'risk': riskKey,
      'imageCount': imageCount,
      'source': 'physician-app',
      'horizons': {
        'h24': {
          'probability': horizons.h24.probability,
          'riskLevel': horizons.h24.riskLevel,
        },
        'h48': {
          'probability': horizons.h48.probability,
          'riskLevel': horizons.h48.riskLevel,
        },
        'd7': {
          'probability': horizons.d7.probability,
          'riskLevel': horizons.d7.riskLevel,
        },
      },
    });

    MockDb.results.insert(
      0,
      Result(
        checkId: id,
        risk: riskKey,
        recommendation: riskKey,
        horizons: horizons,
      ),
    );
    MockDb.bump();

    if (!mounted) return;
    AppToast.success(context: context, message: s.checkSubmitted);
    if (riskKey == 'emergency' || riskKey == 'high') {
      AppToast.emergency(
        context: context,
        risk: s.risk(riskKey),
        recommendation: s.riskRecommendation(riskKey),
        date: DateTime.now(),
      );
    }

    _patientNameCtrl.clear();
    _patientMrnCtrl.clear();
    setState(() {
      _isSubmitting = false;
      _pain = 3;
      _selectedSymptoms.clear();
      _selectedMeds.clear();
      for (var i = 0; i < 4; i++) {
        _images[i] = null;
        _statusKeys[i] = null;
        _uploading[i] = false;
      }
    });
  }

  String _computeRiskKey(int pain, Set<String> symptoms) {
    int score = pain;
    for (final sym in symptoms) {
      if ({'fever', 'open_wound', 'redness'}.contains(sym)) score += 3;
      if ({'numbness', 'swelling', 'itching'}.contains(sym)) score += 2;
    }
    if (score >= 12) return 'emergency';
    if (score >= 8) return 'high';
    if (score >= 4) return 'medium';
    return 'low';
  }

  @override
  void dispose() {
    _patientNameCtrl.dispose();
    _patientMrnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final filled = _images.where((b) => b != null).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.patientInfo, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _patientNameCtrl,
            decoration: InputDecoration(
              labelText: s.patientName,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _patientMrnCtrl,
            decoration: InputDecoration(
              labelText: s.patientMrn,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 20),
          Text(s.captureImages, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (_, i) {
              final bytes = _images[i];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (bytes != null)
                        Image.memory(bytes, fit: BoxFit.cover)
                      else
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.photo_camera,
                              size: 36,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${s.imageN} ${i + 1}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      Positioned(
                        bottom: 8,
                        left: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_uploading[i]) ...[
                                const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  _slotStatus(s, i),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: filled > 0 ? _retake : null,
                  icon: const Icon(Icons.refresh),
                  label: Text(s.reset),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    foregroundColor: Colors.purple.shade300,
                    side: BorderSide(color: Colors.purple.shade300),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: filled < 4 ? _captureImage : null,
                  icon: const Icon(Icons.camera_alt),
                  label: Text(s.capture),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: filled < 4 ? _pickFromGallery : null,
            icon: const Icon(Icons.photo_library),
            label: Text(s.chooseGallery),
          ),
          const SizedBox(height: 16),
          Text('${s.painLevel}: $_pain', style: theme.textTheme.titleMedium),
          Slider(
            value: _pain.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            label: '$_pain',
            onChanged: (v) => setState(() => _pain = v.round()),
            activeColor: AppColors.primary,
          ),
          const SizedBox(height: 8),
          Text(s.selectSymptoms, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _symptomKeys.map((key) {
              final selected = _selectedSymptoms.contains(key);
              return FilterChip(
                label: Text(s.symptom(key)),
                selected: selected,
                onSelected: (val) => setState(() {
                  if (val) {
                    _selectedSymptoms.add(key);
                  } else {
                    _selectedSymptoms.remove(key);
                  }
                }),
                selectedColor: AppColors.secondary,
                checkmarkColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(s.medications, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            s.medicationsHint,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: Text(s.medHypoglycemic),
                selected: _selectedMeds.contains('hypoglycemic'),
                onSelected: (val) => setState(() {
                  if (val) {
                    _selectedMeds.add('hypoglycemic');
                  } else {
                    _selectedMeds.remove('hypoglycemic');
                  }
                }),
                selectedColor: AppColors.secondary,
                checkmarkColor: Colors.black,
              ),
              FilterChip(
                label: Text(s.medInsulin),
                selected: _selectedMeds.contains('insulin'),
                onSelected: (val) => setState(() {
                  if (val) {
                    _selectedMeds.add('insulin');
                  } else {
                    _selectedMeds.remove('insulin');
                  }
                }),
                selectedColor: AppColors.secondary,
                checkmarkColor: Colors.black,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      s.submitAnalysis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
