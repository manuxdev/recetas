import 'dart:async';
import 'dart:math' as math;

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S25 "Control de calidad": conteo real de unidades, calificación,
/// etiquetas, nota de voz, foto y opción de clonar como nueva versión.
class QualityCheckViewModel extends BaseViewModel with NavigatorMixin {
  QualityCheckViewModel(
    this._batchRepository,
    this._catalogRepository,
    this._mediaRepository,
    this._notificationsRepository,
  );

  // Intervalos visuales para onda de audio simulada mientras se graba o reproduce.
  static const Duration _recordSampleInterval = Duration(milliseconds: 125);
  static const Duration _playSampleInterval = Duration(milliseconds: 100);
  static const List<int> _seedBars = [
    10,
    18,
    26,
    14,
    30,
    22,
    12,
    28,
    24,
    20,
    16,
    24,
    28,
    18,
    12,
    22,
    26,
    20,
    14,
    24,
  ];

  final BatchRepository _batchRepository;
  final CatalogRepository _catalogRepository;
  final MediaRepository _mediaRepository;
  final NotificationsRepository _notificationsRepository;

  Batch? _batch;
  int _goodUnits = 0;
  int _defectiveUnits = 0;
  int _rating = 4;
  Set<String> _likedIds = {};
  Set<String> _missedIds = {};
  String _nextChangeNote = '';
  bool _hasPhoto = false;
  String? _photoPath;
  int _nextVersionNumber = 2;
  int _changesCount = 0;

  // Estado de nota de voz (C12)
  VoiceNoteStatus _voiceStatus = VoiceNoteStatus.idle;
  List<int> _bars = List<int>.from(_seedBars);
  int _recTicks = 0;
  int _voiceDurationSec = 0;
  String? _voiceNotePath;
  bool _nativeRecordingActive = false;
  bool _isPlaying = false;
  double _playbackProgress = 0;
  Timer? _recTimer;
  Timer? _playTimer;

  Batch? get batch => _batch;
  int get goodUnits => _goodUnits;
  int get defectiveUnits => _defectiveUnits;
  int get totalMade => _goodUnits + _defectiveUnits;
  int get rating => _rating;
  Set<String> get likedIds => _likedIds;
  Set<String> get missedIds => _missedIds;
  String get nextChangeNote => _nextChangeNote;
  bool get hasPhoto => _hasPhoto;
  String? get photoPath => _photoPath;
  bool get canSave => _goodUnits > 0 && !isBusy;
  bool get canCloneVersion => _nextChangeNote.trim().isNotEmpty;
  String get nextVersionCode => 'v$_nextVersionNumber';
  int get changesCount => _changesCount;

  VoiceNoteStatus get voiceStatus => _voiceStatus;
  List<int> get bars => _bars;
  int get recordingElapsedSec => _recTicks ~/ 8;
  int get voiceDurationSec => _voiceDurationSec;
  bool get isPlaying => _isPlaying;
  double get playbackProgress => _playbackProgress;

  int get realUnitCostCup {
    final b = _batch;
    if (b == null || _goodUnits <= 0) return 0;
    return (b.totalCostCup / _goodUnits).round();
  }

  Future<void> init(String batchId) async {
    _batch = await runBusyFuture(_batchRepository.getBatchById(batchId));
    final b = _batch;
    if (b != null) {
      final existingQc = b.qualityCheck;
      if (existingQc != null) {
        _goodUnits = existingQc.goodUnits;
        _defectiveUnits = existingQc.defectiveUnits;
        _rating = existingQc.rating;
        _nextChangeNote = existingQc.nextChangeNote ?? '';
        _hasPhoto = existingQc.hasPhoto;
        _photoPath = existingQc.photoPath;
        if (existingQc.voiceNoteDurationSec != null) {
          _voiceStatus = VoiceNoteStatus.recorded;
          _voiceDurationSec = existingQc.voiceNoteDurationSec!;
          _voiceNotePath = existingQc.voiceNotePath;
          if (existingQc.voiceBars.isNotEmpty) {
            _bars = existingQc.voiceBars;
          }
        }
      } else {
        _goodUnits = b.expectedUnits;
      }

      final versions = await _catalogRepository.getVersionsForProduct(
        b.productId,
      );
      _nextVersionNumber = versions.length + 1;

      final detail = await _batchRepository.getBatchDetail(batchId);
      _changesCount = detail?.events.length ?? 0;
    }
    notifyListeners();
  }

