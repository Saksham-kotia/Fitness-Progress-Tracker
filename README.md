# 🏋️ Ultimate Fitness Tracker

An enterprise-grade, offline-first fitness progress tracking application built with Flutter. This project was developed as part of an internship program.

### **Intern ID:** CITS6618

---
## 🚀 Overview

The **Fitness Progress Tracker** is a comprehensive tool designed for athletes, bodybuilders, and fitness enthusiasts to monitor every aspect of their health journey. It combines powerful workout logging, detailed progress analytics, and nutrition monitoring into a premium, high-performance mobile experience.

## ✨ Features

### 1. 🔐 Smart Onboarding
- **Animated Landing Page:** A premium entry screen with smooth visual effects.
- **Zero-Friction Login:** Instant setup using Name, Phone, and Age.
- **Session Persistence:** Remembers your profile for a seamless return.

### 2. 🏋️ Advanced Workout Management
- **Live Session Logging:** Track sets, reps, and weight in real-time.
- **Pro Exercise Library:** Access a database of ~100+ high-quality exercises.
- **Intelligent Search:** Instant filtering by muscle group, equipment, or name.
- **Category Grid:** Modern UI to browse exercises by body part (Chest, Back, Legs, etc.).
- **Detailed Instructions:** Pro-level guides including mechanics, force type, and difficulty.

### 3. 📊 Progress & Analytics
- **Body Metric Tracking:** Log weight and body fat percentage.
- **Interactive Charts:** Visualize your weight trends with dynamic line graphs.
- **Measurement History:** Keep a chronological record of your physical changes.

### 4. 🍎 Nutrition & Macros
- **Daily Meal Log:** Categorize intake into Breakfast, Lunch, Dinner, and Snacks.
- **Macro Breakdown:** Automatic calculation of Protein, Carbs, and Fats.
- **Calorie Summary:** Real-time dashboard showing total daily consumption.

### 5. 🗓️ History & Data
- **Workout Calendar:** Review detailed summaries of every past session.
- **Data Export:** Portable CSV export functionality for all workout data.

---

## 🛠️ Technology Stack

- **Framework:** Flutter (Latest Stable)
- **State Management:** Riverpod (Functional & Reactive)
- **Database:** Drift (SQLite) for high-performance relational data persistence.
- **Navigation:** GoRouter
- **Theming:** Material 3 Dark Theme with custom branding.
- **Utilities:** fl_chart, flutter_animate, shimmer, csv, path_provider.

---

## 📂 Project Structure

The app follows **Clean Architecture** with a feature-first modular approach:

- `lib/core/`: Database configurations, shared widgets, and app-wide themes.
- `lib/features/auth/`: User session and login logic.
- `lib/features/workout/`: Routine logging and the massive exercise library.
- `lib/features/progress/`: Analytics and body metric charting.
- `lib/features/nutrition/`: Meal and macro tracking.
- `lib/features/calendar/`: Historical workout data.
- `lib/features/settings/`: Profile management and data export.

---

## 🏗️ Getting Started

### Prerequisites
- Flutter SDK (>= 3.11.5)
- Dart SDK
- Android Studio / VS Code

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/fitness_tracker.git
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

---

## 👨‍💻 Intern Details
- **Project:** Fitness Progress Tracker
- **Intern ID:** CITS6618
- **Platform:** (Android)
- **Development Date:** July 2026
