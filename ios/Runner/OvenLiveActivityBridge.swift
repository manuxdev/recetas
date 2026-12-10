import ActivityKit
import Flutter
import Foundation

/// Canal `recetas/live_activity`: inicia, actualiza y cierra la Live Activity
/// del horno sin App Group (funciona con cuenta gratuita de Apple).
enum OvenLiveActivityBridge {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "recetas/live_activity",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      guard #available(iOS 16.2, *) else {
        result(false)
        return
      }
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "show":
        show(args: args, result: result)
      case "end":
        let key = args["key"] as? String
        Task { @MainActor in
          await end(matching: key)
          result(nil)
        }
      case "endAll":
        Task { @MainActor in
          await end(matching: nil)
          result(nil)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  @available(iOS 16.2, *)
  private static func show(args: [String: Any], result: @escaping FlutterResult) {
    guard
      ActivityAuthorizationInfo().areActivitiesEnabled,
      let key = args["key"] as? String,
      let startedAt = args["startedAt"] as? Double,
      let endsAt = args["endsAt"] as? Double
    else {
      result(false)
      return
    }

    let end = Date(timeIntervalSince1970: endsAt)
    // ProgressView(timerInterval:) exige inicio <= fin.
    let start = min(Date(timeIntervalSince1970: startedAt), end)
    let state = OvenActivityAttributes.ContentState(
      title: args["title"] as? String ?? "",
      subtitle: args["subtitle"] as? String ?? "",
      startedAt: start,
      endsAt: end,
      doneLabel: args["doneLabel"] as? String ?? ""
    )
    // Al vencer, iOS marca la actividad como «stale» y la vista muestra «¡Listo!».
    let content = ActivityContent(state: state, staleDate: end)

    Task { @MainActor in
      let activities = Activity<OvenActivityAttributes>.activities
      if let current = activities.first(where: { $0.attributes.batchKey == key }) {
        await current.update(content)
        result(true)
        return
      }
      // Un solo horno a la vez: cierra las de otras tandas.
      for other in activities {
        await other.end(nil, dismissalPolicy: .immediate)
      }
      do {
        _ = try Activity.request(
          attributes: OvenActivityAttributes(batchKey: key),
          content: content,
          pushType: nil
        )
        result(true)
      } catch {
        result(false)
      }
    }
  }

  @available(iOS 16.2, *)
  @MainActor
  private static func end(matching key: String?) async {
    for activity in Activity<OvenActivityAttributes>.activities
    where key == nil || activity.attributes.batchKey == key {
      await activity.end(nil, dismissalPolicy: .immediate)
    }
  }
}
