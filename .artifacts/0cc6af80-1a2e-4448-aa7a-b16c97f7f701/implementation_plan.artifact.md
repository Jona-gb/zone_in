# Implementation Plan - Discovery & Detail Enhancement

Based on feasibility and impact, I propose implementing **Recommendations**, **Cast Details**, and **Genre Filtering**. These features leverage TMDB's rich data to keep users engaged and help them find new content faster.

## Proposed Changes

### 1. Data Layer Expansion
#### [MODIFY] [tmdb_service.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/services/tmdb_service.dart)
- Add `fetchMovieRecommendations(int id)`: To find similar content.
- Add `fetchMovieCredits(int id)`: To get actor names and profile images.
- Add `fetchGenres()`: To get the list of available genres for filtering.

### 2. Logic Layer Update
#### [MODIFY] [movie_controller.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/controllers/movie_controller.dart)
- Add reactive lists for `recommendations`, `cast`, and `allGenres`.
- Implement `fetchDetails(Movie movie)`: A combined call to fetch cast and recommendations when opening a movie.
- Add `filterByGenre(int genreId)`: To update the Home screen lists based on genre.

### 3. UI Implementation
#### [MODIFY] [movie_details_view.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/movie_details_view.dart)
- **Cast Section**: A horizontal list of actor headshots and names below the movie synopsis.
- **"More Like This" Section**: A horizontal list of recommended movies at the bottom of the page.

#### [MODIFY] [home_view.dart](file:///C:/Users/JOE/StudioProjects/zone_in/lib/views/home_view.dart)
- **Genre Filter Bar**: Add a scrollable row of genre chips (e.g., Action, Comedy, Horror) below the main categories.

---

## Why these are the most feasible?
- **No Extra Dependencies**: These use the same `http` and `get` setup we already have.
- **Immediate Value**: Every movie page will suddenly feel much deeper and more "Netflix-like."
- **Reliable API**: TMDB is very stable for these specific endpoints.

## Verification Plan

### Manual Verification
- Open a movie (e.g., *Inception*) and verify that the cast list shows real names and photos.
- Verify that clicking a recommended movie takes you to that movie's detail page.
- Tap a genre chip (e.g., *Horror*) on the home screen and verify the lists update to show only horror content.
