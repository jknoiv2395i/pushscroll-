# Development Guide

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.16+
- Dart SDK 3.2+
- Android Studio / VS Code with Flutter extensions
- Git

### Setup
1. Clone the repository
2. Run `flutter pub get`
3. Setup Firebase (see Firebase Setup section)
4. Run `flutter run`

## 🔥 Firebase Setup

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named "pushscroll-app"
3. Enable Analytics and Authentication

### 2. Add Android App
1. Click "Add app" → Android
2. Package name: `com.pushscroll.app`
3. Download `google-services.json`
4. Place it in `android/app/`

### 3. Add iOS App
1. Click "Add app" → iOS
2. Bundle ID: `com.pushscroll.app`
3. Download `GoogleService-Info.plist`
4. Add to Xcode project

### 4. Update Firebase Options
Replace placeholder values in `firebase_options.dart` with your actual Firebase configuration.

## 🏗️ Project Structure

### Core Architecture
- **MVVM Pattern**: Model-View-ViewModel architecture
- **Provider State Management**: Reactive state management
- **Repository Pattern**: Data access abstraction
- **Dependency Injection**: Service locator pattern

### Key Directories
```
lib/
├── core/           # App-wide constants, themes, utilities
├── data/           # Data layer (models, repositories, services)
├── domain/         # Business logic (entities, use cases)
└── presentation/   # UI layer (screens, widgets, providers)
```

## 🎨 UI Development

### Theme System
- Centralized theme in `lib/core/theme/app_theme.dart`
- Consistent color palette and typography
- Responsive design principles
- Dark theme optimized

### Widget Guidelines
- Use existing theme constants
- Follow Material Design 3 principles
- Implement proper accessibility
- Add loading states and error handling

### Animation Guidelines
- Use `flutter_animate` for consistent animations
- Follow timing guidelines (200ms, 300ms, 500ms)
- Implement smooth page transitions
- Add micro-interactions for better UX

## 📱 Feature Development

### Adding New Screens
1. Create screen in appropriate directory
2. Add to navigation routes
3. Implement proper state management
4. Add loading and error states
5. Write widget tests

### Adding New Providers
1. Extend `ChangeNotifier`
2. Implement proper error handling
3. Add loading states
4. Write unit tests
5. Document public methods

### Adding New Models
1. Use `json_annotation` for serialization
2. Implement `copyWith` methods
3. Add validation logic
4. Write unit tests
5. Update documentation

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

### Integration Tests
```bash
flutter test integration_test/
```

### Test Coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## 🔧 Development Tools

### Code Generation
```bash
# Generate JSON serialization
flutter packages pub run build_runner build

# Watch for changes
flutter packages pub run build_runner watch
```

### Linting
```bash
# Check for issues
flutter analyze

# Fix auto-fixable issues
dart fix --apply
```

### Formatting
```bash
# Format code
dart format .
```

## 📦 Dependencies

### Adding Dependencies
1. Add to `pubspec.yaml`
2. Run `flutter pub get`
3. Update documentation
4. Test thoroughly

### Dependency Categories
- **UI/Animation**: flutter_animate, lottie, shimmer
- **Camera/ML**: camera, google_ml_kit, tflite_flutter
- **Permissions**: permission_handler, app_usage
- **Storage**: shared_preferences, sqflite, hive
- **State**: provider, riverpod
- **Firebase**: firebase_core, firebase_analytics, firebase_auth
- **Utilities**: intl, url_launcher, connectivity_plus

## 🚀 Build & Deployment

### Android Build
```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

### iOS Build
```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release
```

### Build Configuration
- Update version in `pubspec.yaml`
- Configure signing certificates
- Set up CI/CD pipeline
- Test on multiple devices

## 🐛 Debugging

### Common Issues
1. **Build errors**: Check Flutter and Dart versions
2. **Firebase issues**: Verify configuration files
3. **Permission errors**: Check Android/iOS permissions
4. **Camera issues**: Test on physical device

### Debug Tools
- Flutter Inspector
- Dart DevTools
- Firebase Console
- Android Studio Profiler

## 📚 Resources

### Documentation
- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Google ML Kit](https://developers.google.com/ml-kit)
- [Provider Package](https://pub.dev/packages/provider)

### Design Resources
- [Material Design 3](https://m3.material.io/)
- [Flutter Widget Catalog](https://docs.flutter.dev/development/ui/widgets)
- [Cupertino Widgets](https://docs.flutter.dev/development/ui/widgets/cupertino)

## 🤝 Contributing

### Code Style
- Follow Dart/Flutter conventions
- Use meaningful variable names
- Add comments for complex logic
- Keep functions small and focused

### Git Workflow
1. Create feature branch from `main`
2. Make small, focused commits
3. Write descriptive commit messages
4. Test thoroughly before PR
5. Request code review

### Pull Request Process
1. Ensure all tests pass
2. Update documentation
3. Add screenshots for UI changes
4. Describe changes clearly
5. Link related issues

## 📞 Support

### Getting Help
- Check existing issues on GitHub
- Review documentation
- Ask in team chat
- Create detailed issue reports

### Issue Reporting
- Use issue templates
- Provide reproduction steps
- Include device information
- Add relevant logs/screenshots
