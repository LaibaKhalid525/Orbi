# Orbi - AI-Powered Virtual Assistant

![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

**Orbi (Orbiting Your Life)** is an intelligent virtual assistant desktop application with a realistic human avatar, designed to help users manage their daily tasks, engage in natural conversations, and provide a personalized interactive experience.

## 📱 30% Project Deliverable - FYP FA'25

This repository contains the **30% deliverable** for the Final Year Project (FYP), featuring a fully functional Flutter desktop application with authentication, task management, chat interface, and smooth animations.

---

## ✨ Features Implemented (30% Deliverable)

### 🔐 Authentication System
- **Login Page**: Email/password authentication with "Remember Me" and social login UI (Google, Facebook)
- **Signup Page**: User registration with password strength indicator and form validation
- **Forgot Password**: Email-based password recovery flow with success confirmation
- **Form Validation**: Real-time email format validation, password strength checking
- **Session Management**: Persistent login using SharedPreferences

### 🎨 Animated GUI
- **Splash Screen**: Animated logo with gradient background and fade effects
- **Onboarding**: 4 swipeable introduction screens with smooth page transitions
- **Page Transitions**: Fade + slide animations between screens (300ms ease-out)
- **Button Animations**: Scale on tap (0.95x) with ripple effects
- **Card Animations**: Elevation change on hover with smooth shadow transitions
- **Form Animations**: Input field focus animations with floating labels
- **Avatar Animation**: Breathing effect with pulsing glow (realistic human presence)
- **Loading States**: Shimmer skeleton loaders and circular progress indicators
- **Micro-interactions**: Smooth transitions throughout the app

### 📄 Pages & Components

#### 1. **Dashboard (Post-Login)**
- Welcome section with animated avatar
- Statistics cards showing total, completed, and pending tasks
- Quick action buttons for common tasks
- Recent tasks list with completion status
- Sidebar navigation with user profile
- Floating action button for quick chat access

#### 2. **Task Management**
- Create, read, update, and delete tasks
- Task categories (Personal, Work, Health, Learning, Other)
- Priority levels (Low, Medium, High) with color-coded badges
- Due date picker with calendar integration
- Filter tasks by status (All, Pending, Completed)
- Swipe-to-delete with undo action
- Task completion animations with strike-through effect
- Empty state illustrations

#### 3. **Chat Interface**
- Conversational UI with message bubbles
- Avatar display for assistant messages
- Typing indicator animation (3 bouncing dots)
- Mock AI responses based on user input
- Voice input button (UI placeholder)
- File attachment button (UI placeholder)
- Video/voice call buttons (UI placeholders)
- Auto-scroll to latest messages
- Timestamp formatting

#### 4. **Settings**
- User profile section with avatar
- Edit profile (name, email)
- **Dark/Light Mode Toggle** with smooth theme transition
- Orbi personality selection (Friendly, Professional, Casual, Enthusiastic)
- Notification preferences
- App version and about information
- Logout functionality

### 🎨 Design Specifications

#### Color Scheme
```dart
Primary: #6C5CE7 (Purple)
Secondary: #00B894 (Teal)
Background (Light): #F8F9FA
Background (Dark): #1E1E2E
Success: #00B894
Error: #D63031
Warning: #FDCB6E
Info: #74B9FF
```

#### Typography
- **Primary Font**: Poppins
- **Headings**: Bold, 24-32px
- **Body**: Regular, 14-16px
- **Captions**: Light, 12px

#### Avatar Design
- Circular shape with gradient background
- Breathing animation (subtle scale 1.0 → 1.05)
- Glowing effect with animated blur radius (10px → 20px)
- Purple/Teal accent colors matching brand

---

## 🚀 Getting Started

### Prerequisites
- **Flutter SDK**: 3.0 or higher
- **Dart SDK**: 3.0 or higher
- **IDE**: Visual Studio Code or Android Studio
- **Git**: For version control

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/orbi-fyp.git
cd orbi-fyp
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the application**

For **Windows**:
```bash
flutter run -d windows
```

For **macOS**:
```bash
flutter run -d macos
```

For **Linux**:
```bash
flutter run -d linux
```

4. **Build for production** (Optional)
```bash
# Windows
flutter build windows

# macOS
flutter build macos

# Linux
flutter build linux
```

---

## 📁 Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   ├── user_model.dart           # User data model
│   ├── task_model.dart           # Task data model
│   └── message_model.dart        # Chat message model
├── providers/
│   ├── auth_provider.dart        # Authentication state management
│   ├── theme_provider.dart       # Theme management (Light/Dark)
│   └── task_provider.dart        # Task management
├── screens/
│   ├── splash_screen.dart        # Animated splash screen
│   ├── onboarding/
│   │   └── onboarding_screen.dart # 4-page onboarding
│   ├── auth/
│   │   ├── login_screen.dart     # Login page
│   │   ├── signup_screen.dart    # Registration page
│   │   └── forgot_password_screen.dart
│   ├── dashboard/
│   │   └── dashboard_screen.dart # Main dashboard
│   ├── chat/
│   │   └── chat_screen.dart      # Chat interface
│   ├── tasks/
│   │   └── task_screen.dart      # Task management
│   └── settings/
│       └── settings_screen.dart  # Settings & profile
├── widgets/
│   ├── custom_button.dart        # Animated button widget
│   ├── custom_textfield.dart     # Custom input field
│   ├── custom_card.dart          # Hover-responsive card
│   └── avatar_widget.dart        # Breathing avatar widget
└── utils/
    ├── constants.dart            # App constants
    ├── colors.dart               # Color palette
    └── animations.dart           # Animation utilities
```

---

## 🛠️ Technologies Used

### Frontend Framework
- **Flutter**: Cross-platform UI framework
- **Dart**: Programming language

### State Management
- **Provider**: Lightweight state management solution

### Animations
- **animate_do**: Pre-built animation widgets
- **flutter_animate**: Advanced animation library
- **Lottie**: For future complex animations

### UI Components
- **Material Design 3**: Modern UI components
- **Google Fonts**: Poppins font family
- **Font Awesome**: Icon library

### Storage
- **SharedPreferences**: Local data persistence

### Backend (Placeholder - Future)
- **Firebase Auth**: User authentication
- **Cloud Firestore**: Database (configured, not fully integrated)
- **OpenAI GPT API**: Conversational AI (mock responses for now)

---

## 🎯 Future Enhancements (Remaining 70%)

### Modules to be Implemented

#### 1. **Voice Interaction Module** (Alisha Hassan)
- Speech-to-text (STT) integration
- Text-to-speech (TTS) with natural voice
- Voice command processing
- Hands-free interaction

#### 2. **Realistic Avatar Module** (Alisha Hassan)
- Lottie/3D avatar with facial expressions
- Lip-sync animation during speech
- Emotion-based reactions (happy, thinking, concerned)
- Blinking and idle animations

#### 3. **Personality Engine** (Alisha Hassan)
- Dynamic personality adaptation
- Mood detection from user input
- Context-aware responses
- Tone variation (formal, casual, enthusiastic)

#### 4. **Full ChatGPT Integration** (Laiba Khalid)
- OpenAI API connection
- Context-aware conversations
- Multi-turn dialogue support
- Natural language understanding

#### 5. **Firebase Backend** (Laiba Khalid)
- Real-time authentication
- Cloud-based task synchronization
- User data storage
- Multi-device support

#### 6. **Memory Module** (Laiba Khalid)
- User preference learning
- Conversation history
- Habit tracking
- Smart suggestions based on past interactions

---

## 📊 Demo Credentials

For testing purposes, you can use any email/password combination. The app currently uses mock authentication.

**Example**:
- Email: `demo@orbi.com`
- Password: `password123`

> **Note**: First-time users should sign up, then log in with the same credentials.

---

## 🎥 Screenshots

### Splash Screen
<img src="screenshots/splash.png" width="400" alt="Splash Screen">

### Onboarding
<img src="screenshots/onboarding.png" width="400" alt="Onboarding">

### Login
<img src="screenshots/login.png" width="400" alt="Login Screen">

### Dashboard
<img src="screenshots/dashboard.png" width="400" alt="Dashboard">

### Chat Interface
<img src="screenshots/chat.png" width="400" alt="Chat">

### Task Management
<img src="screenshots/tasks.png" width="400" alt="Tasks">

### Settings (Dark Mode)
<img src="screenshots/settings_dark.png" width="400" alt="Settings Dark">

---

## 👥 Team Members

| Name | Registration | Role |
|------|--------------|------|
| **Laiba Khalid** | CIIT/FA22-BSE-052/WAH | Backend Development, Chat Module, Voice Interaction, Task Management, Firebase Integration |
| **Alisha Hassan** | CIIT/FA22-BSE-062/WAH | Frontend Development, Avatar Module, Personality Engine, UI/UX Design |

**Supervisor**: Sir Hassan Sardar

---

## 📝 License

This project is developed as part of the Final Year Project (FYP) at COMSATS Institute of Information Technology, Wah Campus.

---

## 🙏 Acknowledgments

- **Flutter Team**: For the amazing cross-platform framework
- **Provider Package**: For simple state management
- **Animate Do**: For beautiful pre-built animations
- **Google Fonts**: For the Poppins font family
- **Font Awesome**: For the icon library
- **OpenAI**: For GPT API (future integration)

---

## 📧 Contact

For questions or feedback regarding this project:

- **Laiba Khalid**: [Email](mailto:laibakhalid@example.com)
- **Alisha Hassan**: [Email](mailto:alishahassan@example.com)

---

## 🔄 Version History

### v1.0.0 (30% Deliverable) - Current
- ✅ Complete authentication system
- ✅ Onboarding flow with animations
- ✅ Dashboard with avatar widget
- ✅ Task management (CRUD operations)
- ✅ Chat interface (mock AI)
- ✅ Settings with theme toggle
- ✅ Dark/Light mode support
- ✅ Responsive design for desktop
- ✅ Smooth animations throughout

### Upcoming (70% Deliverable)
- 🔄 Voice interaction (STT/TTS)
- 🔄 Realistic avatar with expressions
- 🔄 OpenAI GPT integration
- 🔄 Firebase backend
- 🔄 Memory module
- 🔄 Advanced personality engine

---

**Made with ❤️ using Flutter**
