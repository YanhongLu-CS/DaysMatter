# DaysMatter

A native macOS menu bar countdown app built with Swift and SwiftUI.

## Features

- Runs as a menu bar-only app.
- Shows the nearest event in the menu bar, such as `D-23`.
- Shows a dropdown panel with countdown and count-up events.
- Supports adding, editing, and deleting events.
- Adds daily plans and long-term plans with completion status, dates, and notes.
- Persists event data locally in `UserDefaults` as JSON.
- Uses a small MVVM structure:
  - `CountdownEvent`
  - `PlanItem`
  - `CountdownStore`
  - `MenuBarView`
  - `EventListView`
  - `EditEventView`
  - `PlanListView`
  - `EditPlanItemView`

## Build and Run in Xcode

1. Open `DaysMatter.xcodeproj` in Xcode.
2. Select the `DaysMatter` scheme.
3. Choose `My Mac` as the run destination.
4. Press `Command-R` to build and run.
5. Look for the `D-Day`, `D-23`, or `D+12` item in the macOS menu bar.

The app does not appear in the Dock because `LSUIElement` is set to `true` in `DaysMatter/Info.plist`.
