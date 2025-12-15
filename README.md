# 🍽️ MealMate

**Your Intelligent Diet & Health Companion**

MealMate is a comprehensive health management application that empowers users to take control of their dietary habits through intelligent tracking, AI-powered insights, and personalized recommendations.

---

## 📱 App Overview

### Vision
Help users effortlessly track their diet, stay hydrated, and receive AI-powered health insights to achieve their wellness goals.

### Key Features

| Feature | Description |
|---------|-------------|
| 📊 **Smart Dashboard** | Real-time view of calories, macros, and water intake |
| 📷 **AI Food Recognition** | Take a photo → Get instant calorie estimation |
| 🍳 **Recipe System** | Browse, search, and get AI-recommended recipes |
| 💧 **Water Tracking** | Track hydration with smart reminders |
| 📈 **Weekly Reports** | AI-generated insights and recommendations |
| ⏰ **Smart Reminders** | Customizable meal and water notifications |

---

## 🎯 Target Users

- Health-conscious individuals (18-55 years)
- People managing weight (loss/gain/maintenance)
- Fitness enthusiasts tracking macros
- Users with dietary restrictions
- Busy professionals seeking meal planning help

---

## 🏗️ Architecture

### Tech Stack
- **Frontend:** Flutter (Dart)
- **State Management:** Riverpod / BLoC
- **Local Database:** SQLite (Drift)
- **Backend:** Firebase / Custom REST API
- **AI Services:** TensorFlow Lite (on-device) + Cloud Vision API
- **Authentication:** Firebase Auth / JWT

### Project Structure
```
mealmate/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   └── routes.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── extensions/
│   ├── data/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── datasources/
│   │   └── services/
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── usecases/
│   └── presentation/
│       ├── screens/
│       │   ├── dashboard/
│       │   ├── recipes/
│       │   ├── food_logging/
│       │   ├── water_tracking/
│       │   ├── reports/
│       │   └── settings/
│       ├── widgets/
│       └── providers/
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
├── test/
└── docs/
```

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [01_PRD_Overview.md](docs/01_PRD_Overview.md) | Product Requirements Document |
| [02_Information_Architecture.md](docs/02_Information_Architecture.md) | App Structure & Navigation |
| [03_UML_Diagrams.md](docs/03_UML_Diagrams.md) | Class, Use Case, Sequence, Activity Diagrams |
| [04_Database_Design.md](docs/04_Database_Design.md) | Database Schema & Tables |
| [05_API_Design.md](docs/05_API_Design.md) | RESTful API Endpoints |
| [06_Wireframes.md](docs/06_Wireframes.md) | Screen Layouts & UI Descriptions |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.16+
- Dart 3.2+
- Android Studio / VS Code
- Firebase account (for backend services)

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/mealmate.git

# Navigate to project directory
cd mealmate

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Environment Setup

Create a `.env` file in the project root:
```
API_BASE_URL=https://api.mealmate.app/v1
FIREBASE_PROJECT_ID=your-project-id
AI_API_KEY=your-api-key
```

---

## 📊 Core Modules

### 1. Dashboard
The central hub displaying today's health metrics:
- Calorie progress ring
- Macronutrient breakdown (P/C/F)
- Water intake progress
- Today's meal timeline
- Streak counter

### 2. Recipes
Comprehensive recipe system:
- Browse by category
- Advanced search & filters
- AI-powered recommendations
- Nutritional information
- Save favorites

### 3. Food Logging
Multiple ways to log meals:
- 📷 AI photo recognition
- 📊 Barcode scanning
- 🔍 Database search
- ✏️ Manual entry

### 4. Water Tracking
Stay hydrated:
- Visual progress indicator
- Quick-add buttons
- Customizable reminders
- Daily/weekly statistics

### 5. Weekly Reports
AI-generated health insights:
- Calorie trends
- Nutrient analysis
- Personalized recommendations
- Goal progress tracking

### 6. Settings
Customization options:
- Profile management
- Health goals
- Dietary preferences
- Notification settings
- Data export

---

## 🎨 Design System

### Colors
```dart
// Primary Palette
primary: #4CAF50      // Green - Health & Growth
secondary: #2196F3    // Blue - Water & Trust
accent: #FF9800       // Orange - Energy & Calories

// Semantic Colors
success: #4CAF50
warning: #FFC107
error: #F44336
info: #2196F3
```

### Typography
```dart
// Font Family: Poppins
headline1: 32px, Bold
headline2: 24px, SemiBold
body1: 16px, Regular
body2: 14px, Regular
caption: 12px, Regular
```

---

## 📱 Screenshots

```
[Dashboard]    [Recipes]    [AI Camera]    [Reports]
    📊            🍳            📷            📈
```

---

## 🔐 Privacy & Security

- End-to-end encryption for sensitive data
- GDPR compliant data handling
- Local-first architecture (offline capable)
- Optional cloud sync
- Data export/delete options

---

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📞 Contact

- **Email:** support@mealmate.app
- **Website:** https://mealmate.app
- **Twitter:** @MealMateApp

---

<p align="center">
  Made with ❤️ for healthier lives
</p>

