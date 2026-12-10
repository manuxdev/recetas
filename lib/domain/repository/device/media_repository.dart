import 'package:recetas/domain/model/device/models.dart';

/// Contrato de dominio para captura de fotos (C13) y notas de voz (C12).
abstract class MediaRepository {
  /// Prepara la resolución de rutas locales guardadas (llamar al iniciar).
  Future<void> init();

  /// Abre cámara o galería y guarda una copia persistente en el almacenamiento local.
  Future<PhotoCaptureResult> capturePhoto(PhotoCaptureSource source);

  /// Elimina un archivo local de foto o nota de voz si existe.
  Future<void> deleteLocalFile(String? path);

  /// Inicia grabación real con micrófono en un archivo local `.m4a`.
  Future<VoiceRecordStartStatus> startVoiceRecording();

  /// Lee el nivel de amplitud actual del micrófono convertido a altura de barra (6..30).
  /// Devuelve `null` si no hay grabación nativa activa.
  Future<int?> sampleRecordingAmplitude();

  /// Detiene la grabación activa y devuelve la ruta local del archivo `.m4a`.
  Future<String?> stopVoiceRecording();

  /// Cancela y descarta la grabación activa sin conservar archivo.
  Future<void> cancelVoiceRecording();

  /// Reproduce un archivo local de audio reportando progreso [0..1] y finalización.
  /// Devuelve `true` si el reproductor nativo pudo reproducir el archivo.
  Future<bool> playAudioFile(
    String path, {
    required void Function(double progress) onProgress,
    required void Function() onComplete,
  });

  /// Detiene cualquier reproducción de audio en curso.
  Future<void> stopAudioPlayback();

  void dispose();
}
