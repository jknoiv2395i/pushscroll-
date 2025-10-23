# Pushscroll - Screen Time Gym

A gamified fitness app that converts phone addiction into healthy exercise habits by requiring users to perform physical exercises to unlock screen time.

## 🎯 Core Concept

**Tagline:** "One Exercise Rep = One Minute of App Access"

Pushscroll addresses phone addiction by implementing a unique time bank system where users must earn screen time through physical exercise. The app uses AI-powered exercise detection to count reps and automatically grants minutes of app access.

## ✨ Key Features

### 🏃‍♂️ Exercise Detection
- **AI-Powered**: Uses Google ML Kit + TensorFlow Lite for on-device processing
- **Supported Exercises**: Push-ups and Squats (expandable)
- **Real-time Feedback**: Form validation and rep counting
- **Privacy-First**: All processing happens on-device

### ⏰ Time Bank System
- **Earn Time**: 1 rep = 1 minute of screen time
- **Spend Time**: Use earned minutes on blocked apps
- **Balance Tracking**: Real-time balance updates
- **Transaction History**: Complete audit trail

### 🚫 App Blocking
- **Smart Blocking**: Blocks distracting apps when time runs out
- **Accessibility Service**: System-level app blocking on Android
- **Customizable**: Users select which apps to block
- **Instant Unlock**: Exercise to immediately unlock apps

### 📊 Analytics & Insights
- **Progress Tracking**: Daily, weekly, monthly statistics
- **Streak Monitoring**: Exercise streak tracking
- **Time Reduction**: Screen time reduction metrics
- **Achievement System**: Gamified milestones

## 🏗️ Technical Architecture

### Framework & Dependencies
- **Flutter 3.16+** with Dart 3.2+
- **State Management**: Provider pattern
- **Local Storage**: SharedPreferences + SQLite
- **Camera & ML**: Google ML Kit, TensorFlow Lite
- **Firebase**: Analytics, Authentication
- **In-App Purchases**: Subscription management

### Project Structure
```
lib/
├── core/
│   ├── constants/     # App constants and configuration
│   ├── theme/         # UI theme and styling
│   ├── utils/         # Utility functions
│   └── extensions/    # Dart extensions
├── data/
│   ├── models/        # Data models
│   ├── repositories/  # Data access layer
│   ├── services/      # Business logic services
│   └── sources/       # Data sources (local/remote)
├── domain/
│   ├── entities/      # Business entities
│   └── usecases/      # Business use cases
└── presentation/
    ├── screens/       # UI screens
    ├── widgets/       # Reusable widgets
    └── providers/     # State management
```

## 🎨 Design System

### Color Palette
- **Primary**: #0080FF (Blue)
- **Success**: #00FF94 (Green)
- **Warning**: #FF6B35 (Orange)
- **Background**: Dark gradient (#0A1628 to #1A2B4A)
- **Text**: White (#FFFFFF) with secondary gray (#8B9AA7)

### Typography
- **Font Family**: SF Pro (iOS) / Roboto (Android)
- **Hierarchy**: H1 (32px) → H4 (18px) → Body (16px) → Caption (14px)

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.16+
- Dart SDK 3.2+
- Android Studio / VS Code
- Firebase project setup

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd pushscroll_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup Firebase**
   - Create a Firebase project
   - Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Enable Analytics and Authentication

4. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Onboarding Flow

The app features a comprehensive 15-screen onboarding process:

1. **Subscription Intro** - Pricing plans and trial offer
2. **Journey Visualization** - Benefits and progress comparison
3. **Calculating Plan** - Personalized plan generation
4. **One-Time Offer** - Special discount promotion
5. **Authentication** - Google/Email signup
6. **Rating Request** - Social proof and testimonials
7. **Permissions Setup** - Required system permissions
8. **App Selection** - Choose apps to block
9. **Questionnaire** - Usage patterns and goals
10. **Reminder Setup** - Exercise reminder scheduling
11. **Exercise Introduction** - Tutorial on Push/Scroll concept
12. **Psychology Education** - Science behind habit replacement
13. **Exercise Selection** - Try first exercise

## 💰 Monetization

### Subscription Plans
- **7-Day Free Trial**: Full access to all features
- **Monthly**: ₹990/month
- **Yearly**: ₹2,900/year (₹241.66/month) - 70% savings

### Premium Features
- Unlimited app blocking
- AI exercise detection
- Advanced analytics
- Custom exercise routines
- No advertisements
- Priority support

## 🔒 Privacy & Security

- **On-Device Processing**: All exercise detection happens locally
- **No Video Uploads**: Camera data never leaves the device
- **GDPR Compliant**: Full data control and deletion rights
- **Encrypted Storage**: AES-256 encryption for local data
- **Transparent Policies**: Clear privacy policy and terms

## 🧪 Testing Strategy

### Test Coverage
- **Unit Tests**: Business logic and utilities
- **Widget Tests**: UI components and screens
- **Integration Tests**: Camera, ML, and app blocking
- **E2E Tests**: Complete user flows

### Manual Testing
- Device compatibility (Android 8.0+, iOS 14.0+)
- Camera performance in various conditions
- App blocking reliability
- Battery usage optimization

## 📈 Success Metrics

### Primary KPIs
- **User Retention**: >40% Day 1, >30% Day 7, >20% Day 30
- **Exercise Completion**: >70% of started exercises completed
- **Screen Time Reduction**: 2+ hours/day average reduction
- **Subscription Conversion**: >5% trial-to-paid conversion

### Secondary KPIs
- Exercise accuracy >90%
- App response time <2 seconds
- Crash-free rate >99%
- User rating >4.5 stars

## 🛣️ Roadmap

### Phase 1: MVP (4-6 weeks)
- ✅ Basic onboarding flow
- ✅ Core exercise detection (push-ups)
- ✅ Simple app blocking
- ✅ Time bank system
- ✅ Basic dashboard

### Phase 2: Enhancement (4-6 weeks)
- 🔄 Complete onboarding
- 🔄 Multiple exercise types
- 🔄 Advanced ML accuracy
- 🔄 Full analytics
- 🔄 iOS version

### Phase 3: Polish (2-4 weeks)
- ⏳ Performance optimization
- ⏳ UI/UX refinements
- ⏳ App Store launch
- ⏳ Marketing materials

### Future Features
- Additional exercises (planks, jumping jacks, burpees)
- Social features (challenges, leaderboards)
- Wearable integration (Apple Watch, Fitbit)
- Enterprise features (team plans, corporate wellness)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

- **Email**: support@pushscroll.app
- **Documentation**: [docs.pushscroll.app](https://docs.pushscroll.app)
- **Community**: [Discord Server](https://discord.gg/pushscroll)

## 🙏 Acknowledgments

- Google ML Kit team for pose detection capabilities
- Flutter team for the amazing framework
- Open source community for various packages used
- Beta testers and early users for valuable feedback

---

**Built with ❤️ for a healthier digital lifestyle**