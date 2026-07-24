# Implementation Plan - Universal App & Admin Dashboard Framework

Build a high-performance Web Admin Dashboard integrated directly into the "Zone In" project, using a universal codebase with server-side security.

## User Review Required

> [!IMPORTANT]
> **Firebase Web Setup**: To run the dashboard in a browser, you MUST add a **Web App** to your Firebase project at [console.firebase.google.com](https://console.firebase.google.com). You will need to provide the `firebaseConfig` object once we start.

> [!CAUTION]
> **Firestore Rules**: I will provide a new set of Security Rules. You must paste these into your Firebase Console to prevent non-admin users from accessing your dashboard data.

## Proposed Changes - Infrastructure

### 1. Web Platform Activation
- **Enable Web**: Run `flutter create --platforms web .` to generate the necessary web hosting files.
- **Universal Entry Point**: Ensure `main.dart` initializes Firebase correctly for both mobile and web platforms.

### 2. Responsive Architecture
- [NEW] `lib/widgets/responsive_layout.dart`: A "Brain" widget that detects screen size (`kIsWeb` or screen width) and decides whether to show the **Mobile App** or the **Admin Dashboard**.
- [NEW] `lib/views/admin/admin_shell.dart`: A desktop-optimized layout featuring a collapsible side menu and a high-density content area.

### 3. Role-Based Access Control (RBAC)
- **Security Logic**:
    - [MODIFY] `lib/controllers/auth_controller.dart`: Add an `isAdmin` observable.
    - [MODIFY] `lib/controllers/movie_controller.dart`: Implement a secure check against the `users/{uid}` document in Firestore to verify the `admin` flag.
- **Navigation Guard**: The dashboard will only be accessible if the user is both **Logged In** and **Flagged as Admin** in your database.

---

## Proposed Changes - Dashboard Skeletons

### 1. User & Content Hub
- [NEW] `lib/views/admin/user_management_view.dart`: A table view to see your user growth.
- [NEW] `lib/views/admin/content_management_view.dart`: A tool to change the main banner movie and featured categories without updating the app.

### 2. Analytics & Notifications
- [NEW] `lib/views/admin/analytics_view.dart`: Integrated with `fl_chart` to visualize watch trends.
- [NEW] `lib/views/admin/notifications_view.dart`: A "Broadcast" tool to send push notifications to all users.

---

## Verification Plan

### Manual Verification
1.  **Platform Check**: Run `flutter run -d chrome`. Verify the app loads in a browser.
2.  **Security Check**: Log in as a regular user. Verify you **cannot** see the admin dashboard.
3.  **Admin Check**: Manually change a user to `admin: true` in the Firebase Console. Verify the dashboard becomes accessible on that device.
4.  **Responsive Check**: Shrink the browser window and verify the side menu hides and switches to a mobile-friendly drawer.
