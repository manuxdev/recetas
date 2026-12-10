import AVFoundation
import Flutter
import Foundation

/// Restablece AVAudioSession tras cámara / micrófono.
/// `playAndRecord` sin permiso de mic deja los sonidos mudos en iOS.
enum AudioSessionBridge {
  static let channelName = "recetas/audio_session"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      do {
        switch call.method {
        case "preparePlayback":
          try preparePlayback()
          result(nil)
        case "prepareRecording":
          try prepareRecording()
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      } catch {
        result(
          FlutterError(
            code: "audio_session",
            message: error.localizedDescription,
            details: nil
          )
        )
      }
    }
  }

  /// Categoría `.playback`: sale por parlante y NO pide micrófono.
  static func preparePlayback() throws {
    let session = AVAudioSession.sharedInstance()
    // Suelta el modo que dejó la cámara (record / playAndRecord).
    try? session.setActive(false, options: [.notifyOthersOnDeactivation])
    try session.setCategory(
      .playback,
      mode: .default,
      options: [.mixWithOthers]
    )
    try session.setActive(true, options: [])
  }

  /// Categoría para grabar notas de voz (sí necesita micrófono).
  static func prepareRecording() throws {
    let session = AVAudioSession.sharedInstance()
    try? session.setActive(false, options: [.notifyOthersOnDeactivation])
    try session.setCategory(
      .playAndRecord,
      mode: .default,
      options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers]
    )
    try session.setActive(true, options: [])
  }
}
