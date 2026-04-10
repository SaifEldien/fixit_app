# Fixit – Service Marketplace Mobile App

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Architecture](https://img.shields.io/badge/Architecture-Feature--Based-green?style=for-the-badge)

Fixit is a **Flutter-based mobile application** that connects **clients with professional technicians** for home and technical services. The platform allows users to discover technicians, request services, communicate through real‑time chat, track technician location, and provide service reviews.

The application is designed with **scalable architecture**, **clean separation of concerns**, and **modern Flutter development practices**.

---

# 📱 Application Preview

| **Login & Access** | **Main Discovery** | **Technician Profile** |
| :---: | :---: | :---: |
| <img src="./screenshots/login.png" width="250" /> | <img src="./screenshots/home.png" width="250" /> | <img src="./screenshots/tech_profile.png" width="250" /> |
| *Secure Login* | *Service Discovery* | *Ratings & Details* |

| **Booking Request** | **Live Tracking** | **Instant Chat** |
| :---: | :---: | :---: |
| <img src="./screenshots/request.png" width="250" /> | <img src="./screenshots/track.png" width="250" /> | <img src="./screenshots/chat.png" width="250" /> |
| *Easy Scheduling* | *Real-time GPS* | *Firebase Messaging* |

---

# ✨ Key Features

## Authentication System

* User Registration
* Secure Login
* OTP Verification
* Password Reset

## Client Features

* Browse available technicians
* View technician profiles
* Request services
* Track service status

## Technician Features

* Receive service requests
* Accept or reject jobs
* Manage active tasks

## Real-Time Communication

* In‑app messaging between client and technician powered by **Firebase Firestore**.
* Live location updates and status changes using **Socket.io** connections.

## Booking & Service Management

* Create and manage service requests
* Track job lifecycle

## Reviews & Ratings

* Rate technicians
* Leave detailed feedback

## Localization

* English
* Arabic

---

# 🏗 System Architecture

The project follows a **Feature-Based Architecture** combined with the **Repository Pattern** and **Bloc/Cubit state management**.

This architecture ensures:

* Clear separation between UI and business logic
* Better scalability for large applications
* Easier maintenance and testing

### Architecture Layers

**Presentation Layer**

* UI Screens
* Widgets
* Bloc / Cubit

**Data Layer**

* Models
* Repositories
* Services

**Core Layer**

* App configuration
* Networking
* Routing
* Theme

**Shared Layer**

* Reusable widgets
* Helper utilities

---

# 📂 Project Structure

```
lib/
│
├── core/                  # Global configurations
│   ├── network/           # Dio client and socket service
│   ├── routing/           # Application routing
│   ├── theme/             # App themes
│   ├── settings/          # App settings
│   └── utils/             # Utility functions
│
├── data/                  # Data layer
│   ├── models/            # Data models
│   ├── repositories/      # Repository implementations
│   └── services/          # API services
│
├── features/              # Application features
│   ├── auth/
│   ├── chat/
│   ├── client/
│   ├── technician/
│   ├── booking/
│   └── review/
│
├── shared/                # Reusable widgets and helpers
│
└── l10n/                  # Localization files
```

---

# 🛠 Technology Stack

| Technology       | Purpose                         |
| ---------------- | ------------------------------- |
| Flutter          | Cross‑platform mobile framework |
| Dart             | Programming language            |
| Bloc / Cubit     | State management                |
| Dio              | HTTP networking                 |
| Firebase         | Real-time Chat                  |
| Socket Service   | Real‑time Location Tracking     |
| ARB Localization | Multi‑language support          |

---

# 🔌 Networking

The application communicates with backend APIs using **Dio HTTP Client**.

Responsibilities include:

* Sending HTTP requests
* Handling API responses
* Managing authentication headers
* Error handling

Key networking files:

```
core/network/dio_client.dart
core/network/socket_service.dart (Location Tracking)
```

**Firebase Integration:**
* **Cloud Firestore**: Used for real-time messaging storage and delivery.
* **Firebase Auth**: Integrated for secure authentication flows.

---

# 🌍 Localization

The application supports multiple languages using Flutter localization.

Supported languages:

* English
* Arabic

Localization files are stored in:

```
lib/l10n/
```

Example files:

```
app_en.arb
app_ar.arb
```

---

# 🚀 Getting Started

## 1 Clone the Repository

```bash
git clone https://github.com/SaifEldien/fixit-app.git
```

## 2 Navigate to Project Directory

```bash
cd fixit-app
```

## 3 Install Dependencies

```bash
flutter pub get
```

## 4 Run the Application

```bash
flutter run
```

---

# 🧪 Testing

The project includes Unit, Widget, and Integration tests.

### Run all tests

```bash
flutter test
```

### Run specific tests

* **Unit Tests**: `flutter test test/core/utils/subscription_mixin_test.dart`
* **Repository Tests**: `flutter test test/data/repositories/booking_repository_test.dart`
* **Widget Tests**: `flutter test test/features/client/review/widgets/review_bottom_sheet_test.dart`
* **Integration Tests**: `flutter test integration_test/app_test.dart`

---

# 📌 Roadmap

Future improvements planned for the project:

* Push Notifications
* Advanced analytics dashboard
* Frontend web platform
* Admin dashboard
* Offline caching
* Performance optimization

---

# 🤝 Contributing

Contributions are welcome.

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-feature`)
3. Commit changes (`git commit -m "Add new feature"`)
4. Push to your branch (`git push origin feature/new-feature`)
5. Open a Pull Request

---

# 👨‍💻 Author

Developed by **Saifeldeen**
