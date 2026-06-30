---

<h1 align="center">✅ Task Manager App</h1>

A complete **Task & Project Management Application** built using **Flutter** with a **Supabase backend**.
This project provides a simple and clean way to organize work into projects and tasks, with authentication, real-time-ready data, and a fully reusable Cubit-driven UI.

## ✨ Features

- **Authentication**: Sign up, login, logout, session persistence (access/refresh tokens)
- **Projects**: Create, list, and track projects with status (`active`, `archived`, `completed`)
- **Tasks**: Create tasks per project, mark as done, track priority (`low`, `medium`, `high`) and status (`pending`, `in_progress`, `done`)
- **Dashboard Stats**: Live counters for total projects, total tasks, and completed tasks
- **Project Details**: Per-project task list with stats (total / done / in progress / pending)
- **Quick Add**: One-tap project creation dialog with status & description
- **Session Handling**: Automatic access-token refresh on expiry, with graceful fallback to Login
- **Local Caching**: Session and user info persisted with `SharedPreferences`
- **Toast Notifications** for success/error feedback across all flows

---

## 🏛️ Architecture Pattern

This project follows **Clean Architecture (simplified)** with a **Feature-based folder structure**, ensuring scalability, testability, and separation of concerns.

- **Core Layer**
  Contains shared utilities, caching, network configuration (Dio + interceptors), validators, and reusable widgets.

- **Features Layer**
  Each feature (`auth`, `home`) is an independent module with its own `data` (models + repo) and `presentation` (views + cubit) layers.

- **State Management**
  Implemented using **Cubit** from `flutter_bloc` for predictable, testable state management — every async action emits `Loading → Success/Failure`.

- **Networking**
  Talks directly to **Supabase REST** (`/rest/v1/`) and **Supabase Auth** (`/auth/v1/`) via a single `Dio`-based `ApiHelper`, instead of the Supabase SDK — giving full control over headers, RLS-aware requests, and token refresh.

- **Navigation**
  Handled using **GoRouter**, located inside `core/helper/app_router.dart`.

---

## 📂 Project Structure

```bash

lib/
├── core/
│   ├── cache/                 # Local storage (SharedPreferences) + in-memory session cache
│   ├── helper/                # Router, responsive helpers, form validators
│   ├── network/                # ApiHelper (Dio), ApiResponse, endpoints
│   ├── utils/                 # Colors, text styles, icons, toast
│   └── widgets/               # Reusable shared widgets (button, text field)
│
├── features/
│   ├── auth/                  # Login, Register, session management
│   │   ├── cubit/             # LoginCubit, RegisterCubit
│   │   ├── data/               # AuthModel, AuthRepo + implementation
│   │   └── views/              # Login/Register screens & widgets
│   │
│   └── home/                  # Projects & Tasks
│       ├── cubit/              # ProjectsCubit, TasksCubit
│       ├── data/                # ProjectModel, TaskModel, ProfileModel + repos
│       └── views/               # Home screen, Project Details, shared widgets
│
└── main.dart                  # Entry point

```
---

## 🛠️ Technologies Used

### 📱 Flutter & Dart
- Flutter SDK (3.x)
- Dart

### 🚀 State Management
- **Cubit** (`flutter_bloc`)

### 🌐 Networking & APIs
- **Dio** for API requests
- **Dartz** for functional error handling (`Either<String, T>`)

### 🗄️ Backend
- **Supabase** (PostgreSQL + Auth + Row Level Security + REST API)

### 🔒 Storage
- **shared_preferences** (session & user info persistence)

### 🧭 Navigation
- **go_router**

### 🎨 UI & UX
- **flutter_svg** (SVG assets)
- **fluttertoast** (toast messages)
- **loading_animation_widget** (button/loading states)

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  dio: ^5.8.0+1
  dartz: ^0.10.1
  flutter_bloc: ^9.1.1
  go_router: ^16.1.0
  shared_preferences: ^2.5.3
  flutter_svg: ^2.0.10+1
  fluttertoast: ^8.2.12
  loading_animation_widget: ^1.2.1
  meta: ^1.15.0
```
---

## 🗄️ Backend Schema (Supabase)

The app talks to three main tables, all protected with Row Level Security so every user only sees their own data:

- **profiles** — auto-created on signup (`id`, `name`, `email`, `avatar_url`)
- **projects** — `id`, `user_id`, `title`, `description`, `status` (`active` | `archived` | `completed`)
- **tasks** — `id`, `project_id`, `user_id`, `title`, `description`, `status` (`pending` | `in_progress` | `done`), `priority` (`low` | `medium` | `high`), `due_date`

Migrations and RLS policies live in the companion `supabase_backend` package (`supabase/migrations/001_initial_schema.sql`).

---

## 🚀 Getting Started

Follow these steps to run the project locally:

### 1️⃣ Prerequisites
Make sure you have the following installed on your system:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x recommended)
- [Dart](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) or [Xcode](https://developer.apple.com/xcode/) (for iOS)
- Emulator / Physical Device
- A Supabase project (free tier is enough)

---

### 2️⃣ Clone the repository
```bash
git clone https://github.com/your-username/task-manager-app.git
```

### 3️⃣ Navigate to the project folder
```bash
cd task-manager-app
```

### 4️⃣ Install dependencies
```bash
flutter pub get
```

### 5️⃣ Configure Supabase
1. Create a project at [supabase.com](https://supabase.com)
2. Run `supabase/migrations/001_initial_schema.sql` from the Supabase SQL Editor
3. Copy your **Project URL** and **Anon Key** from `Project Settings → API`
4. Update `lib/core/network/end_points.dart`:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_URL';
   static const String supabaseAnonKey = 'YOUR_ANON_KEY';
   ```

### 6️⃣ Run the app
```bash
flutter run
```

### 7️⃣ Build APK / IPA (Optional)
```bash
flutter build apk --release
```

---

## 🔭 Roadmap

- [ ] Edit & delete UI for Projects and Tasks (backend/cubit logic already implemented)
- [ ] Shared `EmptyState` / `ErrorState` / `LoadingState` widgets in `core/widgets`
- [ ] Due-date reminders / notifications
- [ ] Dark mode
