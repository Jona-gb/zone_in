# Implementation Plan - Fix Streaming Playback

The user reports that the streaming functionality is "not working". This could be due to WebView initialization issues, ad-blocker interference, or missing video playback configurations in the Flutter WebView.

## Proposed Changes

### 1. Robust WebView Configuration
I will enhance the [UniversalPlayerView](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/universal_player_view.dart) to be more resilient.

#### [MODIFY] [universal_player_view.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/universal_player_view.dart)
- **Loading Overlay**: Add a reactive loading indicator specifically for the WebView so the user knows content is fetching.
- **Enhanced Ad-Blocking**: Refine the `NavigationDelegate` to be more precise about what it allows.
- **Media Playback Configuration**: Ensure `setAllowsInlineMediaPlayback(true)` and other platform-specific settings are applied.
- **YouTube Migration**: Update `YoutubePlayerScaffold` to the modern pattern to avoid deprecation warnings.

### 2. Error Handling & Fallbacks
#### [MODIFY] [movie_controller.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/controllers/movie_controller.dart)
- Add a tertiary fallback: If both Archive.org and the Embed URL fail to load (or are known to be problematic), always provide the YouTube trailer as a "safe" option.

---

## Verification Plan

### Manual Verification
- **Logcat Analysis**: I will monitor logs for `onWebResourceError` to see if the streaming providers are blocking the request.
- **Source Testing**: Test with a known "classic" movie to verify the native player works.
- **Source Testing**: Test with a known "blockbuster" to verify the WebView player loads the provider interface.
