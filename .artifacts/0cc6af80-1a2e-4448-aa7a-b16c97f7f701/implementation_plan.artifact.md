# Implementation Plan - Firebase Authentication & Admin Dashboard

Transition the "Zone In" app from a local-only guest experience to a cloud-synced platform with a dedicated web dashboard for admin management.

## User Review Required

> [!IMPORTANT]
> **Backend Choice (Firebase)**: I recommend using **Firebase** as your backend. It is the industry standard for Flutter apps in 2025, offering seamless Authentication, Firestore (database), and Hosting for your web dashboard.

> [!NOTE]
> **Admin Dashboard**: For the admin dashboard, we have two options:
> 1. **Firebase Console**: Use the built-in Firebase dashboard to manage users and data (Zero coding required).
> 2. **Custom Flutter Web Dashboard**: Build a separate, branded web app for managing featured movies, user reports, or analytics (Custom effort required).

## Proposed Changes - Phase 1: Authentication & Sync

### 1. Infrastructure Setup
- **Firebase Initialization**: Set up Firebase project and integrate it with your Flutter app (Android/iOS/Web).
- **Dependencies**: Add `firebase_auth`, `cloud_firestore`, and `firebase_core`.

### 2. User Authentication
#### [NEW] [auth_controller.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/controllers/auth_controller.dart)
- Manage user sign-in/sign-up state using `FirebaseAuth`.
- Handle Google Sign-In and Email/Password flows.
- Sync the user profile (name, avatar) to Firestore.

#### [NEW] [login_view.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/login_view.dart)
- A modern, dark-themed login/registration screen matching the app's aesthetic.

### 3. Data Migration (Sync)
#### [MODIFY] [movie_controller.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/controllers/movie_controller.dart)
- Update `watchlist` and `history` logic to read/write from **Firestore** when a user is logged in, falling back to `GetStorage` only for guests.
- Implement "Merge Local Data" logic: when a guest logs in for the first time, move their local watchlist to the cloud.

---

## Proposed Changes - Phase 2: Web Admin Dashboard

### 1. New Target: Web
- Configure the project to support the `Web` platform if not already enabled.

### 2. Dashboard UI (Flutter Web)
#### [NEW] [admin_dashboard_view.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/admin/admin_dashboard_view.dart)
- A high-density dashboard for web browsers.
- Features:
    - **User Management**: View and manage app users.
    - **Content Control**: Manage "Featured" banner movies.
    - **Analytics**: Basic charts for popular movies/genres (using `fl_chart`).

---

## Verification Plan

### Manual Verification
- **Auth Flow**: Sign up with a new email, verify the user appears in the Firebase Console.
- **Sync Test**: Add a movie to your watchlist on one device, log in on another, and verify it appears.
- **Admin Test**: Log in to the Web Dashboard with an "Admin" flagged account and update a featured movie.

> [!CAUTION]
> **Firebase Setup**: You will need to create a project at [console.firebase.google.com](https://console.firebase.google.com) and provide the `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) files.
