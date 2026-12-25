# GearShare – MAD Lab Experiments

## Project Introduction

**GearShare** is a peer-to-peer tool rental and sharing mobile application built with **Flutter** and the **MERN Stack (MongoDB Atlas, Express.js, Node.js)**. It connects tool owners and borrowers within a local community, allowing users to browse available tools, book rentals, track returns, locate nearby tools, and receive notifications and reminders.

## Project Overview

This repository organizes the GearShare application into **7 independent Mobile Application Development (MAD) lab experiments** and one complete integrated application.

- **EXP 1 to EXP 7:** Each experiment has its own independent frontend, backend, and output screenshots.
- **gearshare_app:** Contains the complete integrated GearShare mobile application with Flutter frontend and Node.js backend.
- **Root application:** The integrated application can be started using a single command: `npm start`.

### Key Features

- Role-based Landing Page, Role Selection, Registration, and Login flow.
- Responsive green-and-white Dashboard.
- MongoDB Atlas database CRUD integration.
- Tool browsing, searching, booking, and rental management.
- Local notifications and scheduled reminders.
- Background multi-threading with Dart Isolates and `compute()`.
- Native GPS location tracking and nearby tool discovery.
- Firebase Cloud Messaging and message-based alert handling.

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
MAD_gearshare/
│
├── EXP 1/
│   ├── frontend/
│   ├── backend/
│   └── images/
│
├── EXP 2/
│   ├── frontend/
│   ├── backend/
│   └── images/
│
├── EXP 3/
│   ├── frontend/
│   ├── backend/
│   └── images/
│
├── EXP 4/
│   ├── frontend/
│   ├── backend/
│   └── images/
│
├── EXP 5/
│   ├── frontend/
│   ├── backend/
│   └── images/
│
├── EXP 6/
│   ├── frontend/
│   ├── backend/
│   └── images/
│
├── EXP 7/
│   ├── frontend/
│   ├── backend/
│   └── images/
│
├── gearshare_app/
│   ├── frontend/
│   └── backend/
│
├── package.json
├── start.js
├── .gitignore
└── README.md
```

## Technologies Used

### Frontend
- Flutter & Dart
- Material UI
- HTTP
- Intl
- Flutter Local Notifications
- Geolocator & Geocoding
- Firebase Core & Firebase Messaging

### Backend
- Node.js
- Express.js
- MongoDB Atlas
- Mongoose
- CORS
- dotenv
- bcryptjs
- nodemon

## Installation Requirements

Before running the application, ensure the following tools are installed:

- Flutter SDK (`>=3.0.0`) with Dart.
- Node.js and npm.
- MongoDB Atlas account and connection URI.
- Chrome for web testing.
- Android Studio or Android device for native GPS and notification testing.
- Firebase Project (required for live remote FCM notifications).

## Running the Complete Integrated Application

The complete GearShare application is available inside `gearshare_app/`.

### Step 1: Configure Backend Environment

Create a `.env` file inside:

```text
gearshare_app/backend/.env
```

Add your MongoDB connection details:

```env
PORT=5000
MONGODB_URI=your_mongodb_connection_string
```

### Step 2: Install Dependencies

Open the terminal in the project root directory:

```bash
npm install
```

Install backend dependencies:

```bash
cd gearshare_app/backend
npm install
cd ../..
```

Install Flutter dependencies:

```bash
cd gearshare_app/frontend
flutter pub get
cd ../..
```

### Step 3: Start the Complete Application

From the root project directory, execute:

```bash
npm start
```

This starts the integrated GearShare application using the root startup script.

**Note:** Run `npm start` from the main `MAD_gearshare` directory, not from the frontend or backend folders.

## Running Individual Experiments

Each experiment from EXP 1 to EXP 7 can also be executed independently.

### How to Run Backend

Example for EXP 1:

```bash
cd "EXP 1/backend"
npm install
```

Create a `.env` file using `.env.example` and configure the MongoDB connection.

Start the backend:

```bash
npm start
```

### How to Run Frontend

Open another terminal:

```bash
cd "EXP 1/frontend"
flutter pub get
flutter run
```

To run on Chrome:

```bash
flutter run -d chrome
```

Replace `EXP 1` with the required experiment folder (`EXP 2` to `EXP 7`).

## Execution Instructions for Each Experiment

### EXP 1 – Login and Landing Page

- **Folder:** `EXP 1/`
- Landing Page creation.
- Role Selection.
- User Registration.
- User Login.
- Navigation to GearShare Dashboard.

### EXP 2 – Layout Managers and Event Listeners

- **Folder:** `EXP 2/`
- Row, Column, Container, and Card layouts.
- GridView and ListView.
- Search bar and category selection.
- Interactive buttons and navigation.

### EXP 3 – Database Integration

- **Folder:** `EXP 3/`
- MongoDB Atlas integration.
- User, Tool, and Booking management.
- CRUD operations.
- Database-backed application data.

### EXP 4 – Notification Manager

- **Folder:** `EXP 4/`
- Local notifications.
- Booking and rental reminders.
- Return reminders.
- Notification history and read status.

### EXP 5 – Multi-threading

- **Folder:** `EXP 5/`
- Dart Isolates and `compute()`.
- Background tool data processing.
- Image data analysis.
- UI responsiveness during background operations.

### EXP 6 – GPS Location Information

- **Folder:** `EXP 6/`
- GPS location tracking.
- Location permissions.
- Latitude and longitude.
- Reverse geocoding.
- Nearby tool discovery and distance filtering.

### EXP 7 – Message-Based Alerts

- **Folder:** `EXP 7/`
- Message-based alerts.
- Booking notifications.
- Rental and return reminders.
- Availability alerts.
- Notification history and navigation.

## Important Notes

- EXP 1 to EXP 7 are maintained as independent experiment projects.
- `gearshare_app/` contains the integrated GearShare application.
- The root `npm start` command is used to run the integrated application.
- Each backend requires its own `.env` configuration when running independently.
- Never upload `.env` files or database passwords to GitHub.
- `.env.example` files are provided as configuration references.
- GPS and remote Firebase notifications may require additional Android configuration.

## Project

**Project Name:** GearShare – Tool Rental and Sharing Application

**Subject:** Mobile Application Development (MAD)