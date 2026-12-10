import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/data/datasource/device/app_audio_session.dart';
import 'package:recetas/data/datasource/device/media_datasource.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:record/record.dart';

/// Implementación nativa Android + iOS de [MediaDt] con `image_picker`,
/// `record` y `audioplayers`, con respaldo seguro si no hay plugins (tests).
class MediaImplDt implements MediaDt {
  MediaImplDt({ImagePicker? picker, bool enabled = true})
    : _picker = picker ?? ImagePicker(),
      _enabled = enabled;

  final ImagePicker _picker;
  final bool _enabled;

  AudioRecorder? _recorder;
  AudioPlayer? _player;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<void>? _completeSub;
  Duration _currentAudioDuration = Duration.zero;
  String? _activeRecordingPath;

  @override
  Future<void> init() async {
    if (!_enabled || kIsWeb) return;
    try {
      final docs = await getApplicationDocumentsDirectory();
      LocalMediaPath.configure(docs.path);
    } catch (_) {}
  }

  Future<Directory> _ensureMediaDir() async {
    final docs = await getApplicationDocumentsDirectory();
    LocalMediaPath.configure(docs.path);
    final dir = Directory(p.join(docs.path, LocalMediaPath.folder));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<PhotoCaptureResult> capturePhoto(PhotoCaptureSource source) async {
    if (!_enabled || kIsWeb) {
      return const PhotoCaptureResult(status: PhotoCaptureStatus.error);
    }
    try {
      final imageSource = source == PhotoCaptureSource.camera
          ? ImageSource.camera
          : ImageSource.gallery;
      final picked = await _picker.pickImage(
        source: imageSource,
        maxWidth: 1280,
        imageQuality: 82,
      );
      if (picked == null) {
        // La cámara igual pudo alterar AVAudioSession.
        await AppAudioSession.ensurePlayback();
        return const PhotoCaptureResult(status: PhotoCaptureStatus.cancelled);
      }

      final dir = await _ensureMediaDir();
      final ext = p.extension(picked.path).isEmpty
          ? '.jpg'
          : p.extension(picked.path);
      final targetPath = p.join(
        dir.path,
        'photo_${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      await File(picked.path).copy(targetPath);
      await AppAudioSession.ensurePlayback();
      return PhotoCaptureResult(
        status: PhotoCaptureStatus.success,
        filePath: targetPath,
      );
    } on MissingPluginException {
      await AppAudioSession.ensurePlayback();
      return PhotoCaptureResult(
        status: source == PhotoCaptureSource.camera
            ? PhotoCaptureStatus.cameraUnavailable
            : PhotoCaptureStatus.error,
      );
    } on PlatformException catch (e) {
      await AppAudioSession.ensurePlayback();
      final code = e.code.toLowerCase();
      final msg = (e.message ?? '').toLowerCase();
      if (code.contains('denied') ||
          msg.contains('denied') ||
          msg.contains('permission')) {
        return const PhotoCaptureResult(
          status: PhotoCaptureStatus.permissionDenied,
        );
      }
      if (source == PhotoCaptureSource.camera ||
          code.contains('camera') ||
          msg.contains('camera') ||
          msg.contains('no available')) {
        return const PhotoCaptureResult(
          status: PhotoCaptureStatus.cameraUnavailable,
        );
      }
      return const PhotoCaptureResult(status: PhotoCaptureStatus.error);
    } catch (_) {
      await AppAudioSession.ensurePlayback();
      return PhotoCaptureResult(
        status: source == PhotoCaptureSource.camera
            ? PhotoCaptureStatus.cameraUnavailable
            : PhotoCaptureStatus.error,
      );
    }
  }

  @override
  Future<void> deleteLocalFile(String? path) async {
    final resolved = LocalMediaPath.resolve(path);
    if (resolved == null || kIsWeb) return;
    try {
      final file = File(resolved);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  @override
  Future<VoiceRecordStartStatus> startVoiceRecording() async {
    if (!_enabled || kIsWeb) return VoiceRecordStartStatus.unavailable;
    try {
      _recorder ??= AudioRecorder();
      final permitted = await _recorder!.hasPermission();
      if (!permitted) return VoiceRecordStartStatus.permissionDenied;

      // Sesión playAndRecord + parlante antes de abrir el micrófono.
      await AppAudioSession.ensureRecording();

      final dir = await _ensureMediaDir();
      final filePath = p.join(
        dir.path,
        'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      _activeRecordingPath = filePath;
      await _recorder!.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: filePath,
      );
      return VoiceRecordStartStatus.started;
    } on MissingPluginException {
      _activeRecordingPath = null;
      return VoiceRecordStartStatus.unavailable;
    } on PlatformException catch (e) {
      _activeRecordingPath = null;
      final code = e.code.toLowerCase();
      final msg = (e.message ?? '').toLowerCase();
      if (code.contains('denied') || msg.contains('permission')) {
        return VoiceRecordStartStatus.permissionDenied;
      }
      return VoiceRecordStartStatus.unavailable;
    } catch (_) {
      _activeRecordingPath = null;
      return VoiceRecordStartStatus.unavailable;
    }
  }

  @override
  Future<int?> sampleRecordingAmplitude() async {
    final rec = _recorder;
    if (!_enabled || kIsWeb || rec == null) return null;
    try {
      final amp = await rec.getAmplitude();
      // Convierte dBFS típico [-50, 0] en altura visual [6, 30].
      final normalized = ((amp.current + 50.0) / 50.0).clamp(0.0, 1.0);
      return (6 + normalized * 24).round();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> stopVoiceRecording() async {
    final rec = _recorder;
    if (!_enabled || kIsWeb || rec == null) return null;
    try {
      final path = await rec.stop();
      final resolved = path ?? _activeRecordingPath;
      _activeRecordingPath = null;
      await AppAudioSession.ensurePlayback();
      return resolved;
    } catch (_) {
      _activeRecordingPath = null;
      await AppAudioSession.ensurePlayback();
      return null;
    }
  }

  @override
  Future<void> cancelVoiceRecording() async {
    final rec = _recorder;
    final pathToClean = _activeRecordingPath;
    _activeRecordingPath = null;
    if (!_enabled || kIsWeb || rec == null) return;
    try {
      await rec.cancel();
    } catch (_) {}
    await deleteLocalFile(pathToClean);
    await AppAudioSession.ensurePlayback();
  }

  @override
  Future<bool> playAudioFile(
    String path, {
    required void Function(double progress) onProgress,
    required void Function() onComplete,
  }) async {
    final resolved = LocalMediaPath.resolve(path);
    if (!_enabled || kIsWeb || resolved == null) return false;
    final file = File(resolved);
    if (!await file.exists()) return false;

    try {
      await stopAudioPlayback();
      // Tras grabar, `record` deja la sesión en modo micrófono (auricular).
      await AppAudioSession.ensurePlayback();
      _player ??= AudioPlayer();
      _currentAudioDuration = Duration.zero;

      _durationSub = _player!.onDurationChanged.listen((d) {
        _currentAudioDuration = d;
      });
      _positionSub = _player!.onPositionChanged.listen((pos) {
        final totalMs = _currentAudioDuration.inMilliseconds;
        if (totalMs > 0) {
          onProgress((pos.inMilliseconds / totalMs).clamp(0.0, 1.0));
        }
      });
      _completeSub = _player!.onPlayerComplete.listen((_) {
        onProgress(1.0);
        onComplete();
      });

      await _player!.play(DeviceFileSource(path));
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stopAudioPlayback() async {
    await _durationSub?.cancel();
    await _positionSub?.cancel();
    await _completeSub?.cancel();
    _durationSub = null;
    _positionSub = null;
    _completeSub = null;
    if (_player != null) {
      try {
        await _player!.stop();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    unawaited(_durationSub?.cancel());
    unawaited(_positionSub?.cancel());
    unawaited(_completeSub?.cancel());
    unawaited(_recorder?.dispose());
    unawaited(_player?.dispose());
  }
}
