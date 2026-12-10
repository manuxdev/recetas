import ActivityKit
import Foundation

/// Datos de la Live Activity del horno. Se compila en Runner y en la extensión:
/// ambos deben ver exactamente el mismo tipo.
@available(iOS 16.1, *)
struct OvenActivityAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var title: String
    var subtitle: String
    var startedAt: Date
    var endsAt: Date
    var doneLabel: String
  }

  /// Id de la tanda: una Live Activity por tanda en el horno.
  var batchKey: String
}