  Future<void> openLogChanges() async {
    final b = _batch;
    if (b == null) return;
    await navigationService.navigateToBatchEventsView(batchId: b.id);
    final refreshed = await _batchRepository.getBatchById(b.id);
    final detail = await _batchRepository.getBatchDetail(b.id);
    if (refreshed != null) {
      _batch = refreshed;
      _changesCount = detail?.events.length ?? 0;
      if (refreshed.qualityCheck != null) {
        _goodUnits = refreshed.qualityCheck!.goodUnits;
        _defectiveUnits = refreshed.qualityCheck!.defectiveUnits;
      } else if (detail != null) {
        final burned = detail.events
            .where((e) => e.kind == BatchEventKind.burnedLost)
            .fold<int>(0, (sum, e) => sum + e.deltaValue.round());
        if (burned > 0) {
          _defectiveUnits = burned;
        }
        _goodUnits = math.max(0, refreshed.expectedUnits - _defectiveUnits);
      }
      notifyListeners();
    }
  }

  void setGoodUnits(int value) {
    _goodUnits = value.clamp(0, 9999);
    notifyListeners();
  }

  void setDefectiveUnits(int value) {
    _defectiveUnits = value.clamp(0, 9999);
    notifyListeners();
  }

  void setRating(int value) {
    _rating = value.clamp(1, 5);
    notifyListeners();
  }

  void setLikedIds(Set<String> value) {
    _likedIds = value;
    notifyListeners();
  }

  void setMissedIds(Set<String> value) {
    _missedIds = value;
    notifyListeners();
  }

  void setNextChangeNote(String value) {
    _nextChangeNote = value;
    notifyListeners();
  }

  void appendSuggestion(String suggestion) {
    final trimmed = _nextChangeNote.trim();
    if (trimmed.isEmpty) {
      _nextChangeNote = suggestion[0].toUpperCase() + suggestion.substring(1);
    } else if (!trimmed.toLowerCase().contains(suggestion.toLowerCase())) {
      _nextChangeNote = '$trimmed, $suggestion';
    }
    notifyListeners();
  }

  Future<PhotoCaptureStatus> capturePhoto(PhotoCaptureSource source) async {
    final result = await _mediaRepository.capturePhoto(source);
    if (result.status == PhotoCaptureStatus.success &&
        result.filePath != null) {
      _photoPath = result.filePath;
      _hasPhoto = true;
      notifyListeners();
    }
    return result.status;
  }

  void takePhoto() {
    _hasPhoto = true;
    notifyListeners();
  }

  Future<void> removePhoto() async {
    final prev = _photoPath;
    _hasPhoto = false;
    _photoPath = null;
    notifyListeners();
    await _mediaRepository.deleteLocalFile(prev);
  }

  Future<VoiceRecordStartStatus> startRecording() async {
    _recTimer?.cancel();
    _playTimer?.cancel();
    await _mediaRepository.stopAudioPlayback();

    final startStatus = await _mediaRepository.startVoiceRecording();
    if (startStatus != VoiceRecordStartStatus.started) {
      return startStatus;
    }

    final random = math.Random();
    _nativeRecordingActive = true;
    _voiceStatus = VoiceNoteStatus.recording;
    _recTicks = 0;
    _isPlaying = false;
    _playbackProgress = 0;
    notifyListeners();

    _recTimer = Timer.periodic(_recordSampleInterval, (_) async {
      _recTicks++;
      int barHeight = 6 + random.nextInt(24);
      if (_nativeRecordingActive) {
        final realAmp = await _mediaRepository.sampleRecordingAmplitude();
        if (realAmp != null) {
          barHeight = realAmp;
        }
      }
      _bars = [..._bars.skip(1), barHeight];
      notifyListeners();
    });
    return startStatus;
  }

