# 🏥 MediBook — Doctor Appointment Booking & Healthcare Management App

<p align="center">
  <img src="assets/icons/app_icon.png" width="120" height="120" style="border-radius: 24px;" alt="MediBook Icon" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/BLoC-8A2BE2?style=for-the-badge&logo=bloc&logoColor=white" alt="BLoC" />
  <img src="https://img.shields.io/badge/Paymob_Payments-00D4FF?style=for-the-badge&logo=cashapp&logoColor=white" alt="Paymob" />
  <img src="https://img.shields.io/badge/RTL_Localization-2E7D32?style=for-the-badge&logo=google-translate&logoColor=white" alt="Localization" />
</p>

A production-ready **Cross-Platform Healthcare & Doctor Appointment Booking application** built with Flutter, BLoC, and Clean Architecture (Feature-First). 

The app features full **Arabic/English Localization (with dynamic RTL switching)**, **Paymob Payment Gateway Integration (Card 3DS Checkout)**, **Firebase Cloud Messaging (FCM)** push notifications, real-time reactive streams with **Cloud Firestore**, and **Role-Based Access Control (RBAC)** distinguishing Patients from Clinic Administrators with full Doctor CRUD capabilities.

---

## 📸 Application Showcase

### Screenshots 1
| Login | Register | Patient UI | Doctor Session |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/1.png" width="220" /> | <img src="screenshots/2.png" width="220" /> | <img src="screenshots/3.png" width="220" /> | <img src="screenshots/4.png" width="220" /> |

### Screenshots 2
| Choosing Time | Confirm Booking | Booking Confirmed | Pay Now |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/5.png" width="220" /> | <img src="screenshots/6.png" width="220" /> | <img src="screenshots/7.png" width="220" /> | <img src="screenshots/8.png" width="220" /> |

### Screenshots 3
| Payment Completed | My Appoinments | Arabic UI | Admin Secret Account |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/9.png" width="220" /> | <img src="screenshots/10.png" width="220" /> | <img src="screenshots/11.png" width="220" /> | <img src="screenshots/12.png" width="220" /> |

### Screenshots 4
| Admin UI | Admin Mode Active | Admin Panel | Add Doctor |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/13.png" width="220" /> | <img src="screenshots/14.png" width="220" /> | <img src="screenshots/15.png" width="220" /> | <img src="screenshots/16.png" width="220" /> |

### Screenshots 5
| Doctor Added | New Doctor | Edit Doctor Details | Delete Doctor |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/17.png" width="220" /> | <img src="screenshots/18.png" width="220" /> | <img src="screenshots/19.png" width="220" /> | <img src="screenshots/20.png" width="220" /> |

---

## ✨ Key Features Breakdown

### 👤 Patient Experience
- 🔐 **Authentication**: Firebase-backed email & password authentication with automated profile creation.
- 🩺 **Doctor Discovery**: Interactive doctor listing with real-time search and category filtering by medical specialty (*Cardiology, Dermatology, Dentistry, Pediatrics*).
- 📅 **Interactive Slot Booking**: Dynamic calendar date-picker paired with time slot selection chips and consultation fee breakdowns.
- 💳 **Online Payments (Paymob)**: Secure credit card checkout form with real-time card validation, transaction reference generation, and status syncing.
- 📋 **Reactive Appointments**: Real-time Firestore stream displaying upcoming, confirmed, paid, and cancelled appointments with instant cancellation flow.
- 🔔 **Instant Alerts**: Push notification listeners and in-app animated snackbars alerting patients on confirmed bookings and successful payments.

### 🛡️ Clinic Administrator (RBAC & Full CRUD)
- 🔒 **Role Separation**: Secure access granted to administrator accounts (`admin@medibook.com`).
- 👁️ **Admin Preview Mode**: Doctor screens switch to a read-only administrative inspection mode with patient booking controls hidden.
- ➕ **Doctor Creation (Create)**: Modal interface allowing admins to register new doctors with direct image URLs, fees, bios, and slots into Firestore.
- ✏️ **Doctor Updates (Update)**: Administrative modal to update doctor credentials, fees, and photo URLs in real-time.
- 🗑️ **Doctor Deletion (Delete)**: Immediate removal of doctor records from the catalog with confirmation dialogs.
- ⚡ **System-Wide Status Control**: Real-time management console allowing administrators to confirm or cancel patient appointments across the clinic.

### 🌍 Internationalization & Accessibility
- 🔄 **Dynamic Language Switcher**: One-tap toggle between **العربية (RTL)** and **English (LTR)** across all screens.
- 🎨 **Medical Modern Theme**: Material 3 theme incorporating professional medical cyan, deep navy blue accents, and responsive card layouts.

---

## 🏛️ Architecture Overview

The project is structured according to **Clean Architecture (Feature-First)** principles:

```
lib/
├── core/
│   ├── di/                    # Dependency Injection (GetIt)
│   ├── error/                 # Failures & Exception handling
│   ├── l10n/                  # Localization (app_localizations, LocaleCubit)
│   ├── services/              # NotificationService (FCM & In-app alerts)
│   └── theme/                 # AppTheme & color schemes
├── features/
│   ├── auth/                  # Authentication & User RBAC
│   ├── doctors/               # Doctor catalog, filtering & details (Full CRUD)
│   ├── booking/               # Appointment creation & confirmation
│   ├── payment/               # Paymob card checkout & verification
│   └── appointments/          # Real-time appointment streams & admin panel
└── main.dart                  # Application entry point
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.0.0 or higher)
- [Firebase CLI](https://firebase.google.com/docs/cli) & FlutterFire CLI configured

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Yousef-Hesham5839/medibook.git
   cd medibook
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
   ```bash
   flutterfire configure
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## 🔑 Demo Credentials

To test the role-based functionality:

| Role | Email | Password | Permissions |
|---|---|---|---|
| **Patient** | *Any registered user* | *Min 6 chars* | Book slots, pay online, view personal appointments |
| **Admin** | `admin@medibook.com` | `admin123456` | Full Doctor CRUD, manage all clinic appointments, confirm/cancel |

---

## 👨‍💻 Author

**Yousef Hesham**  
- **GitHub**: [@Yousef-Hesham5839](https://github.com/Yousef-Hesham5839)