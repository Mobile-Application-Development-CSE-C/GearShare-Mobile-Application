# GearShare – MAD Lab Experiments

## Project Introduction

**GearShare** is a peer-to-peer tool rental and sharing mobile application built with **Flutter** and the **MERN Stack (MongoDB Atlas, Express.js, Node.js)**. It connects tool owners and borrowers within a local community, allowing users to browse available tools, book rentals, track returns, analyze tool catalogs in the background, locate nearby tools using GPS, and receive real-time alerts and reminders.

## Project Overview

This repository organizes the existing **GearShare** application into **7 independent Mobile Application Development (MAD) lab experiments**. Every experiment contains its own runnable `frontend/` Flutter project, `backend/` Node.js + Express + MongoDB REST API, and `images/` folder for output screenshots.

Key features preserved across the GearShare platform:
- Role-based Landing Page, Role Selection, Registration, and Login flow
- Responsive green-and-white Dashboard with search bar, categories, quick stats, tool grid, rentals, and recent activities
- MongoDB Atlas database CRUD integration for users, tools, bookings, and notifications
- Local notifications and scheduled booking, rental, and return reminders
- Background multi-threading with Dart Isolates and `compute()`
- Native GPS location tracking, reverse geocoding, radius filtering, and nearby tool discovery
- Firebase Cloud Messaging (FCM) and local message-based alert handling with tap navigation and notification history

## Official MAD Experiment Titles

- **EXP 1:** Implement an application with basic Login and Landing Page creation.
- **EXP 2:** Develop an application that uses Layout Managers and event listeners.
- **EXP 3:** Develop an application that makes use of databases.
- **EXP 4:** Develop an application that makes use of Notification Manager.
- **EXP 5:** Implement an application that uses multi-threading.
- **EXP 6:** Develop a native application that uses GPS location information.
- **EXP 7:** Implement an application that creates an alert upon receiving a message.

## Folder Structure

```text
GEARSHARE_MAD/
├── README.md
├── EXP 1/
│   ├── frontend/
│   │   ├── assets/
│   │   ├── lib/
│   │   ├── test/
│   │   ├── web/
│   │   ├── analysis_options.yaml
│   │   ├── pubspec.lock
│   │   └── pubspec.yaml
│   ├── backend/
│   │   ├── config/
│   │   ├── controllers/
│   │   ├── middleware/
│   │   ├── models/
│   │   ├── routes/
│   │   ├── .env.example
│   │   ├── package-lock.json
│   │   ├── package.json
│   │   └── server.js
│   └── images/
├── EXP 2/
│   ├── frontend/
│   ├── backend/
│   └── images/
├── EXP 3/
│   ├── frontend/
│   ├── backend/
│   └── images/
├── EXP 4/
│   ├── frontend/
│   ├── backend/
│   └── images/
├── EXP 5/
│   ├── frontend/
│   ├── backend/
│   └── images/
├── EXP 6/
│   ├── frontend/
│   ├── backend/
│   └── images/
└── EXP 7/
    ├── frontend/
    ├── backend/
    └── images/
```

## Technologies Used

### Frontend
- **Flutter** & **Dart** (SDK `>=3.0.0 <4.0.0`)
- `material_ui` (existing GearShare theme & Material 3 widgets)
- `http` (REST API communication)
- `intl` (date & currency formatting)
- `flutter_local_notifications` & `timezone` (local alerts and scheduled reminders)
- `geolocator` & `geocoding` (GPS location, distance calculation, reverse geocoding)
- `firebase_core` & `firebase_messaging` (FCM push notifications and background message handling)

### Backend
- **Node.js** & **Express.js**
- **MongoDB Atlas** with **Mongoose**
- `cors`, `dotenv`, `bcryptjs`, `nodemon`

## Installation Requirements

Before running any experiment, ensure the following tools are installed:
- **Flutter SDK** (`>=3.0.0`) with Dart
- **Node.js** (LTS recommended) and **npm**
- **MongoDB Atlas** account / connection URI (or local MongoDB)
- **Chrome** (for web testing) or **Android Studio / Physical Android Device** (for GPS & FCM testing)
- **Firebase Project** (optional, required only for live remote FCM push notifications in EXP 7)

## How to Run Backend

For any experiment (`EXP 1` to `EXP 7`):