  Future<void> stopRecording() async {
    _recTimer?.cancel();
    if (_nativeRecordingActive) {
      final path = await _mediaRepository.stopVoiceRecording();
      if (path != null) {
        _voiceNotePath = path;
      }
      _nativeRecordingActive = false;
    }
    _voiceStatus = VoiceNoteStatus.recorded;
    _voiceDurationSec = math.max(1, _recTicks ~/ 8);
    _playbackProgress = 0;
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> togglePlay() async {
    if (_voiceStatus != VoiceNoteStatus.recorded) return;
    if (_isPlaying) {
      _playTimer?.cancel();
      await _mediaRepository.stopAudioPlayback();
      _isPlaying = false;
      notifyListeners();
      return;
    }
    if (_playbackProgress >= 1.0) {
      _playbackProgress = 0;
    }
    _isPlaying = true;
    notifyListeners();

    final path = _voiceNotePath;
    if (path != null && path.isNotEmpty) {
      final started = await _mediaRepository.playAudioFile(
        path,
        onProgress: (p) {
          _playbackProgress = p;
          notifyListeners();
        },
        onComplete: () {
          _isPlaying = false;
          _playbackProgress = 1.0;
          notifyListeners();
        },
      );
      if (started) return;
    }

    // Respaldo visual cuando la nota viene de datos de ejemplo sin archivo local.
    final step = 0.1 / math.max(1, _voiceDurationSec);
    _playTimer = Timer.periodic(_playSampleInterval, (_) {
      final next = _playbackProgress + step;
      if (next >= 1.0) {
        _playTimer?.cancel();
        _playbackProgress = 1.0;
        _isPlaying = false;
      } else {
        _playbackProgress = next;
      }
      notifyListeners();
    });
  }

  Future<void> deleteVoiceNote() async {
    _recTimer?.cancel();
    _playTimer?.cancel();
    if (_nativeRecordingActive) {
      await _mediaRepository.cancelVoiceRecording();
      _nativeRecordingActive = false;
    }
    await _mediaRepository.stopAudioPlayback();
    final prevPath = _voiceNotePath;
    _voiceStatus = VoiceNoteStatus.idle;
    _voiceDurationSec = 0;
    _voiceNotePath = null;
    _playbackProgress = 0;
    _isPlaying = false;
    _bars = List<int>.from(_seedBars);
    notifyListeners();
    await _mediaRepository.deleteLocalFile(prevPath);
  }

  void close() => navigationService.back();

  Future<String?> save({
    required bool cloneNewVersion,
    required List<String> likedLabels,
    required List<String> missedLabels,
  }) async {
    final b = _batch;
    if (b == null || !canSave) return null;

    final note = _nextChangeNote.trim();
    final check = QualityCheck(
      goodUnits: _goodUnits,
      defectiveUnits: _defectiveUnits,
      rating: _rating,
      likedTags: likedLabels,
      missedTags: missedLabels,
      nextChangeNote: note.isEmpty ? null : note,
      voiceNoteDurationSec: _voiceStatus == VoiceNoteStatus.recorded
          ? _voiceDurationSec
          : null,
      voiceNotePath: _voiceStatus == VoiceNoteStatus.recorded
          ? _voiceNotePath
          : null,
      voiceBars: _voiceStatus == VoiceNoteStatus.recorded ? _bars : const [],
      hasPhoto: _hasPhoto,
      photoPath: _hasPhoto ? _photoPath : null,
      createdAt: DateTime.now(),
    );

    String? clonedCode;
    await runBusyFuture(() async {
      await _batchRepository.saveQualityCheck(batchId: b.id, check: check);
      await _notificationsRepository.cancelOvenTimer(b.id);
      await _notificationsRepository.cancelOngoingOvenTimer(b.id);
      await _notificationsRepository.playSound(BakerySound.batchSaved);
      if (cloneNewVersion && note.isNotEmpty) {
        final created = await _catalogRepository.cloneVersionWithNote(
          baseVersionId: b.versionId,
          changeNote: note,
        );
        clonedCode = created.code;
      }
    }());

    navigationService.back();
    return clonedCode;
  }

  @override
  void dispose() {
    _recTimer?.cancel();
    _playTimer?.cancel();
    if (_nativeRecordingActive) {
      unawaited(_mediaRepository.cancelVoiceRecording());
    }
    unawaited(_mediaRepository.stopAudioPlayback());
    super.dispose();
  }
}
