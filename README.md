# MyPortfolio Mobile

[![CI](https://github.com/KhanyfatulMuflikhat/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/KhanyfatulMuflikhat/myportofolio_mobile/actions/workflows/main.yaml)
[![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)

A Flutter mobile client for the personal portfolio of **Khanyfatul Muflikhat** (NPM 2506589755, class PBP A). It talks to the Django REST Framework backend of the web portfolio [myportofolio](https://github.com/KhanyfatulMuflikhat/myportofolio): anyone can browse projects, experiences, and achievements, and a logged-in superuser can create, edit, and delete them.

Built for the *Pemrograman Berbasis Platform* (PBP) course: Tutorials 8 to 10, Individual Assignments 7 to 9.

| | |
|---|---|
| **Backend repository** | https://github.com/KhanyfatulMuflikhat/myportofolio |
| **Deployed API (PWS)** | https://khanyfatul-muflikhat-myportofolio.pws.cs.ui.ac.id/api/v1/ |
| **Admin / test account** | <<give the TA a test account here, or say how to request one>> |

## Table of contents
- [Features](#features)
- [Architecture](#architecture)
- [API used by the app](#api-used-by-the-app)
- [Screenshots](#screenshots)
- [Project structure](#project-structure)
- [Design decisions](#design-decisions)
- [Form field mapping](#form-field-mapping)
- [Getting started](#getting-started)
- [CI/CD](#cicd)
- [Testing and code quality](#testing-and-code-quality)
- [Manual test checklist](#manual-test-checklist)
- [Known limitations](#known-limitations)
- [Weekly progress](#weekly-progress)
- [Reflective questions](#reflective-questions)
- [AI disclosure](#ai-disclosure)

## Features

**Home page (Assignment 7)**
- `MyHomePage` as a `StatelessWidget`, with three `InfoCard`s (NPM, name, class) and a welcome header.
- Seven colored `ItemCard` action buttons. Each color comes from the `color` attribute of the `ItemHomepage` model, so there is no color branching logic.
- `SnackBar` reading `Kamu telah menekan tombol [Button Name]!`, colored like the tapped card.
- Logout confirmation dialog, descriptive tooltips, `Semantics`, a responsive grid (3 columns on narrow screens, 7 from 900 px wide), and `FittedBox` so cards never overflow.

**Navigation and forms (Tutorial 9, Assignment 8)**
- `LeftDrawer` shared by every screen, and cards that open pages through a `destination` builder in `ItemHomepage`.
- Validated forms with date pickers, a "still ongoing" switch, dropdowns, URL checks, and maximum lengths.

**Backend integration (Tutorial 10, Assignment 9)**
- **Three sections end to end:** Projects, Experiences, and Achievements, each with a public list screen, a detail screen, and a protected form.
- **Public reads, protected writes.** Lists and details need no login. Creating, editing, and deleting require a token.
- **Token login** (`LoginScreen`, `AuthState`) and a route guard, `ensureLoggedIn(context)`, used by the add/edit cards, drawer items, list screens, and forms.
- **Real submission.** A valid form sends `POST` (create) or `PATCH` (edit) with `Authorization: Token <key>`, shows a spinner while waiting, then a confirmation dialog. Going back refreshes the list.
- **Extra: edit and delete.** The detail screen shows Edit and Delete only while logged in. Delete asks for confirmation.
- **Error handling.** `ApiException` carries the status code. Users see friendly messages instead of raw server bodies, `400` shows the field errors from DRF, and `401` clears the session and opens the login screen again.
- **List states.** Loading, error with a **Retry** button, empty message, and pull-to-refresh, all in one reusable `AsyncListView`.
- **JSON models** generated with `json_serializable` (`fieldRename: FieldRename.snake`).
- **CI/CD:** GitHub Actions with `very_good_workflows` and a release APK artifact.

## Architecture

```
Widgets (screens, forms)
   │  context.read / context.watch
   ▼
Provider ── ApiClient (HTTP, ApiException)   AuthState (token, login, logout)
   │                                              │
   ▼                                              ▼
Django REST Framework  /api/v1/...      Authorization: Token <key>
```

`ApiClient` and `AuthState` are created once in `main.dart` and injected with `MultiProvider`. Widgets never build HTTP requests themselves.

## API used by the app

Base URL: `--dart-define=API_BASE_URL=...` (default `http://10.0.2.2:8000`).

| Method | Path | Who |
|---|---|---|
| `GET` | `/api/v1/projects/`, `/experiences/`, `/achievements/` | Public |
| `POST` | same paths | Superuser (token) |
| `PATCH`, `DELETE` | `/api/v1/<section>/<id>/` | Superuser (token). `PATCH` on experiences and achievements is also allowed for an Editor with the change permission |
| `POST` | `/api/v1/auth/token/` | Public, exchanges username and password for a token |
| `POST` | `/api/v1/auth/logout/` | Token, revokes the token (204) |

A logged-in user without permission gets `403`, shown in the app as "You do not have permission to do this."

## Screenshots

| Wide screen | Narrow screen |
|---|---|
| ![Wide](docs/screenshots/wide.png) | ![Narrow](docs/screenshots/narrow.png) |

| Logout confirmation | Colored SnackBar | Tooltip |
|---|---|---|
| ![Dialog](docs/screenshots/dialog.png) | ![SnackBar](docs/screenshots/snackbar.png) | ![Tooltip](docs/screenshots/tooltip.png) |

## Project structure

```
.github/workflows/main.yaml        # CI (very_good_workflows) and APK build
lib/
├── main.dart                      # Entry point, MultiProvider, theme
├── config.dart                    # apiBaseUrl from --dart-define
├── models/
│   ├── item_homepage.dart         # Menu card data (color, destination, requiresAuth, action)
│   ├── project.dart               # @JsonSerializable Project   (+ project.g.dart, generated)
│   ├── experience.dart            # @JsonSerializable Experience (+ .g.dart)
│   ├── achievement.dart           # @JsonSerializable Achievement (+ .g.dart)
│   └── choices.dart               # Dropdown choices matching Django models.py
├── services/
│   ├── api_client.dart            # HTTP client, ApiException, CRUD for 3 sections
│   └── auth_state.dart            # ChangeNotifier holding the session token
├── screens/
│   ├── menu.dart                  # Home page
│   ├── login_screen.dart
│   ├── resource_list_screen.dart  # Generic list (FutureBuilder created in initState)
│   ├── resource_detail_screen.dart# Generic detail with Edit / Delete
│   ├── project_*.dart             # list, detail, form
│   ├── experience_*.dart          # list, detail, form
│   └── achievement_*.dart         # list, detail, form
├── utils/
│   └── form_validators.dart       # Pure validators and date formatting
└── widgets/
    ├── async_list_view.dart       # Loading / error + Retry / empty / refresh
    ├── api_error_handler.dart     # SnackBar messages and 401 re-login
    ├── auth_guard.dart            # ensureLoggedIn(context)
    ├── left_drawer.dart, info_card.dart, item_card.dart, welcome_header.dart
    ├── date_picker_field.dart, form_styles.dart
    ├── form_page_scaffold.dart    # Shared form skeleton with submit spinner
    └── summary_dialog.dart
test/                              # unit and widget tests (MockClient, no network)
docs/screenshots/                  # Images used in this README
```

`*.g.dart` files are generated and not committed (see [Getting started](#getting-started)). The tutorial calls the card widget `project_card.dart`; I kept `item_card.dart` because it serves every menu card.

## Design decisions

- **Separation of concerns.** `models/` holds data, `services/` holds networking and session state, `utils/` holds pure logic, `widgets/` holds reusable components, `screens/` composes pages.
- **No HTTP inside `build()`.** All requests live in `ApiClient`. List futures are created in `initState()` and replaced only on refresh.
- **One generic list and one generic detail screen.** Projects, experiences, and achievements differ only by a few small functions (how to load, what to show), so each section screen is about 20 lines.
- **Errors as exceptions.** `ApiClient` throws `ApiException(statusCode, body)` for every non-2xx response. `friendlyMessage` never exposes the raw body, which could be an HTML page or a stack trace when Django runs with `DEBUG=True`.
- **One place for 401 handling.** `handleApiError` shows the message, clears the session on 401, and opens the login screen.
- **Server-owned fields stay out of requests.** `id`, `star_count`, `is_ongoing`, and similar fields are marked `includeToJson: false`.
- **Dates stay as `yyyy-MM-dd` strings** in the models, exactly the format DRF reads and writes, so no timezone conversion can shift a date.
- **Choices mirror the backend.** `choices.dart` stores the values Django saves (`part-time`, `national`, ...) with display labels, in one file.
- **Token auth with 401 for stale tokens (backend).** `ApiTokenAuthentication` answers 401 for an unknown token; anonymous requests keep returning 403. See the limitations section for why this was needed.
- **Existing session-only decorators were kept, not removed.** They were a deliberate feature of the web API; token authentication was added next to session authentication instead.
- **Spinner stops before the success dialog**, so widget tests do not hang on an endless animation.
- **Controllers are disposed**, `context.mounted` is checked after every `await`, and public classes carry `///` doc comments.

## Form field mapping

Fields, choices, and maximum lengths were compared with `main/models.py` and the serializers.

| Form | Field | Django field | Input widget | Validation |
|---|---|---|---|---|
| Experience | Judul | `title` | `TextFormField` | required, max 255 |
| Experience | Deskripsi | `description` | `TextFormField` (5 lines) | required |
| Experience | Kategori | `category` | `DropdownButtonFormField` | `internship`, `research`, `volunteer`, `part-time`, `full-time`, `freelance` |
| Experience | Tanggal Mulai | `started_at` | `DatePickerField` | required |
| Experience | Masih berlangsung | (`ended_at` = null) | `SwitchListTile` | disables end date |
| Experience | Tanggal Selesai | `ended_at` | `DatePickerField` | required unless ongoing, not before start |
| Experience | URL Thumbnail | `thumbnail` | `TextFormField` | optional, `http(s)` |
| Achievement | Judul | `title` | `TextFormField` | required, max 255 |
| Achievement | Penyelenggara | `issuer` | `TextFormField` | required, max 255 |
| Achievement | Deskripsi | `description` | `TextFormField` | required |
| Achievement | Level | `level` | `DropdownButtonFormField` | `school`, `regional`, `national`, `international` |
| Achievement | Tanggal Pencapaian | `date_achieved` | `DatePickerField` | required, not in the future |
| Achievement | URL Sertifikat | `certificate_url` | `TextFormField` | optional, `http(s)` |
| Project | Title | `title` | `TextFormField` | required, max 100 |
| Project | Description | `description` | `TextFormField` | required |
| Project | Tech Stack | `tech_stack` | `TextFormField` | required, max 200 |
| Project | Project URL | `project_url` | `TextFormField` | required, `http(s)` |
| Project | Project Image URL | `project_image_url` | `TextFormField` | optional, `http(s)` |

## Getting started

**Prerequisites**
- Flutter **3.47.9** (the version pinned in CI) with its bundled Dart SDK. Developed with <<paste the output of `flutter --version`>>.
- Edge or Chrome to run on the web. An Android emulator is optional.
- The Django backend: either the deployed one above, or a local one (`python manage.py runserver` in the backend repository).

**1. Clone and install**
```bash
git clone https://github.com/KhanyfatulMuflikhat/myportofolio_mobile.git
cd myportofolio_mobile
flutter pub get
```

**2. Generate the JSON code** (required once, and after every model change; `*.g.dart` is not committed)
```bash
dart run build_runner build --delete-conflicting-outputs
```

**3. Run against a backend**

| Target | Command |
|---|---|
| Web, deployed backend | `flutter run -d chrome --dart-define=API_BASE_URL=https://khanyfatul-muflikhat-myportofolio.pws.cs.ui.ac.id` |
| Web, local backend | `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000` |
| Android emulator, local backend | `flutter run` (default `http://10.0.2.2:8000`) |

Use `-d edge` instead of `-d chrome` if you use Edge. To preview a phone layout without an emulator, resize the browser window to about 400 px wide.

**4. Backend setup (local)**
The backend needs `rest_framework.authtoken` and `corsheaders` installed and migrated (`pip install -r requirements.txt`, `python manage.py migrate`), plus a superuser (`python manage.py createsuperuser`) to log in from the app.

**Release APK against the deployed backend**
```bash
flutter build apk --release --dart-define=API_BASE_URL=https://khanyfatul-muflikhat-myportofolio.pws.cs.ui.ac.id
```
<<Keep this paragraph only if the workflow passes this define; otherwise the CI APK points to http://10.0.2.2:8000.>>

## CI/CD

Workflow: `.github/workflows/main.yaml`, run on pushes to `main` and on pull requests.

| Job | What it does |
|---|---|
| `build` | Reuses `VeryGoodOpenSource/very_good_workflows` (`flutter_package.yml@v2`): installs the pinned Flutter, runs `build_runner`, checks formatting, runs `flutter analyze`, runs the tests with coverage (`*.g.dart` excluded, `min_coverage: 0`). |
| `build_apk` | Runs only after `build` succeeds (`needs: build`). Installs Flutter, runs `pub get` and `build_runner`, builds `flutter build apk --release`, and uploads `app-release.apk` as the artifact **`app-release-apk`**. |

Flutter is pinned to **3.47.9** in both jobs so CI and my laptop analyze the same code. <<Download the latest artifact from the Actions tab: add a link to a green run here.>>

## Testing and code quality

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze    # expected: No issues found!
flutter test       # expected: All tests passed!
```
<<If very_good_analysis was adopted, add: "Lint rules: `very_good_analysis` (see `analysis_options.yaml`)." Otherwise delete this line.>>

No test touches the network. A `MockClient` (from `package:http/testing.dart`) replaces the real HTTP client through `test/test_helpers.dart`.

| File | What it covers |
|---|---|
| `test/api_client_test.dart` | GET parsing, defaults for missing fields, POST with token and without read-only fields, PATCH, DELETE, token login and logout, `ApiException` messages, `AuthState` |
| `test/experience_form_test.dart` | Create with date picker and token, edit sends PATCH, a 401 clears the session and opens login |
| `test/project_form_test.dart` | Validation, login guard, valid submission |
| `test/resource_screens_test.dart` | List loading, empty, error with Retry, item to detail, Edit/Delete hidden when logged out, delete through the API |
| `test/widget_test.dart` | Home page, SnackBar, Logout confirmation, login guards on the add cards |
| `test/form_validators_test.dart` | Required text, URL, end date, past-or-today date, date format |

Backend tests (`python manage.py test main`) cover token login and logout, token writes on all three sections, `401` for a stale token vs `403` for anonymous users, project PATCH and DELETE, and permissions per role. <<Add the number of backend tests that pass.>>

## Manual test checklist

| Check | Expected result |
|---|---|
| Open the app | Indigo AppBar with a menu icon, no red error screen |
| Width ≈ 400 px / ≥ 900 px | 3 columns / 7 columns, no overflow stripes |
| Tap a plain card | Floating SnackBar in the card's color |
| Logout, then Batal / Ya | Dialog; no SnackBar on Batal; red SnackBar on Ya |
| Open Projects / Experiences / Achievements while logged out | List from the server; pull down refreshes |
| Stop the backend, open a list | Error message and a Retry button; Retry works after restarting |
| Empty list | "No ... found." message |
| Tap an item | Detail with every field; no Edit or Delete icons |
| Tap an add card or drawer item while logged out | Login screen |
| Wrong password | SnackBar "Login failed (400)..." |
| Log in as the superuser | Back to the form; drawer shows Logout |
| Invalid input, press Simpan | Errors on the related fields, no request sent |
| Valid input, press Simpan | Spinner, then confirmation dialog; the new item is in the list and in Django `/admin/` |
| Log in as a regular user, press Simpan | "You do not have permission to do this." |
| Edit icon on a detail screen | Prefilled form; Simpan sends PATCH and the list updates |
| Delete icon | Confirmation, then the item disappears from the list |
| **401 test:** log in, delete the token in `/admin/` (Tokens), press Simpan | Session cleared, "Session expired" message, login screen opens |
| Logout from the card or drawer | Add screens ask for login again |
| Browser console | No errors |

## Known limitations

- **The token lives only in memory.** Closing the app means logging in again. Persisting it would need secure storage.
- **One token per user (DRF default).** Logging out on one device revokes the token for every device of that account.
- **Anonymous users get `403`, expired tokens get `401`.** DRF answers 403 when the first authenticator (session) has no `WWW-Authenticate` header, so a custom `ApiTokenAuthentication` was added to make stale tokens return 401 as the assignment expects. Anonymous behavior was kept at 403 so existing web tests do not change.
- **Edit and Delete are visible to every logged-in user.** The server enforces permissions, so a regular user only sees a "no permission" message.
- **Development-only settings.** `CORS_ALLOW_ALL_ORIGINS = True` on the backend and `usesCleartextTraffic="true"` on Android should be restricted for production.
- **Star toggling** (available in the web API) is not implemented in the app.
- **Home from the drawer stacks a new home page** (`pushReplacement`, as in the tutorial). `pushAndRemoveUntil` would clear the stack.
- **Raw `ApiException` text is not shown, but list errors are generic.** All non-400 errors map to a short message.
- **Tooltips in device emulation** need a long press; with a real mouse they work normally.
- **Profile data is hardcoded** in `menu.dart`.

## Weekly progress

| Week | Topic | Status |
|---|---|---|
| Tutorial 8 | Flutter basics: project structure, `menu.dart`, `InfoCard`, `ItemCard` | Done |
| Assignment 7 | Personal portfolio app: colored cards, SnackBar, modular refactor, extra features | Done |
| Tutorial 9 | Navigation, drawer, forms, input elements, refactor into `screens/` and `widgets/` | Done |
| Assignment 8 | Experience and Achievement forms, validation, date pickers, summary dialog | Done |
| Tutorial 10 | Token auth and CORS in Django, `json_serializable`, `ApiClient`, login, route guard, GitHub Actions | Done |
| Assignment 9 | Projects, Experiences, and Achievements integrated with the API: lists, details, authenticated POST/PATCH/DELETE, 401 handling, CI with APK artifact | Done |

## Reflective questions

### Tugas 7

1. **Widget tree and parent-child relationships.** In Flutter almost everything is a widget, and widgets are nested into a tree. The root wraps other widgets, which wrap others, down to leaves such as `Text` and `Icon`. A widget that wraps another is its parent, and the wrapped one is its child. The relationship does two jobs. Layout flows through it: the parent passes size constraints down, the child picks its size within them, and the parent decides its position. Inherited data such as `Theme` or `ScaffoldMessenger` also flows down, so any descendant can read it through its `BuildContext`. In this project the tree is roughly `MaterialApp` → `MyHomePage` → `Scaffold` → `SingleChildScrollView` → `Column` → (`Row` of `InfoCard`s, `WelcomeHeader`, `GridView` of `ItemCard`s).

2. **Widgets used and their functions.**
   - `MaterialApp`: the app root; sets the title, theme, and home page.
   - `Scaffold`: the page skeleton (AppBar and body) and the place where SnackBars appear.
   - `AppBar`: the top title bar.
   - `SingleChildScrollView`: makes the page scrollable so it never overflows.
   - `Padding`: adds space around its child.
   - `Column` and `Row`: lay out children vertically and horizontally.
   - `Expanded`: makes a child fill the free space in a `Row`, so the three `InfoCard`s have equal width.
   - `SizedBox`: adds empty space or fixes a size.
   - `LayoutBuilder`: reads the available width, used to choose the number of columns.
   - `GridView.count`: shows the `ItemCard`s in a grid.
   - `Card`: a container with elevation and rounded corners (`InfoCard`, `WelcomeHeader`).
   - `Container` and `Center`: padding and alignment inside a card.
   - `FittedBox`: scales card content down when it does not fit, preventing overflow.
   - `Material` and `InkWell`: the colored background and the ripple effect on tap.
   - `Tooltip`: shows a description above the card on hover or long press.
   - `Semantics`: tells screen readers the card is a button.
   - `Text` and `Icon`: display text and icons.
   - `CircleAvatar`: the round avatar with initials.
   - `AlertDialog`, `TextButton`, `FilledButton`: the Logout confirmation dialog and its Batal/Ya buttons.
   - `SnackBar` (shown through `ScaffoldMessenger`): the short notification at the bottom.
   - Custom widgets: `MyHomePage`, `InfoCard`, `ItemCard`, `WelcomeHeader`.

3. **`MaterialApp`.** It bundles what a Material Design app needs: the theme (`ThemeData`), the home page, navigation (`Navigator` and routes), localization, and the `ScaffoldMessenger` that SnackBars rely on. Without it, widgets like `Scaffold`, `AppBar`, or `Theme.of(context)` have no context to work with. That is why it is usually the root: every widget below it inherits the same theme and services. Here, the indigo theme with an amber secondary color is set once in `MaterialApp`.

4. **`StatelessWidget` vs `StatefulWidget`.** A `StatelessWidget` keeps no changing state; its appearance depends only on the data it was built with. A `StatefulWidget` has a separate `State` object that holds changing data, and calling `setState()` rebuilds the widget. Use `StatelessWidget` when the UI does not change through interaction, as on the home page (fixed identity, fixed menu, and dialogs/SnackBars managed by Flutter). Use `StatefulWidget` when data changes while the app runs, such as a counter, form input, a loading status, or data arriving from an API. A good rule is to start stateless and move to stateful only when something actually needs to change.

5. **`BuildContext`.** `BuildContext` marks a widget's position in the widget tree. With it, a widget can look upward to find ancestors, for example `Theme.of(context)` for theme colors, `ScaffoldMessenger.of(context)` to show a SnackBar, `Navigator.of(context)`, or `MediaQuery.of(context)` for the screen size. Flutter passes it into `build(BuildContext context)`, and we forward it to any helper that needs it. Because a context points to one specific position, it must come from the right place. In `ItemCard`, after awaiting the dialog we check `context.mounted` before showing the SnackBar, so we never use the context of a widget that has already left the tree.

6. **Hot reload vs hot restart.** Hot reload injects the updated code into the running Dart VM and rebuilds the widget tree, usually within a second, while keeping the app state. Hot restart reloads all the code and runs `main()` again, so the state is reset, but it is still faster than a full rebuild. Hot reload is not enough when we change `main()`, initial values of global or static variables, `initState`, or fundamentally change a class or enum. A full restart (stop, then `flutter run` again) is needed after changing dependencies in `pubspec.yaml`, adding plugins, changing assets, or changing native code such as `AndroidManifest.xml`.

### Tugas 8

*These answers describe the code as it was in Assignment 8. In Assignment 9 the Project form was moved onto the shared form scaffold and uses the theme color too.*

1. **`push`, `pushReplacement`, and `pop`.** Flutter's `Navigator` keeps pages as a stack. `Navigator.push()` puts a new page on top, so the previous page stays underneath and the user can come back with the Back button. `Navigator.pushReplacement()` swaps the page on top for a new one, so the replaced page is gone and cannot be returned to. `Navigator.pop()` removes the top page and reveals the one below. To open a form from an action card, I use `Navigator.push()`. `ItemCard` reads the card's `destination` builder and pushes it right after the SnackBar, so the Back button returns to the home page. The Home option in the drawer uses `pushReplacement()` to open `MyHomePage`. When a form is open, the drawer's Home replaces the form with the home page. It is not a perfect reset: if the form was opened from a card, the older home page is still in the stack, so Back from the new home page shows the older one. `pushAndRemoveUntil` would clear the stack, and I noted this under known limitations. For the drawer's form options, I call `pop()` first to close the drawer and then `push()` to open the form, so the drawer is not left open when the user comes back.

2. **`Scaffold`, `AppBar`, and `Drawer` for consistency.** `Scaffold` gives every page the same skeleton with named slots (`appBar`, `drawer`, `body`), so each page only fills them. The `AppBar` gives a consistent title bar and an automatic menu icon whenever a `drawer` exists, and the `LeftDrawer` is one shared widget, so the same navigation is available from the home page and from all form pages without repeating code. An example of the portfolio theme used on several pages is the indigo primary color. It is defined once in `MaterialApp` through `ColorScheme.fromSeed`, and the home page, the Experience form, and the Achievement form read it through `Theme.of(context).colorScheme.primary` for their `AppBar`. The drawer header uses the same color. If the theme changes, these pages change together. The one exception at the time was `project_form.dart`, which kept the tutorial's hardcoded `Colors.indigo`.

3. **Form layout, spacing, and scrolling.** A form is naturally a vertical list of fields, so each form is a `Column` with `crossAxisAlignment: CrossAxisAlignment.start`, which keeps labels and fields aligned to the left edge. Each field is wrapped by `Padding` (through the shared `paddedField` helper) so fields do not touch each other or the screen edge, and the Simpan button sits in a `SizedBox` with full width so it is easy to tap. When screen space is limited, such as a phone in portrait or with the keyboard open, the content is taller than the screen. `SingleChildScrollView` makes the whole form scrollable, so every field and the Simpan button stay reachable. Without it Flutter would show overflow stripes. `SafeArea` keeps the form out of system bars and notches, and `keyboardDismissBehavior: onDrag` lets the user close the keyboard by dragging. Because the spacing and scrolling are in shared helpers, all three forms behave the same.

4. **`GlobalKey<FormState>`, `validator`, and `validate()`.** Each form has a `GlobalKey<FormState>` attached to its `Form` widget. The key gives the code access to the `FormState` from outside the widget tree, for example from the Simpan button's handler, which is not inside any field. Each `TextFormField` has a `validator`, a function that receives the current text and returns an error message when the value is not acceptable, or `null` when it is fine. When Simpan is pressed, `_formKey.currentState!.validate()` runs every validator in the form, shows the returned messages under the matching fields, and returns `true` only if all of them returned `null`. The summary dialog is shown only in that case. An example of a rejected value is a title made only of spaces, such as `"   "`: it is not empty, but after `trim()` it has no content, so the form shows "Judul tidak boleh kosong!". Another is an end date earlier than the start date. Choosing an input type or keyboard alone is not enough, because it only helps the user and does not enforce anything. A URL keyboard still allows typing `abc`, pasting any text is possible, and a keyboard cannot know that the end date must not be before the start date, because that rule involves two fields. Validation is the only step that checks the values themselves, so it must run before the data is accepted.

### Tugas 9

1. **Why `@JsonSerializable(fieldRename: FieldRename.snake)` and `@JsonKey(includeToJson: false)` instead of raw maps.** A raw `Map<String, dynamic>` built in a widget is a set of untyped strings. A typo or a naming mismatch is not caught by the analyzer and only shows up at runtime, if at all. With a model class, Dart code uses `experience.startedAt` (checked by the compiler), and the generated code translates it to the `started_at` key that DRF expects, so the camelCase/snake_case conversion exists in exactly one place. A concrete bug this prevents in my Experience model: if a widget built `{'startedAt': ...}` by hand, DRF would not see `started_at`, and the request would fail with "This field is required" only when someone submits the form. With the model, the key cannot be misspelled. `includeToJson: false` solves the opposite problem. The server computes `id`, `star_count`, `is_starred`, `starred_by_names`, `category_display`, and `is_ongoing`. `is_ongoing` is derived from `ended_at`, so sending it back could create two sources of truth (for example `is_ongoing: true` together with an end date). Excluding these fields from `toJson()` means the app only sends what the user can actually edit, and the contract with the backend is explicit instead of relying on DRF quietly ignoring read-only fields. `@JsonKey(defaultValue: '')` on the optional project image also keeps parsing from crashing when the server sends `null`.

2. **Why the `Future` is created in `initState()`, and why `ApiClient` throws instead of returning null.** `build()` can run many times: on every `setState`, keyboard change, window resize, theme change, or parent rebuild. If the `Future` were created inside `build()`, each rebuild would send a new HTTP request, restart the `FutureBuilder` in the loading state (visible flicker), and a `setState` inside the callback could even cause a request loop. `initState()` runs once per screen, so the request is made once, and my `_reload()` replaces the future deliberately (on pull-to-refresh or Retry). For non-2xx responses, returning `null` throws away the information the app needs. A `401` should clear the session and open the login screen, a `403` should say "no permission", a `400` should list field errors, a `500` should say "server error", and a lost connection is something else again. `null` cannot tell these apart, and it is easy to confuse with "the list is empty", which would silently show "No projects found." for a failed request. An `ApiException` with the status code forces the caller to handle failure, reaches `FutureBuilder` as `snapshot.hasError`, and lets one handler (`handleApiError`) decide what to show.

3. **`SessionAuthentication` vs `TokenAuthentication`, and why both stay enabled.** Session authentication stores the login on the server and gives the browser a cookie, which the browser sends automatically with every request. Because the browser attaches the cookie by itself, a malicious site could trigger requests on the user's behalf, so Django needs CSRF protection (the `X-CSRFToken` header I used for the AJAX pages in Tutorial 7). Token authentication is different: the client asks for a token once with the username and password, stores it, and sends `Authorization: Token <key>` explicitly on each request. Nothing is sent automatically, so there is no CSRF problem, there is no cookie jar to manage on mobile, and it also works across origins (Flutter Web is served from another origin and needs CORS). A token can be revoked by deleting it, which is what logout does. The mobile app therefore uses tokens. Session authentication stays on because the Django website from Tutorials 4 to 7 still logs users in with cookies and calls the same API from its own pages; removing it would break the website. With both enabled, the same endpoint serves the browser (session and CSRF) and the app (token). Two details I ran into: the existing views had `@authentication_classes([SessionAuthentication])`, which overrides the global setting and ignored tokens, so I added token authentication to that list instead of deleting a deliberate feature; and DRF answers 403, not 401, for a bad token when the session authenticator comes first, so I added a small `ApiTokenAuthentication` class that raises 401 for an unknown token. This is what lets the app detect an expired session.

4. **The CI pipeline, and why `*.g.dart` is ignored.** The `build` job reuses `very_good_workflows` (`flutter_package.yml@v2`). On a clean runner it checks out the code, installs the pinned Flutter version, runs `flutter pub get`, runs my `setup` command (`build_runner`, which creates the generated files), checks that the code is formatted, runs `flutter analyze`, runs `flutter test` with coverage, and compares coverage with `min_coverage` (0 here, with `*.g.dart` excluded from the numbers). The `build_apk` job has `needs: build`, so it only runs if all of that passed. It sets up Flutter again, runs `pub get` and `build_runner`, builds `flutter build apk --release`, and uploads `app-release.apk` as the artifact `app-release-apk`, which is the "delivery" part of CI/CD. `*.g.dart` files are generated from the model classes, so they are build output, not source. Committing them creates noisy diffs, merge conflicts in generated code, and the risk that a generated file is out of date compared with its model. Because CI always runs `build_runner` before analyzing or building, the generated code is always fresh and in sync with the source, so it does not need to be in the repository. The price is that a fresh clone must run `build_runner` before `flutter run` or `flutter test`, which is why the README documents it, and the files are excluded in `analysis_options.yaml` because linting code that nobody writes by hand only adds noise.

## AI disclosure

**Tool (all assignments):** Claude (Anthropic) through claude.ai.

**Chat log:** [Log AI chat](https://claude.ai/share/af3724d2-c84b-424e-bb9b-411f4efa1cb3) <<regenerate the share link so it includes Tutorial 10 and Assignment 9>>

### Tugas 7

**Prompting strategy.** I pasted the tutorial and assignment text manually since the AI cannot open the PBP site. I asked for changes as code snippets with their location instead of whole files, and asked for granular conventional commits. When something broke, I pasted the exact error output or file contents so the AI would not guess. 

**AI-assisted parts**
- Splitting the code into `models/` and `widgets/`, with doc comments.
- Ideas and draft code for the extra features: Logout dialog, colored SnackBar, Tooltip/Semantics, `InfoCard` icons, responsive grid, `WelcomeHeader`.
- Draft widget tests, and diagnosing errors from `flutter analyze`, `flutter test`, and the browser console.
- A draft of the README and reflective answers.

**Manual parts**
- Typing in and adjusting all the code, and filling in my identity and tooltip texts.
- Running `dart format`, `flutter analyze`, `flutter test`, and testing in Edge (wide and narrow, resizing, hover, dialog, SnackBar).
- Fixing copy errors, taking screenshots, and all Git work.

**Critical reflection and AI limitations**
- The test instructions were confusing. I was told to "add a second test", but the default counter test was still in the file, so `flutter test` failed. I had to read the failure output to understand it.
- The AI-drafted `ItemCard` layout overflowed at small sizes. Neither the analyzer nor the tests caught it. Only dragging the browser window and reading the console found it, and I fixed it with `FittedBox` and `maxLines: 2`.
- When tooltips behaved inconsistently in phone emulation, I traced it to touch-input emulation rather than a code bug, and moved the tooltip above the card so it no longer covers the label.
- I evaluated the AI's feature ideas instead of accepting all of them. The Logout confirmation delays the SnackBar, so I documented it as intentional behavior.

### Tugas 8 

**Prompting strategy.** Same manual workflow as Tugas 7: I pasted the Tutorial 9 and Assignment 8 text, asked for step-by-step commit messages, and pasted exact errors when something failed. I also asked for design opinions, for example whether to add a second form or a shared-widget refactor and whether to polish the design or finish the documentation first given the deadline.

**AI-assisted parts**
- Adapting Tutorial 9 to my project: drawer, project form, and navigation through a `destination` builder in `ItemHomepage` instead of checking button names.
- Draft of the Experience form, `DatePickerField`, and `FormValidators`.
- Draft of the extra Achievement form and the shared form helpers (`formDecoration`, `paddedField`, `FormPageScaffold`, `showSummaryDialog`).
- Diagnosing the failing test output.
- Drafts of the README and the Individual Assignment 8 reflective answers, which I checked against my code.

**Manual parts**
- Typing in and adjusting all the code.
- Running `dart format`, `flutter analyze`, and `flutter test`, and testing in Edge: opening forms from cards and the drawer, valid and invalid input, date pickers, narrow and short windows, and Home from the drawer.
- Moving files through VS Code so imports updated, taking screenshots, and all Git work.

**Critical reflection and AI limitations**
- The AI-written widget test for the Experience form failed on the first run. It tapped the date field after scrolling, so the tap missed and the date picker never opened, and the next step could not find its OK button. I read the failure output, understood it was a test problem and not an app bug, and fixed the test by waiting for the scroll to finish and by finding the picker's buttons by widget type instead of by text.
- Reading my own answer about `pushReplacement`, I noticed that Home from a form opened via a card leaves an older home page in the stack. I documented it as a known limitation instead of hiding it.
- `project_form.dart` followed the tutorial's layout at that point (hardcoded color, its own button style). I left it unchanged to avoid altering the Tutorial 9 result, and documented the inconsistency. It was moved onto the shared scaffold in Assignment 9.

### Tugas 9 

**Prompting strategy.** I pasted the Tutorial 10 and Assignment 9 text and the grading rubric. I asked for two separate step lists (Django and Flutter), granular conventional commits on a feature branch, and I pasted full error output each time something failed. I also asked for opinions before big decisions, for example whether to remove a decorator from the backend views and whether to adopt a stricter linter.

**AI-assisted parts**
- Backend: token authentication and CORS settings, `api_logout`, the `Project` model, serializer, permission, endpoints, `ApiTokenAuthentication`, and backend tests.
- Flutter: `@JsonSerializable` models, the extended `ApiClient`, `AuthState`, `LoginScreen`, `ensureLoggedIn`, the generic list and detail screens, `AsyncListView`, the shared error handler, the form refactor for create and edit, `MockClient` tests, and the GitHub Actions workflow.
- Drafts of this README and the Assignment 9 answers, which I checked against the code and the backend.

**Manual parts**
- Typing in and adjusting all the code in both repositories, and uploading my real files so the AI could work from them.
- Checking the deployed PWS backend with `Invoke-RestMethod` (projects endpoint, token endpoint), creating the superuser and sample data there, and pushing to PWS.
- Running the Django and Flutter test suites, `dart format`, and `flutter analyze`.
- End-to-end testing in the browser against the real backend, including the 401 test (deleting my token in Django admin and then submitting a form).
- Pinning the Flutter version in CI, fixing the CI failures, taking screenshots, and all Git work.

**Critical reflection and AI limitations**
- **Wrong permission class.** The AI-written `ProjectPermission` referred to `SAFE_METHODS` as an attribute of another permission class. Five `ProjectAPITest` tests failed with `AttributeError`. I read the traceback, and the fix was to use the imported `SAFE_METHODS` and inherit from `BasePermission`. Without the tests I would have deployed a broken endpoint.
- **Proposed removing a deliberate feature.** When I showed `api_views.py`, the AI first suggested deleting every `@authentication_classes([SessionAuthentication])` line so tokens would work. I questioned it, because those decorators were intentional (session and CSRF for the web pages). The corrected approach keeps them and adds token authentication to the list.
- **403 vs 401.** I noticed that a bad token returned `403`, but the assignment says the app must handle `401`. The cause is DRF's authenticator order, and the fix is the custom `ApiTokenAuthentication`, which I covered with tests.
- **Guessed choices.** The forms from Assignment 8 used guessed dropdown values and length limits. I only found out when I sent `models.py` (see the correction in Tugas 8).
- **Tests that hang on spinners.** The first version of the "valid input posts" widget test used `pumpAndSettle`, which never finishes while a `CircularProgressIndicator` is spinning, so it timed out. I changed it to bounded `pump` calls, and the final form code stops the spinner before showing the dialog.
- **Unpinned Flutter in CI.** The first workflow used the `stable` channel, which can move to a version with different lints and import rules, and CI failed in ways it did not on my laptop. I pinned Flutter to 3.47.9 in both jobs. <<Describe the actual CI errors you hit, for example formatting, analyzer, or test failures.>>
- **Broken config the AI did not notice at first.** `analysis_options.yaml` had a mis-indented `"**/*.g.dart"` entry and a duplicated `linux/**`. It was only spotted when I uploaded the file.
- **Code that nobody has run.** The AI cannot run Flutter or Django, so every generated file was untested until I ran it. Passing the analyzer and the tests is the real check, not the AI's confidence. <<Add any failures you hit when running the Assignment 9 tests, and how you fixed them.>>
- **Deployment checks were mine.** I mistyped the API URL twice (`https://` twice and a double slash) while testing the deployed backend and later sent placeholder text as credentials. Reading the response bodies myself (`[]` and "Unable to log in") is what showed the deployment was healthy.

## Course context

Course project for PBP Gasal 2026/2027, Fasilkom UI.