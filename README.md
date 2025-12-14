# Machinery Management App

A Flutter offline-first application for managing heavy machinery and daily operation statistics with advanced camera features.

## Features

- ✅ **Machinery Management**: Add, edit, view, and delete machinery records
- ✅ **Daily Statistics**: Track daily operating hours and notes
- ✅ **Advanced Search & Filters**: Search with multiple filters (by machine, date, date range)
- ✅ **Multi-Image Support**: Attach multiple images to machines and statistics
- ✅ **Professional Camera**: Full-featured camera with multiple modes (Photo, Video, Portrait, Night, Panorama, Pro)
- ✅ **Camera Controls**: Flash modes, zoom, focus, resolution settings, and camera switching
- ✅ **WhatsApp Sharing**: Share messages and images directly via WhatsApp
- ✅ **Auto Calculations**: Automatic day name calculation (in Arabic) and operational status
- ✅ **Local Database**: SQLite with seed data (8 machines & 15-30 stats per machine)
- ✅ **Arabic Interface**: Full Arabic language support with RTL layout

## Requirements

- Flutter SDK (3.0.0 or newer)
- Android Studio / VS Code with Flutter extensions
- Android or iOS device or emulator

## Installation & Setup

### 1. Install Flutter

If Flutter is not installed, follow the official guide:
- https://docs.flutter.dev/get-started/install

Verify installation:
```bash
flutter doctor
```

### 2. Install Dependencies

```bash
cd flutter
flutter pub get
```

### 3. Run the App

#### On emulator/connected device:
```bash
flutter run
```

#### Build Android APK:
```bash
flutter build apk --release
```
APK file will be at: `build/app/outputs/flutter-apk/app-release.apk`

#### Build iOS App:
```bash
flutter build ios --release
```

## App Permissions

### Android
The app requires the following permissions (automatically added):
- **Camera**: For capturing machinery photos with professional controls
- **Storage**: For saving images locally
- **Internet**: For WhatsApp sharing (not required for core functionality)

### iOS
The app will request permissions when needed.

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── config/                            # Configuration
│   └── app_theme.dart                 # Theme configuration
├── models/                            # Data models
│   ├── machine.dart                   # Machine model
│   └── daily_stat.dart                # Daily statistics model
├── database/                          # Database layer
│   ├── database_helper.dart           # SQLite helper
│   └── database_seeder.dart           # Seed data generator
├── providers/                         # State management (Provider)
│   ├── machines_provider.dart         # Machines data provider
│   └── daily_stats_provider.dart      # Statistics data provider
└── screens/                           # App screens
    ├── home_screen.dart               # Home screen
    ├── machines_screen.dart           # Machines list
    ├── machine_form_screen.dart       # Add/Edit machine form
    ├── machine_detail_screen.dart     # Machine details
    ├── daily_stats_screen.dart        # Statistics list
    ├── daily_stat_form_screen.dart    # Add/Edit statistics form
    ├── daily_stat_detail_screen.dart  # Statistics details
    └── camera_screen.dart             # Professional camera screen
```

## Database Schema

### Machines Table
- `id`: Unique identifier
- `name`: Machine name
- `number`: Machine number/code
- `serial_number`: Serial number
- `company`: Company name (optional)
- `image_path`: Image file path (optional)
- `created_at`, `updated_at`: Timestamps

### Daily Stats Table
- `id`: Unique identifier
- `machine_id`: Machine foreign key
- `date`: Date of operation
- `day`: Day name in Arabic
- `operating_hours`: Operating hours (0-8)
- `is_operational`: Operational status (auto-calculated)
- `company`: Company name (optional)
- `notes`: Additional notes (optional)
- `message`: Message for sharing (optional)
- `images_json`: Images stored as JSON array
- `location`: Location (optional)
- `created_at`, `updated_at`: Timestamps

## Seed Data

On first launch, the app creates:
- **8 Machines** (Excavator, Loader, Bulldozer, Crane, Concrete Mixer, Dump Truck, Air Compressor, Generator)
- **15-30 Statistics** per machine with randomized data

## Usage Guide

### Adding a New Machine
1. Open "Machines" tab
2. Tap "Add Machine" button
3. Fill in required information
4. Add an image using camera or gallery (optional)
5. Save

### Adding Daily Statistics
1. Open "Statistics" tab
2. Tap "Add Statistics" button
3. Select a machine
4. Choose a date (day name calculated automatically)
5. Enter operating hours
6. Add notes and message
7. Attach images using advanced camera (optional)
8. Save

### Camera Features
When adding images, select "Camera with Full Controls" to access:
- **6 Camera Modes**: Photo, Video, Portrait, Night, Panorama, Pro
- **Flash Controls**: Off, Auto, On, Torch
- **Zoom**: Pinch to zoom (1x-8x)
- **Focus**: Tap to focus and adjust exposure
- **Resolution**: Choose from Low to Max quality
- **Camera Switch**: Toggle between front/rear cameras

### Sharing via WhatsApp
1. Open statistics details
2. Tap the share icon
3. Select WhatsApp from the options
4. Message and images will be sent

## Dependencies

- `sqflite`: ^2.3.0 - SQLite database
- `path_provider`: ^2.1.1 - Access to app directories
- `image_picker`: ^1.0.4 - Pick images from gallery
- `camera`: ^0.10.5+5 - Professional camera controls
- `intl`: 0.20.2 - Internationalization and date formatting
- `provider`: ^6.1.1 - State management
- `share_plus`: ^7.2.1 - Share files and text
- `flutter_launcher_icons`: ^0.13.1 - Custom app icon generation

## Notes

- The app works completely offline
- No authentication system
- All data is stored locally on your device
- Images are saved in `app_documents/machines` and `app_documents/daily_stats` directories
- Camera modes apply different settings automatically for optimal results

## Troubleshooting

### "MissingPluginException" Error
```bash
flutter clean
flutter pub get
flutter run
```

### Images Not Displaying
Ensure the app has storage permissions granted.

### Camera Not Working
- Check camera permissions are granted
- Try restarting the app
- Some camera features may not be supported on all devices

### Database Error
Uninstall and reinstall the app to recreate the database.

## Technical Details

### Camera Modes Explained
- **Photo**: Standard photography with all manual controls
- **Video**: Video recording mode (tap to start/stop)
- **Portrait**: Optimized for close-up shots with auto-focus
- **Night**: Enhanced low-light capture with locked focus
- **Panorama**: Wide-angle scene capture
- **Pro**: Full manual control over all camera parameters

### State Management
Uses Provider pattern for efficient state management and reactive UI updates.

### Image Storage
Images are compressed to 85% quality and resized to max 1920x1920 pixels for optimal storage.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available for personal and commercial use.

## Developer

Developed with GitHub Copilot
