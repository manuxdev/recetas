import 'package:recetas/data/datasource/device/datasources.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/device/repositories.dart';

/// Implementación de [MediaRepository] que delega captura de fotos y audio en [MediaDt].
class MediaRepositoryImpl implements MediaRepository {
  MediaRepositoryImpl(this._datasource);

  final MediaDt _datasource;

  @override
  Future<void> init() => _datasource.init();

  @override
  Future<PhotoCaptureResult> capturePhoto(PhotoCaptureSource source) =>
      _datasource.capturePhoto(source);

  @override
  Future<void> deleteLocalFile(String? path) =>
      _datasource.deleteLocalFile(path);

  @override
  Future<VoiceRecordStartStatus> startVoiceRecording() =>
      _datasource.startVoiceRecording();

  @override
  Future<int?> sampleRecordingAmplitude() =>
      _datasource.sampleRecordingAmplitude();

  @override
  Future<String?> stopVoiceRecording() => _datasource.stopVoiceRecording();

  @override
  Future<void> cancelVoiceRecording() => _datasource.cancelVoiceRecording();

  @override
  Future<bool> playAudioFile(
    String path, {
    required void Function(double progress) onProgress,
    required void Function() onComplete,
  }) {
    return _datasource.playAudioFile(
      path,
      onProgress: onProgress,
      onComplete: onComplete,
    );
  }

  @override
  Future<void> stopAudioPlayback() => _datasource.stopAudioPlayback();

  @override
  void dispose() => _datasource.dispose();
}
