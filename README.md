# MyTrax

MyTrax is a personal time-tracking app built with Flutter.

I made it to track focused sessions, keep daily consistency, and make progress feel visible.

![MyTrax Logo](assets/images/mytrax_logo.png)

## What It Does

- Create and run multiple tracking sessions
- See daily stats and overall trends
- Earn coins and unlock custom rewards
- Keep streaks for completed days
- Get session suggestions based on time of day
- Use local notifications and a home widget

## Screens

### Home
- Active sessions
- Suggested session to start quickly
- Progress and streak indicators

### Stats
- Daily view
- Overall view
- Charts for tracked time

### Treasure
- Spend coins on rewards
- See reward history
- Track usage limits for custom rewards

## Tech

- Flutter
- Dart
- GetX
- GetStorage
- flutter_local_notifications
- home_widget
- fl_chart
- confetti

## Project Structure

```text
lib/
	controllers/
	models/
	home_screen.dart
	nav_bar.dart
	stats_screen.dart
	treasure_screen.dart
	unlock_button.dart
```

## Getting Started

### Requirements

- Flutter SDK
- Android Studio or Xcode
- Emulator or real device

### Setup

```bash
flutter pub get
```

### Run

```bash
flutter run
```

### Build

```bash
flutter build apk
flutter build ios
```

## Notes

- Data is stored locally with GetStorage.
- Notification setup is in platform-specific files.
- Main app logic is in `lib/controllers/session_controller.dart`.

## Main Files

- `lib/main.dart`
- `lib/nav_bar.dart`
- `lib/controllers/session_controller.dart`
- `lib/models/`

## Future Ideas

- Cloud sync and cross-device continuity
- Goal templates and recurring plans
- Exportable stats reports
- More widget layouts and quick actions

## Contributing

PRs are welcome.

1. Fork the repository
2. Create a branch
3. Commit focused changes
4. Open a pull request

## License

No license file yet.
If you plan to reuse this project, add one first (for example, MIT).
