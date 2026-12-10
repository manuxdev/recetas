import ActivityKit
import SwiftUI
import WidgetKit

/// Colores de «Papel de panadería» (mismos valores que AppPalette en Flutter).
private enum OvenPalette {
  static let crust = Color(red: 0x24 / 255, green: 0x16 / 255, blue: 0x0D / 255)
  static let paper = Color(red: 0xFF / 255, green: 0xF4 / 255, blue: 0xD6 / 255)
  static let butter = Color(red: 0xF5 / 255, green: 0xC3 / 255, blue: 0x3B / 255)
  static let track = Color(red: 0x4A / 255, green: 0x3A / 255, blue: 0x2E / 255)
}

struct OvenLiveActivityWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: OvenActivityAttributes.self) { context in
      OvenLockScreenView(state: context.state, isDone: context.isStale)
        .activityBackgroundTint(OvenPalette.crust)
        .activitySystemActionForegroundColor(OvenPalette.paper)
    } dynamicIsland: { context in
      let state = context.state
      let isDone = context.isStale
      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: "flame.fill")
            .font(.title2)
            .foregroundStyle(OvenPalette.butter)
            .padding(.leading, 4)
        }
        DynamicIslandExpandedRegion(.trailing) {
          OvenTimeText(state: state, isDone: isDone)
            .font(.title2.weight(.heavy))
            .foregroundStyle(OvenPalette.butter)
            .padding(.trailing, 4)
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(alignment: .leading, spacing: 6) {
            Text(isDone ? state.doneLabel : state.title)
              .font(.headline)
              .foregroundStyle(OvenPalette.paper)
              .lineLimit(1)
            OvenProgressBar(state: state, isDone: isDone)
          }
        }
      } compactLeading: {
        Image(systemName: "flame.fill")
          .foregroundStyle(OvenPalette.butter)
      } compactTrailing: {
        OvenTimeText(state: state, isDone: isDone)
          .font(.caption.weight(.bold))
          .foregroundStyle(OvenPalette.butter)
          .frame(maxWidth: 52)
      } minimal: {
        Image(systemName: isDone ? "checkmark" : "flame.fill")
          .foregroundStyle(OvenPalette.butter)
      }
      .keylineTint(OvenPalette.butter)
    }
  }
}

private struct OvenLockScreenView: View {
  let state: OvenActivityAttributes.ContentState
  let isDone: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(alignment: .firstTextBaseline) {
        Image(systemName: "flame.fill")
          .foregroundStyle(OvenPalette.butter)
        Text(isDone ? state.doneLabel : state.title)
          .font(.headline)
          .foregroundStyle(OvenPalette.paper)
          .lineLimit(1)
        Spacer(minLength: 8)
        OvenTimeText(state: state, isDone: isDone)
          .font(.title.weight(.heavy))
          .foregroundStyle(OvenPalette.butter)
      }
      if !isDone {
        Text(state.subtitle)
          .font(.subheadline)
          .foregroundStyle(OvenPalette.paper.opacity(0.8))
          .lineLimit(1)
      }
      OvenProgressBar(state: state, isDone: isDone)
    }
    .padding(16)
  }
}

/// Cuenta regresiva que el sistema anima solo, aunque la app esté cerrada.
private struct OvenTimeText: View {
  let state: OvenActivityAttributes.ContentState
  let isDone: Bool

  var body: some View {
    if isDone {
      Image(systemName: "checkmark.circle.fill")
    } else {
      Text(timerInterval: state.startedAt...state.endsAt, countsDown: true)
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
    }
  }
}

private struct OvenProgressBar: View {
  let state: OvenActivityAttributes.ContentState
  let isDone: Bool

  var body: some View {
    if isDone {
      ProgressView(value: 1)
        .tint(OvenPalette.butter)
    } else {
      // Avanza con el tiempo que pasó; el sistema lo actualiza solo.
      ProgressView(
        timerInterval: state.startedAt...state.endsAt,
        countsDown: false,
        label: { EmptyView() },
        currentValueLabel: { EmptyView() }
      )
      .tint(OvenPalette.butter)
      .background(OvenPalette.track.opacity(0.4))
    }
  }
}
