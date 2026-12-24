# Colombo Prayer Reminder

A small Windows system-tray app for Colombo prayer times. It shows the next prayer countdown, sends reminders, and lets you browse the timetable.

## Requirements

- Windows 10 or 11
- Windows PowerShell 5.1
- Windows Script Host enabled (used by the quiet launcher)

## Run

Keep these three files together:

- `prayer-reminder.ps1` — application
- `prayer-reminder.vbs` — launches the app without a console window
- `prayer-reminder.bat` — optional convenience launcher

Double-click **`prayer-reminder.vbs`**. The app appears in the notification area (the ^ arrow by the clock). Left-click its tray icon to open the dashboard; right-click for tray options.

The app adds a shortcut to the current Windows user's Startup folder by default. Turn **Start with Windows** off in the tray menu to remove it.

## Features

- Live next-prayer countdown and interval progress
- Colombo Zone 01 prayer schedule
- Previous/next day navigation and a 30-day planner
- Shafi or Hanafi Asr
- Reminders at prayer time, or 5, 10, or 15 minutes before
- Optional sound
- Automatic timetable refresh, with the last accepted timetable kept if an update fails

## Timetable and updates

The app contains a built-in fallback timetable and uses the ACJU Colombo Zone 01 JSON mirror already configured in the application for updates:

`https://raw.githubusercontent.com/jezeelihlas/Thazkirah/main/data/acju-prayer-times.json`

The app downloads timetable data only; it does not execute downloaded content. Updates must pass the app's completeness and plausibility checks before replacing the cache. Since the URL is a GitHub-hosted mirror rather than a direct ACJU endpoint, verify prayer times with a trusted local source if accuracy is critical.

## Settings and local files

Settings and cached timetable data are stored under:

`%LOCALAPPDATA%\PrayerReminder`

They are created locally when the app runs and should not be committed to this repository.

## Development check

The GitHub Actions workflow parses `prayer-reminder.ps1` on Windows to catch PowerShell syntax errors. The desktop UI and notifications still need manual testing on Windows.

## License

No license is included. Before publishing this repository publicly, choose a license for your code and confirm the timetable mirror's terms allow redistribution.
