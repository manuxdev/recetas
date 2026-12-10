import 'package:recetas/domain/model/device/models.dart';

/// Contrato de fuente de datos para cámara/galería (C13) y micrófono/audio (C12).
abstract class MediaDt {
  /// Fija la carpeta Documents vigente para reubicar rutas guardadas.
  Future<void> init();

  Future<PhotoCaptureResult> capturePhoto(PhotoCaptureSource source);

  Future<void> deleteLocalFile(String? path);

  Future<VoiceRecordStartStatus> startVoiceRecording();

  Future<int?> sampleRecordingAmplitude();

  Future<String?> stopVoiceRecording();

  Future<void> cancelVoiceRecording();

  Future<bool> playAudioFile(
    String path, {
    required void Function(double progress) onProgress,
    required void Function() onComplete,
  });

  Future<void> stopAudioPlayback();

  void dispose();
}
