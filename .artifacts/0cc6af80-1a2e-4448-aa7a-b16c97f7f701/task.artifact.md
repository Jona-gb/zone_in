# Task List - Cast Profiles & Genre Filters

- [ ] **Data Layer**
    - [ ] Create `Cast` model in `tv_models.dart` (or new file)
    - [ ] Add `fetchMovieCredits` and `fetchGenres` to `TMDBService`
- [ ] **Logic Layer**
    - [ ] Add `castList` and `genres` reactive variables to `MovieController`
    - [ ] Implement `fetchMovieExtraDetails` in `MovieController`
    - [ ] Implement `filterByGenre` logic
- [ ] **UI Layer**
    - [ ] Add horizontal Cast list to `MovieDetailsView`
    - [ ] Add scrollable Genre filter bar to `HomeView`
- [ ] **Verification**
    - [ ] Verify cast photos appear correctly
    - [ ] Verify genre filtering updates the lists on Home screen