```bash
cd "GEARSHARE_MAD/EXP X/backend"
npm install
```

Create a `.env` file using `.env.example`:

```env
PORT=5000
MONGODB_URI=mongodb+srv://<username>:<password>@<cluster-url>/gearshare?retryWrites=true&w=majority
```

Start the server:

```bash
npm start
```

For auto-reload during development:

```bash
npm run dev
```

The API runs at `http://localhost:5000/api` (on Android emulators, `ApiConfig` automatically maps localhost to `http://10.0.2.2:5000/api`).

## How to Run Frontend

For any experiment (`EXP 1` to `EXP 7`):

```bash
cd "GEARSHARE_MAD/EXP X/frontend"
flutter pub get
flutter run
```

To run on Chrome (web):

```bash
flutter run -d chrome
```

To add Android platform files (for native GPS / notifications / FCM testing on Android):

```bash
flutter create --platforms=android .
```

Then add the required permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.VIBRATE" />
```

## Execution Instructions for Each Experiment

### EXP 1 – Implement an application with basic Login and Landing Page creation.
- **Folder:** `EXP 1/`
- **Entry Screen:** `LandingScreen`
- **Steps:** Start `EXP 1/backend` (for authentication APIs) and run `EXP 1/frontend`. Explore the Landing Page, Role Selection, Registration, and Login pages, then navigate into the GearShare Dashboard.

### EXP 2 – Develop an application that uses Layout Managers and event listeners.
- **Folder:** `EXP 2/`
- **Entry Screen:** `DashboardScreen`
- **Steps:** Run `EXP 2/frontend`. Interact with `Row`, `Column`, `Container`, `Card`, `GridView`, and `ListView` layouts, the search bar, category cards, quick stat cards, and navigation buttons. Use route `/landing` if needed to inspect the landing screen.

### EXP 3 – Develop an application that makes use of databases.
- **Folder:** `EXP 3/`
- **Entry Screen:** `DashboardScreen`
- **Steps:** Configure `EXP 3/backend/.env` with your MongoDB Atlas URI and run `npm start`. Run `EXP 3/frontend` and test full CRUD operations across Users, Tools, Bookings, and Rentals backed by MongoDB collections.

### EXP 4 – Develop an application that makes use of Notification Manager.
- **Folder:** `EXP 4/`
- **Entry Screen:** `NotificationScreen`
- **Steps:** Start `EXP 4/backend` (optional for MongoDB persistence) and run `EXP 4/frontend`. Trigger local availability alerts, view booking/rental/return reminders, mark notifications as read, and mark all as read.

### EXP 5 – Implement an application that uses multi-threading.
- **Folder:** `EXP 5/`
- **Entry Screen:** `DashboardScreen` (Background Processing section)
- **Steps:** Run `EXP 5/frontend`. In the **Background Processing** card, tap **Process 5,000 Tools** and **Analyze Image Data** to execute heavy processing via Dart Isolates / `compute()` without blocking the UI thread. Observe loading indicators, processed metrics, category breakdown bars, and elapsed time in milliseconds.

### EXP 6 – Develop a native application that uses GPS location information.
- **Folder:** `EXP 6/`
- **Entry Screen:** `NearbyToolsScreen`
- **Steps:** Run `EXP 6/frontend` on a GPS-enabled device, emulator, or browser. Grant location permission when prompted to fetch latitude, longitude, accuracy, and reverse-geocoded address. Filter nearby tools by radius (`2 km`, `5 km`, `10 km`, `50 km`, `All Distances`). If GPS is unavailable or denied, handle the action banner or select **Use Demo Location** to preview distance-sorted tools.

### EXP 7 – Implement an application that creates an alert upon receiving a message.
- **Folder:** `EXP 7/`
- **Entry Screen:** `NotificationHistoryScreen`
- **Steps:** Start `EXP 7/backend` (optional for MongoDB history persistence) and run `EXP 7/frontend`. For live remote push messages on Android, place your Firebase `google-services.json` inside `android/app/` and apply the Google Services plugin. Use the alert simulator buttons (**Booking Alert**, **Rental Reminder**, **Return Reminder**, **Availability**, **New Message**) to test alerts, view history filters, swipe to delete, and tap any notification to navigate to the relevant screen or message detail dialog.
