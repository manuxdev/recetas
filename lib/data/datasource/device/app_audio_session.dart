import 'dart:developer' as developer;
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sesión de audio para reproducir sonidos y notas de voz.
///
/// Importante en iOS:
/// - La cámara (`image_picker`) deja AVAudioSession en un estado raro.
/// - Usar `playAndRecord` (ruta "speaker" de audioplayers) **exige micrófono**;
///   sin ese permiso los sonidos quedan mudos. Los UI sounds van en `.playback`.
abstract final class AppAudioSession {
  static const MethodChannel _channel = MethodChannel('recetas/audio_session');

  /// Solo `.playback` + mezclar: no pide micrófono y suena con el switch en silencio.
  static final AudioContext _playbackContext = AudioContextConfig(
    route: AudioContextConfigRoute.system,
    focus: AudioContextConfigFocus.mixWithOthers,
    respectSilence: false,
  ).build();

  static Future<void> ensurePlayback() async {
    if (!kIsWeb && Platform.isIOS) {
      try {
        await _channel.invokeMethod<void>('preparePlayback');
      } catch (e) {
        developer.log(
          'preparePlayback nativo falló: $e',
          name: 'AppAudioSession',
        );
      }
    }
    try {
      await AudioPlayer.global.setAudioContext(_playbackContext);
    } catch (e) {
      developer.log('Sesión audioplayers no aplicada: $e', name: 'AppAudioSession');
    }
  }

  /// Antes de grabar: `playAndRecord` + parlante (sí necesita permiso de mic).
  static Future<void> ensureRecording() async {
    if (!kIsWeb && Platform.isIOS) {
      try {
        await _channel.invokeMethod<void>('prepareRecording');
      } catch (e) {
        developer.log(
          'prepareRecording nativo falló: $e',
          name: 'AppAudioSession',
        );
      }
    }
  }
}
