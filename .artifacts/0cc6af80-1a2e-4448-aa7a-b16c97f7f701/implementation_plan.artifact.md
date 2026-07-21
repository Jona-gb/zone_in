# Implementation Plan - Profile Section Implementation

Implement a functional and visually appealing Profile section for the "Zone In" app. Since the app has no authentication, the profile will focus on local settings, data management, and branding.

## Proposed Changes

### 1. Data Layer Enhancements
#### [MODIFY] [storage_service.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/services/storage_service.dart)
- Add methods to save/load user preferences (e.g., `userName`, `selectedAvatar`).
- Add a method to `clearAllData()` (Danger Zone).

### 2. Logic Layer Updates
#### [MODIFY] [movie_controller.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/controllers/movie_controller.dart)
- Add reactive variables for user profile: `userName`, `avatarIndex`.
- Implement `updateProfile()` and `resetApp()` logic.

### 3. UI Implementation
#### [NEW] [profile_view.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/profile_view.dart)
A multi-section profile screen matching the app's dark/red aesthetic.

**Sections:**
1. **User Header**:
   - Displays a custom avatar and the user's name.
   - An "Edit" button to change name/avatar locally.
2. **Personal Collection**:
   - Quick links to "My Watchlist" and "History".
3. **App Settings**:
   - **Data Saver Mode**: Toggle for lower resolution streams (concept).
   - **Clear Cache/Data**: Wipe history and watchlist.
4. **About & Branding**:
   - **TMDB Attribution**: Mandatory "Powered by TMDB" logo/text.
   - **App Version**: Display the current build version.

#### [MODIFY] [main_wrapper_view.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/main_wrapper_view.dart)
- Replace the "Profile (Coming Soon)" placeholder with the real `ProfileView`.

---

## Verification Plan

### Manual Verification
- **Profile Customization**: Change the user name and verify it persists after app restart.
- **Navigation**: Verify clicking "Watchlist" or "History" from the profile screen takes you to the correct place.
- **Data Management**: Use the "Clear Data" button and verify that the Watchlist and History are wiped.
- **Branding**: Ensure the TMDB attribution is clearly visible as per their Terms of Service.
