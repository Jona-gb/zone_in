# Task List - "OnStream" Style Full Movie Streaming

- [x] **Dependencies**
    - [x] Add `webview_flutter` to `pubspec.yaml`
- [x] **Logic Layer**
    - [x] Update `StreamType` enum in `MovieController`
    - [x] Update `MovieController.getBestStream` to prioritize Embed API
    - [x] Add YouTube fallback logic to `MovieController.getBestStream`
- [x] **UI Layer**
    - [x] Update `UniversalPlayerView` to support `WebViewWidget`
    - [x] Implement robust loading overlay in `UniversalPlayerView`
    - [x] Refine ad-mitigation and media settings in WebView
    - [x] Migrate `YoutubePlayerScaffold` to modern pattern
- [ ] **Verification**
    - [ ] Verify full movie playback for modern movies
    - [ ] Verify fallback to Archive.org and YouTube
