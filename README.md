# CampMate - Camping Gear Rental Application

![Project](https://img.shields.io/badge/Project-Academic%20Group%20Project-blue)
![Domain](https://img.shields.io/badge/Domain-Peer--to--Peer%20Rental%20Marketplace-2e7d32)
![Module](https://img.shields.io/badge/Module-CE405.3%20Mobile%20App%20Development-6a1b9a)
![Team](https://img.shields.io/badge/Team-3%20Members-orange)
![Year](https://img.shields.io/badge/Year-2026-lightgrey)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Web-informational)

## Tech Stack

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase Auth](https://img.shields.io/badge/Firebase%20Authentication-DD2C00?logo=firebase&logoColor=white)
![Firestore](https://img.shields.io/badge/Cloud%20Firestore-FFA000?logo=firebase&logoColor=white)
![Google Sign-In](https://img.shields.io/badge/Google%20Sign--In-4285F4?logo=google&logoColor=white)
![Git](https://img.shields.io/badge/Git-F05032?logo=git&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?logo=github&logoColor=white)

| Layer | Technology |
|---|---|
| Client | Flutter (Dart), one codebase for Android and web |
| Authentication | Firebase Authentication (email/password, Google Sign-In) |
| Database | Cloud Firestore with real-time streams |
| Location | Map-based services |
| Version control | Git and GitHub |

## Overview

Camping equipment is expensive to buy and hard to store, especially for occasional campers. In Sri Lanka, rentals are often arranged informally through social media, phone calls and messages, which makes it difficult to compare gear and can lead to miscommunication or duplicated bookings.

CampMate is a centralised platform that connects gear owners (**providers**) with people who need equipment for a short time (**renters**), with **administrators** overseeing the system.

## Features

**Renter**
- Browse, search and filter camping gear
- View gear details and submit date-based booking requests
- Track current and past bookings
- Rate and review rented equipment

**Provider**
- Create, edit, hide and remove gear listings
- Review booking requests and update their status

**Administrator**
- View dashboard statistics
- Manage users (including suspension), listings, bookings, reviews and camping spots

**Shared**
- Email/password and Google authentication
- Role-based access (a user can be a renter, a provider or both)
- Profile management
- Map-based discovery of camping spots

## System Design

### Architecture

CampMate follows a client–cloud architecture: a Flutter client communicates with Firebase services, which act as the backend.

<p align="center">
  <img src="assets/images/system_architecture.png"
       width="800"
       alt="CampMate System Architecture">
</p>

<p align="center">
  <em>Figure 1. Overall system architecture of the CampMate Application.</em>
</p>

### Use Cases

<p align="center">
  <img src="assets/images/usecased.png"
       width="800"
       alt="CampMate usecased">
</p>

<p align="center">
  <em>Figure 2. Usecase diagram of the CampMate Application.</em>
</p>

### Data Model

Data is organised into five Firestore collections: users, gear, bookings, reviews and camping spots.

<p align="center">
  <img src="assets/images/entity.png"
       width="800"
       alt="CampMate entity">
</p>

<p align="center">
  <em>Figure 3. Entity Relationship Diagram of the CampMate Application.</em>
</p>

### Engineering Considerations

- **Separation of concerns:** code is organised into screens, services, models, constants and widgets.
- **Access control:** role-based permissions, with Firestore security rules restricting data access.
- **Data consistency in the UI:** Firestore streams reflect database changes in real time.
- **Error prevention:** input validation, confirmation dialogs and status indicators.

## Screenshots

### Authentication
<p align="center">
  <img src="assets/images/home.png" width="250" alt="Home screen">
</p>
<p align="center">
  <em>Figure 4. Authentication Interfaces .</em>
</p>

### Renter Interfaces
<p align="center">
  <img src="assets/images/gearlistings.png" width="200" alt="Home screen">
</p>
<p align="center">
  <em>Figure 5.  Gear Details and Booking Interface.</em>
</p>

### Provider Interfaces
<p align="center">
  <img src="assets/images/provider.png" width="250" alt="Home screen">
</p>
<p align="center">
  <em>Figure 6. Provider Dashboard and Booking Management screen.</em>
</p>

### Exploration
<p align="center">
  <img src="assets/images/map.png" width="200" alt="Home screen">
</p>
<p align="center">
  <em>Figure 7. Explore screen.</em>
</p>

## Development Process

The team followed an iterative and incremental methodology. Each module was developed and tested separately before integration:

1. Authentication and role-based access
2. Renter and provider features (listings and bookings)
3. Reviews and camping spots
4. Administrator module

## Getting Started

**Prerequisites:** Flutter SDK, a Firebase project, and Android Studio (for Android) or Chrome (for web).

```bash
git clone https://github.com/UshanBC/campmate-flutter-app.git
cd campmate-flutter-app
flutter pub get
flutter run              # Android device or emulator
flutter run -d chrome    # Web
```

To use your own backend, enable Email/Password and Google sign-in in Firebase Authentication, create a Firestore database, and connect the app with `flutterfire configure`.

## Team and Contributions

| Member | Main responsibilities |
|---|---|
| A.W.U.A. Abeygunasekara | Project and Firebase setup, repository, authentication, role-based access, final integration |
| G.D.G.S. Samaradiwakara | Provider features: gear listing management and booking handling |
| A.G.T. Thewnath | Renter features: browsing, search, gear details and bookings |

All members contributed to administrator functions, testing and improvements.

## Future Work

- Online payments with refundable deposits
- In-app messaging between renters and providers
- Weather information for camping locations

