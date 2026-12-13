# Orbit Shift

Orbit Shift is a responsive memory matching game built with Flutter. Match pairs of colorful symbols, track your moves, and complete the board across four difficulty levels.

## Features

- Four difficulty levels: Easy, Medium, Hard, and Very Hard
- 12, 24, 36, or 48-card boards
- Move counter and restart controls
- Responsive layouts for phones, tablets, and desktop
- Animated card reveals and mismatched-card resets
- Win dialog with a play-again option
- Dark, retro-inspired interface

## Screens

- **Welcome screen:** select a difficulty and start a run
- **Game screen:** reveal cards, find matching pairs, and clear the sector
- **Difficulty menu:** return to the welcome screen and choose a new level
- **Completion dialog:** view the total move count and restart


### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Dart SDK included with Flutter
- A platform toolchain for the device you want to run:
  - Android Studio and an Android device/emulator
  - Visual Studio with Desktop development for Windows C++
  - A supported Linux desktop toolchain
  - Chrome for the web version

## Difficulty Levels

| Level | Cards | Pairs | Board |
| --- | ---: | ---: | --- |
| Easy | 12 | 6 | 4 columns |
| Medium | 24 | 12 | 4 columns |
| Hard | 36 | 18 | 6 columns |
| Very Hard | 48 | 24 | 6 columns |

## How to Play

1. Choose a difficulty level.
2. Select **Start game**.
3. Tap a card to reveal its symbol.
4. Tap a second card to find its matching pair.
5. Matching cards remain face up.
6. Non-matching cards turn face down after a short delay.
7. Match every pair to complete the run.

## Project Structure

```text
lib/
  main.dart       Application, game state, UI, and animations
test/
  widget_test.dart  Widget tests
assets/
  app_icon.jpg    Application icon asset
pubspec.yaml      Flutter dependencies and project metadata
```

## Main Dependencies

- `material_ui` for Material UI components
- `flutter_lints` for recommended lint rules
- `livekit_client` and its web dependencies
