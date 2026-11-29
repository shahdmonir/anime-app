# Anime App 🎌

A Flutter anime application that fetches upcoming anime from the Kitsu API. The app supports user authentication, anime search, pagination, and user-specific favourite lists.

## Features

- **Upcoming Anime:** Fetches upcoming anime from the Kitsu API.
- **Null Safety:** Handles missing API values safely with fallback values and placeholder images.
- **Error Handling:** Displays meaningful API and network error messages, including retry options.
- **Pagination:** Loads anime in pages of 20 and prevents duplicate requests.
- **Search:** Searches anime and loads all matching results.
- **Authentication:** Supports sign-up, login, logout, and multiple local accounts.
- **Persistent Login:** Remembers the logged-in user.
- **Favourites:** Add and remove anime from favourites, stored separately for each user.
- **Responsive UI:** Displays anime using a grid layout.
- **Navigation:** Uses GoRouter for navigation between Login, Home, and Favourites.

## Technologies Used

- Flutter
- Dart
- Dio
- Kitsu API
- GoRouter
- SharedPreferences

## Project Structure

The project separates its responsibilities into different files:

- `anime.dart` – Anime model and safe JSON parsing.
- `api_client.dart` – Shared Dio client and API configuration.
- `anime_service.dart` – API requests, search, pagination, and favourites.
- `api_exception.dart` – Centralized API error handling.
- `auth_service.dart` – Local authentication and account management.
- `favorite_service.dart` – User-specific favourite management.
- `anime_card.dart` – Reusable anime card widget.
- `home_page.dart` – Home screen and anime listing.
- `fav_page.dart` – Favourites screen.
- `login_page.dart` – Login screen.
- `signup_page.dart` – Sign-up screen.
- `router.dart` – GoRouter configuration.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/shahdmonir/anime-app.git
   ```

2. Open the project folder:

   ```bash
   cd anime-app
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```

## Part A – Professional Networking

### A1. Null-safe Model

- Handles missing or null API fields safely.
- Uses `N/A` when the anime rating is unavailable.
- Uses a placeholder when the anime image is missing.
- Displays `No description` when the description is empty.
- Parses `averageRating` as a String and `episodeCount` as a number.
- Prevents one malformed anime item from crashing the entire page.

### A2. Error Handling

- Handles API errors returned in the JSON `errors` array.
- Displays the first error's `detail` message when available.
- Provides clear messages for HTTP 400 and 406 responses.
- Handles network errors and timeouts.

### A3. One Dio Client

- Uses a shared Dio instance in `ApiClient`.
- All API services use the same configured client.
- Base URL, headers, and timeouts are configured centrally.

### A4. Request Only Required Fields

- Uses the Kitsu API `fields[anime]` parameter.
- Requests only the fields needed by the application.
- Displays `canonicalTitle` instead of the anime slug.

### A5. Pagination

- Loads 20 anime per page.
- Prevents duplicate requests while loading.
- Stops when there is no next page.
- Displays a loading indicator while loading more results.
- Shows a SnackBar if loading a later page fails.
- Allows retrying when scrolling again.
- Supports pull-to-refresh to reload the first page.

### A6. Release Build

The release APK was successfully generated and tested on an Android 12 device.

Build command:

```bash
flutter build apk
```

The Android manifest includes the Internet permission:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

This permission is required for the release application to access the Kitsu API over the network. Debug builds may have worked because the development environment already provided the required configuration.

## Part B – New Features

### B1. Authentication

- Login and sign-up screens.
- Username validation.
- Password validation (minimum 6 characters).
- Supports multiple local accounts.
- Saves the logged-in user.
- Redirects authenticated users to Home.
- Logout returns the user to Login.

**Security note:** SharedPreferences is used for this educational assignment. Passwords are not securely encrypted. This implementation is not suitable for production authentication.

### B2. Search

- Uses the Kitsu API `filter[text]` parameter.
- Loads all matching results instead of only the first page.
- Displays a message when no results are found:

  `No results for "search term"`

- Clearing the search restores the full anime list.

### B3. Favourites

- Users can add or remove anime using the heart button.
- Favourite anime IDs are stored instead of names.
- Each account has its own favourites.
- The Favourites screen retrieves saved anime IDs in one API request.
- Removing an anime updates the Favourites screen immediately.
- Displays `No favourites yet` when the list is empty.

## Part C – Spot the Problem

### Test 1: Using `context.go()`

1. Add an anime to favourites from Home.
2. Navigate to Favourites using `context.go("/fav")`.
3. Remove the anime.
4. Navigate back to Home using `context.go("/home")`.

**Observation:**

The Home page is replaced and then created again when navigating back. Its `initState()` runs again, and the favourite IDs are loaded from storage. Therefore, the heart displays the updated state.

### Test 2: Using `context.push()`

1. Add an anime to favourites from Home.
2. Navigate to Favourites using `context.push("/fav")`.
3. Remove the anime.
4. Return to Home.

**Observation:**

The previous Home page remains in the navigation stack. Its existing state is preserved, so its heart can remain filled even though the anime was removed from storage.

In this situation:
- Favourites displays the correct updated state.
- Home can display stale data.

### Fix

The Home page waits for the Favourites route to close, then reloads the favourite IDs:

```dart
await context.push('/fav');

if (!mounted) return;

await _loadFavoriteIds();
```

The Favourites page returns to the previous route using `context.pop()` when possible.

**Result:**

After removing an anime from Favourites and returning to Home, the heart is updated correctly.

The fix was tested successfully on both Windows and an Android 12 device.

### Would This Approach Work Well With 10 Screens?

It works for a small application, but manually reloading data after navigation can become repetitive and difficult to maintain when many screens share the same state.

For a larger application, a centralized state management solution such as Provider, Riverpod, or Bloc would be more scalable.

## Screenshots

<p align="center">
  <img src="screenshots/home.png" width="85%" alt="Home Screen">
</p>

<p align="center">
  <b>Home Screen</b>
</p>

<p align="center">
  <img src="screenshots/login.png" width="45%" alt="Login Screen">
  <img src="screenshots/favourites.png" width="45%" alt="Favourites Screen">
</p>

<p align="center">
  <b>Login Screen</b> &nbsp;&nbsp;&nbsp; <b>Favourites Screen</b>
</p>

<p align="center">
  <img src="screenshots/empty_favourites.png" width="70%" alt="Empty Favourites">
</p>

<p align="center">
  <b>Empty Favourites</b>
</p>

## Demo Video

Add a 1–2 minute screen recording demonstrating:

- Network error handling and Retry.
- Upcoming anime and fallback values.
- Search with no results.
- Two accounts with different favourite lists.

**Demo Video:** `ADD_YOUR_VIDEO_LINK_HERE`

