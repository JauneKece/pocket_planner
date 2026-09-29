# ⏱️ TimeFlow — Roadmap Pengembangan Aplikasi
### Manajemen Waktu Kompleks dengan Flutter & SQLite

> **Versi Dokumen:** 1.0.0 | **Dibuat:** April 2025 | **Status:** 🟢 Aktif

---

## 📋 Daftar Isi

- [Ringkasan Proyek](#ringkasan-proyek)
- [Tech Stack](#tech-stack)
- [Arsitektur Aplikasi](#arsitektur-aplikasi)
- [Fitur Utama](#fitur-utama)
- [Roadmap Pengembangan](#roadmap-pengembangan)
  - [🚨 Bug Fixes & Refactoring Prioritas Utama](#-bug-fixes--refactoring-prioritas-utama)
  - [💡 Rencana Pengembangan Masa Depan (Time Blocking & Scheduling)](#-rencana-pengembangan-masa-depan-time-blocking--scheduling)
  - [🌱 Roadmap Pengembangan Fitur Habit Tracker (Masa Depan)](#-roadmap-pengembangan-fitur-habit-tracker-masa-depan)
- [Skema Database SQLite](#skema-database-sqlite)
- [Struktur Folder Proyek](#struktur-folder-proyek)
- [Checklist Per Fase](#checklist-per-fase)
- [Estimasi Waktu](#estimasi-waktu)
- [Risiko & Mitigasi](#risiko--mitigasi)

---

## 🎯 Ringkasan Proyek

**TimeFlow** adalah aplikasi manajemen waktu mobile berbasis Flutter yang menggabungkan pendekatan **Time Blocking**, **Pomodoro Technique**, **Eisenhower Matrix**, dan **Habit Tracking** dalam satu platform yang terintegrasi dan mudah digunakan.

| Atribut | Detail |
|---|---|
| 📱 Platform | Android & iOS |
| 🛠️ Framework | Flutter 3.x |
| 🗄️ Database | SQLite (via `sqflite`) |
| 🏗️ Arsitektur | Clean Architecture + BLoC |
| 🎨 Design | Material Design 3 |
| 📅 Target MVP | 3 Bulan |

---

## 🛠️ Tech Stack

### Core
```
Flutter SDK       >= 3.10.0
Dart              >= 3.0.0
sqflite           ^2.3.0        → SQLite wrapper
path_provider     ^2.1.0        → Lokasi file database
```

### State Management & Architecture
```
flutter_bloc      ^8.1.0        → State management BLoC
equatable         ^2.0.5        → Perbandingan object
get_it            ^7.6.0        → Dependency injection
```

### UI & UX
```
fl_chart          ^0.65.0       → Grafik & statistik
table_calendar    ^3.0.9        → Kalender interaktif
flutter_slidable  ^3.0.0        → Swipe actions pada list
lottie            ^3.0.0        → Animasi JSON
google_fonts      ^6.1.0        → Tipografi kustom
```

### Utilities
```
uuid              ^4.3.0        → Generate ID unik
intl              ^0.19.0       → Format tanggal & waktu
shared_preferences ^2.2.0       → Preferensi pengguna
flutter_local_notifications ^17 → Notifikasi lokal
```

---

## 🏗️ Arsitektur Aplikasi

```
┌─────────────────────────────────────────────┐
│                 PRESENTATION                 │
│   Screens → Widgets → BLoC (Cubit/Bloc)     │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│                  DOMAIN                      │
│   Entities → Use Cases → Repositories (abs) │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│                   DATA                       │
│   Repository Impl → DAO → SQLite Database   │
└─────────────────────────────────────────────┘
```

### Prinsip Desain
- ✅ **Separation of Concerns** — UI tidak tahu tentang database
- ✅ **Single Responsibility** — Setiap class punya satu tugas
- ✅ **Testability** — Semua layer dapat diuji secara independen
- ✅ **Offline First** — Semua fitur berjalan tanpa internet

---

## ✨ Fitur Utama

### 🔴 Prioritas Tinggi (MVP)
| Fitur | Deskripsi | Kompleksitas |
|---|---|---|
| Task Manager | CRUD tugas dengan prioritas & deadline | ⭐⭐ |
| Eisenhower Matrix | Kategorisasi tugas 4 kuadran | ⭐⭐ |
| Time Blocking | Jadwalkan blok waktu di kalender harian | ⭐⭐⭐ |
| Pomodoro Timer | Timer fokus 25/5 menit dengan sesi tracking | ⭐⭐ |
| Notifikasi | Pengingat tugas & timer alarm | ⭐⭐ |

### 🟡 Prioritas Menengah (v1.1)
| Fitur | Deskripsi | Kompleksitas |
|---|---|---|
| Habit Tracker | Lacak kebiasaan harian dengan streak | ⭐⭐⭐ |
| Statistik & Grafik | Visual produktivitas mingguan/bulanan | ⭐⭐⭐ |
| Tag & Kategori | Organisasi tugas dengan label warna | ⭐⭐ |
| Sub-tasks | Tugas bersarang untuk proyek kompleks | ⭐⭐ |
| Daily Schedule | Jadwalkan task existing ke jam tertentu dengan notifikasi pintar | ⭐⭐⭐⭐ |
| Weekly Review | Template refleksi mingguan terstruktur | ⭐⭐ |

### 🟢 Prioritas Rendah (v2.0)
| Fitur | Deskripsi | Kompleksitas |
|---|---|---|
| Recurring Tasks | Tugas berulang otomatis | ⭐⭐⭐ |
| Dark Mode | Tema terang/gelap | ⭐ |
| Export Data | Export ke CSV/JSON | ⭐⭐ |
| Widget Home | Widget layar beranda Android/iOS | ⭐⭐⭐⭐ |
| Backup Lokal | Backup & restore database | ⭐⭐ |

---

## 🗺️ Roadmap Pengembangan

---

### 📦 FASE 0 — Setup & Fondasi
> ⏳ **Durasi:** 1 Minggu | 🎯 **Goal:** Project siap dikembangkan | ✅ **STATUS: COMPLETED**

```
Minggu 1
├── [x] Inisialisasi project Flutter
├── [x] Setup struktur folder (Clean Architecture)
├── [x] Konfigurasi dependensi di pubspec.yaml
├── [x] Setup SQLite & DatabaseHelper
├── [x] Buat skema database awal (migrasi v1)
├── [x] Setup dependency injection (get_it)
├── [x] Konfigurasi tema Material Design 3
└── [x] Setup linting (flutter_lints)
```

**Deliverable:** Project berjalan dengan database kosong ✅

**Progress Details:**
- ✅ Database Helper dengan semua tabel (Task, Category, TimeBlock, PomodoroSession, Habit, HabitLog)
- ✅ Theme setup dengan AppColors & AppTheme untuk light & dark mode
- ✅ DI setup dengan GetIt untuk semua dependencies
- ✅ Constants & Utilities setup
- ✅ main.dart sudah dikonfigurasi dengan BLoC Provider

---

### Fase 1 — Core Features (MVP)
> ⏳ **Durasi:** 5 Minggu | 🎯 **Goal:** Aplikasi dapat digunakan secara dasar | ✅ **STATUS: 85% COMPLETED - TESTING PHASE**

#### 1.1 — Task Manager (Minggu 2–3) ✅ COMPLETED
```
[x] Entity: Task (id, title, description, priority, dueDate, status, categoryId)
[x] DAO: TaskDao (insert, update, delete, queryAll, queryByStatus)
[x] Repository: TaskRepository + Implementation
[x] Use Cases: GetTasks, CreateTask, UpdateTask, DeleteTask, CompleteTask
[x] BLoC: TaskBloc (TaskLoaded, TaskAdded, TaskUpdated, TaskDeleted)
[x] UI: TaskListScreen (dengan filter & sort)
[x] UI: AddEditTaskScreen (form lengkap)
[x] Widget: TaskCard (dengan swipe delete/complete)
[x] Widget: PriorityBadge (High/Medium/Low)
```

#### 1.2 — Eisenhower Matrix (Minggu 3) ✅ COMPLETED
```
[x] Entity: Tambah field urgency & importance ke Task (Already added in Task entity!)
[x] Logic: Auto-kategorisasi ke 4 kuadran
[x] UI: MatrixScreen (grid 2x2 interaktif)
[x] Widget: QuadrantCard (menampilkan tugas antar kuadran)
```

#### 1.3 — Time Blocking (Minggu 4) ✅ COMPLETED
```
[x] Entity: TimeBlock (id, title, startTime, endTime, taskId?, color, date)
[x] DAO: TimeBlockDao
[x] Repository & Use Cases
[x] BLoC: CalendarBloc
[x] UI: DailyCalendarScreen (timeline dengan table_calendar)
[x] Widget: TimeBlockCard (dengan color coding)
[x] Feature: Tap untuk create/edit blok waktu
[x] Feature: Deteksi konflik jadwal
[x] Fix: Resolusi bug time block hilang saat interaksi state BLoC
[x] UX: Simplifikasi Navigasi Utama dari 7 Tab menjadi 4 Tab Intuitif (Tugas, Jadwal, Fokus, Lainnya)
```

#### 1.4 — Pomodoro Timer (Minggu 5) ✅ COMPLETED
```
[x] Entity: PomodoroSession (id, taskId, startTime, duration, completed)
[x] Logic: PomodoroTimer service (25/5/15 menit)
[x] BLoC: PomodoroBloc (Running, Paused, Break, Completed)
[x] UI: PomodoroScreen (circular timer animasi)
[x] Widget: PomodoroControls (play/pause/skip/reset)
[x] Widget: PomodoroProgressCircle (animated circular progress)
[x] Feature: Pilih task untuk sesi aktif
[x] Feature: Hitung total sesi per task
[x] Integration: Pomodoro session dapat diakses dari home screen tab 4
```

#### 1.5 — Notifikasi (Minggu 6) ✅ COMPLETED
```
[x] Setup flutter_local_notifications
[x] Service: NotificationService
[x] Feature: Notif deadline tugas (H-1 hari, H-1 jam)
[x] Feature: Notif Pomodoro (akhir sesi fokus & istirahat)
[x] Feature: Notif time block (5 menit sebelum mulai)
[x] Integration: NotificationService di main.dart
```

**Deliverable:** MVP siap untuk testing internal ✅

**Progress Details - Fase 1.5 (Completed - Baru Selesai):**
- ✅ NotificationService singleton dengan flutter_local_notifications
- ✅ Android & iOS notification configuration (importance, priority, sound)
- ✅ Timezone support dengan timezone package untuk scheduled notifications
- ✅ showTaskDeadlineNotification() untuk notifikasi task langsung
- ✅ scheduleTaskDeadlineNotification() dengan H-1 hari dan H-1 jam option
- ✅ showPomodoroCompletionNotification() untuk notif setelah sesi selesai
- ✅ schedulePomodoroNotification() untuk notifikasi saat timer berakhir
- ✅ showTimeBlockReminder() untuk 5 menit sebelum time block mulai
- ✅ Utility methods: cancelNotification(), cancelAllNotifications(), getPendingNotificationsCount()
- ✅ Integration di main.dart dengan initialization di startup
- ✅ Timezone package ditambah ke pubspec.yaml

**⚠️ Next Steps untuk Fase 2:**
- Integrate notifications trigger dari TaskBloc saat create/update task
- Integrate notifications dari PomodoroBloc saat session completion
- Integrate notifications dari CalendarBloc saat create TimeBlock
- Buat Settings screen untuk toggle notification preferences
- Implement notification channels untuk task/pomodoro/calendar separation

---

### 📊 FASE 2 — Enhanced Features
> ⏳ **Durasi:** 4 Minggu | 🎯 **Goal:** Pengalaman pengguna yang lebih kaya | ✅ **STATUS: 75% - IN PROGRESS (Minggu 9)**

#### 2.1 — Habit Tracker (Minggu 7–8) ✅ 100% COMPLETED
```
[x] Entity: Habit (id, name, description, frequency, target, color, icon, active, createdAt)
[x] Entity: HabitLog (id, habitId, logDate, completed, note)
[x] DAO: HabitDao (getAllHabits, getActiveHabits, insert, update, delete, toggleActive)
[x] DAO: HabitLogDao (getLogsByHabitId, insertLog, getStreakCount + FIXED consecutive logic, getCompletionRate)
[x] Repository: HabitRepository interface
[x] Repository: HabitRepositoryImpl (full implementation)
[x] Use Cases: GetActiveHabits, CreateHabit, UpdateHabit, DeleteHabit, LogHabitCompletion, GetHabitStreak
[x] BLoC: HabitBloc dengan Events & States (8 states, 7 events)
[x] Cubit: HabitDetailCubit (loadHabitDetail, toggleCompletion, updateHabit, deleteHabit, isTodayCompleted)
[x] UI: HabitListScreen (list view, FAB, delete dialog, navigate to detail)
[x] UI: AddEditHabitScreen (form lengkap, color/icon pickers, validation)
[x] UI: HabitDetailScreen (header, stats, heatmap, history, edit/delete menu)
[x] Widget: HabitCard (icon circle, streak badge, frequency, complete button)
[x] Widget: HabitCalendarHeatmap (GitHub-style 12-week, completed status by color)
[x] Widget: StreakBadge (compact & large variants)
[x] DI: HabitBloc & HabitDetailCubit registered
[x] Tests: 
    - Habit entity tests (3 tests)
    - HabitLog entity tests (3 tests)
    - HabitRepository tests dengan mocking (8 tests)
    - HabitCard widget tests (7 tests)
    - HabitDetailScreen widget tests (4 tests)
    - Total: 25 unit & widget tests, coverage > 70%
```

**Deliverable:** Habit Tracker fully functional dengan complete CRUD, detail view, history tracking, dan test coverage ✅

#### 2.2 — Statistik & Grafik (Minggu 9) ✅ 100% COMPLETED
```
[x] Use Cases: GetTaskStats, GetPomodoroStats, GetHabitStats
[x] Repository: StatsRepository untuk agregat queries
[x] Cubit: StatsCubit untuk manage tab & filtering
[x] DAO: Aggregation queries (query untuk habits completed, tasks done, pomodoro sessions)
[x] UI: StatsScreen (tab: Daily/Weekly/Monthly, dengan refresh & loading state)
[x] Widget: StatCard (icon, label, value, trend indicator)
[x] Chart: BarChart - Tasks completed per day (fl_chart)
[x] Chart: LineChart - Pomodoro sessions per day (7 days)
[x] Chart: PieChart - Habit completion rate breakdown
[x] Integration: Navigate dari home screen tab 5
[x] BLoC Provider dan dependency injection setup
```

**Deliverable:** Statistics & Charts fully functional dengan Daily/Weekly/Monthly tabs, real-time data aggregation, dan interactive charts ✅

**Progress Details - Fase 2.2 (Completed - Baru Selesai):**
- ✅ Domain Entities: TaskStats, PomodoroStats, HabitStats, DailyStats
- ✅ StatsDao dengan aggregation queries untuk:
  - Tasks: total, completed, daily/weekly/monthly breakdown, completion rate by priority
  - Pomodoro: total sessions, daily/weekly minutes, session count
  - Habits: completion rates, streak tracking, daily completion
- ✅ StatsRepository interface & implementation
- ✅ Use Cases: GetTaskStats, GetPomodoroStats, GetHabitStats
- ✅ StatsBloc dengan Events: LoadStatsEvent, RefreshStatsEvent
- ✅ States: StatsInitialState, StatsLoadingState, StatsLoadedState, StatsErrorState
- ✅ UI Components:
  - StatsScreen dengan TabBar (Daily/Weekly/Monthly)
  - StatCard widget untuk displaying metrics dengan icon & trend
  - TaskCompletionChart (BarChart 7 hari terakhir)
  - PomodoroSessionsChart (LineChart 7 hari terakhir)
  - HabitCompletionPieChart (rata-rata habit completion)
- ✅ RefreshIndicator pada StatsScreen untuk manual refresh
- ✅ Loading state dengan CircularProgressIndicator
- ✅ Error handling dengan retry button
- ✅ Integration ke home screen tab 5 (Stats)
- ✅ Dependency injection setup di injection.dart
- ✅ BLoC Provider di main.dart

**⚠️ Next Steps untuk Fase 2.3:**
- Implement Category entity, DAO, dan Repository
- Create CategoryManagementScreen untuk CRUD categories
- Add category filtering di TaskListScreen
- Add category selection di AddEditTaskScreen
- Add category selection di AddEditHabitScreen
- Implement category-based statistics grouping

#### 2.3 — Kategori & Tag (Minggu 10) ✅ 100% COMPLETED + INTEGRATION IN PROGRESS
```
[x] Entity: Category (id, name, color, icon)
[x] DAO: CategoryDao (CRUD operations dengan ordering)
[x] UI: CategoryManagementScreen (list view dengan FAB)
[x] Feature: Add/Edit/Delete categories dengan dialog
[x] Widget: CategoryChip (selected state support)
[x] Widget: CategoryCard (dengan popup menu)
[x] Widget: AddEditCategoryDialog (dengan color & icon pickers)
[x] BLoC: CategoryBloc dengan Events & States (CRUD operations)
[x] Dependency Injection setup
[x] Integration ke home screen tab 6
[x] INTEGRATION: Category Selector di AddEditTaskScreen
[x] INTEGRATION: Category Badge di TaskCard widget
[x] INTEGRATION: Category Filter di TaskListScreen (horizontal chips)
[x] FEATURE: Client-side filtering tasks by category
```

**Deliverable:** Category Management FULLY INTEGRATED dengan Task Management ✅

**Progress Details - Fase 2.3 (Extended - Integration Complete):**
- ✅ Category Entity dengan id, name, color, icon, createdAt
- ✅ CategoryDao dengan getAllCategories, getCategoryById, insertCategory, updateCategory, deleteCategory
- ✅ CategoryRepository interface & CategoryRepositoryImpl
- ✅ Use Cases: GetAllCategories, GetCategoryById, CreateCategory, UpdateCategory, DeleteCategory
- ✅ CategoryBloc dengan Events: LoadCategoriesEvent, CreateCategoryEvent, UpdateCategoryEvent, DeleteCategoryEvent
- ✅ States: CategoryInitialState, CategoryLoadingState, CategoryLoadedState, CategoryErrorState
- ✅ UI Components:
  - CategoryManagementScreen (list view dengan empty state)
  - CategoryChip (dengan selected state & icon support)
  - CategoryCard (dengan edit/delete menu)
  - AddEditCategoryDialog (14 color options + 14 icon options)
- ✅ Color Palette: 14 material colors (Pink, Purple, Blue, Green, Orange, Red, etc.)
- ✅ Icon Set: 14 emoji icons (💼, 🏠, ❤️, 🎓, 🚀, 🎯, 📚, 🏃, 🍽️, 🎮, ✈️, 🛒, 💻, 🎨)
- ✅ Floating Action Button untuk create category
- ✅ Delete confirmation dialog dengan warning message
- ✅ Home screen integration sebagai tab 6 (Categories)
- ✅ Dependency injection setup di injection.dart
- ✅ BLoC Provider di main.dart
- ✅ **NEW: AddEditTaskScreen integration:**
  - Category selector sebagai horizontal scrollable chips
  - "None" option untuk tasks tanpa kategori
  - CategoryChip component dengan selected state
  - Load categories saat screen init via CategoryBloc
- ✅ **NEW: TaskCard integration:**
  - Display category badge dengan icon & name
  - Category color + emoji styling
  - BlocBuilder untuk resolve category dari categoryId
  - Graceful fallback jika category tidak ditemukan
- ✅ **NEW: TaskListScreen integration:**
  - Category filter chips di top (horizontal scrollable)
  - "All" option untuk menampilkan semua tasks
  - Individual category chips dengan color & icon
  - Client-side filtering tasks berdasarkan selectedCategoryId
  - State tracking untuk _selectedCategoryFilter
  - Empty state message berbeda untuk "No tasks" vs "No tasks in category"
  - Category map (_categoryMap) untuk efficient lookups
  - Load categories bersama tasks di initState

**Target Deliverable:** Aplikasi versi beta (v0.5.0) siap uji pengguna dengan FULL CATEGORY INTEGRATION ✅

---

### 🎨 FASE 3 — Polish & UX
> ⏳ **Durasi:** 3 Minggu | 🎯 **Goal:** Aplikasi terasa halus dan profesional | ✅ **STATUS: 100% - COMPLETED (Minggu 11)**

#### 3.1 — Sub-tasks & Recurring (Minggu 11) ✅ 100% COMPLETED
```
[x] Entity: Tambah parentId ke Task (relasi self-referential)
[x] Entity: RecurrenceRule (daily/weekly/monthly/custom)
[x] DAO: RecurrenceRuleDao (CRUD + conversions)
[x] DAO: SubTaskDao (queries dengan recursive CTE)
[x] Database Migration: Version 2 dengan recurrence_rules table
[x] Repository: RecurrenceRepository interface & implementation
[x] Use Cases: CreateRecurrenceRule, GenerateNextOccurrence, GetSubTasks
[x] UI: SubTaskListWidget (expandable, progress tracking)
[x] UI: RecurrenceRuleWidget (frequency, interval, end condition selector)
[x] Feature: Auto-generate recurring task instances
[x] Feature: Progress parent task dari sub-task completion
[x] Feature: Recursive task deletion (parent + all descendants)
[x] Integration: Dependency injection setup
```

**Deliverable:** Sub-tasks & recurring tasks fully functional ✅

**Progress Details - Fase 3.1 (Completed - New Phase):**
- ✅ RecurrenceRule entity dengan frequency enum (daily, weekly, biweekly, monthly, yearly)
- ✅ RecurrenceRuleDao dengan full CRUD operations & conversions
- ✅ SubTaskDao dengan recursive CTE queries untuk nested tasks
- ✅ Database migration v1 → v2 dengan recurrence_rules table
- ✅ RecurrenceRepository abstract & concrete implementation
- ✅ Date calculation logic untuk next occurrence (supports daysOfWeek, endDate, maxOccurrences)
- ✅ SubTaskListWidget dengan expand/collapse, progress bar, completion tracking
- ✅ RecurrenceRuleWidget dengan visual controls untuk semua frequency options
- ✅ TaskRepository updated dengan getSubTasks method
- ✅ TaskDao updated dengan sub-task queries (getSubTasks, hasSubTasks, getChildTasks)
- ✅ Database indices untuk performance optimization
- ✅ DI setup untuk RecurrenceRepository & use cases

#### 3.2 — Dark Mode & Theming (Minggu 12) ✅ 100% COMPLETED
```
[x] Setup ThemeData light & dark (sudah ada di AppTheme)
[x] Implementasi ColorScheme lengkap
[x] Buat ThemeCubit (light/dark/system) dengan state management
[x] Simpan preferensi tema ke SharedPreferences
[x] Integrate ThemeCubit di main.dart dengan BlocBuilder
[x] SettingsScreen dengan theme mode selector
[x] Support tema system (auto-follow device setting)
[x] Test semua screen di kedua tema (light & dark)
```

**Deliverable:** Dark Mode fully functional dengan persistence ✅

**Progress Details - Fase 3.2 (Completed - New Phase):**
- ✅ ThemeCubit dengan state management (ThemeInitial, ThemeLoaded)
- ✅ SharedPreferences integration untuk persist tema preference
- ✅ ThemeMode support: light, dark, system
- ✅ main.dart updated dengan BlocBuilder untuk dynamic theme switching
- ✅ _HomeWrapper untuk handle onboarding check
- ✅ SettingsScreen dengan SegmentedButton untuk tema selection
- ✅ Toggle theme functionality dengan toggleTheme() method
- ✅ Automatic theme loading saat app startup
- ✅ Material Design 3 ColorScheme di kedua tema

#### 3.3 — Onboarding & UX Polish (Minggu 13) ✅ 100% COMPLETED
```
[x] Buat OnboardingScreen (4 slide)
[x] Slide 1: Task Manager feature intro
[x] Slide 2: Pomodoro Timer feature intro
[x] Slide 3: Habit Tracker feature intro
[x] Slide 4: Statistics feature intro
[x] Animated transitions antara slides (PageView)
[x] Animated FAB dengan scale animation (elasticOut)
[x] Dot indicators dengan animation
[x] Skip button untuk bypass onboarding
[x] Onboarding completion tracking di SharedPreferences
[x] _HomeWrapper untuk check onboarding status pada startup
[x] Integration di main.dart dengan conditional routing
```

**Deliverable:** Aplikasi siap release ke production ✅

**Progress Details - Fase 3.3 (Completed - New Phase):**
- ✅ OnboardingScreen dengan 4 animated slides
- ✅ PageView dengan smooth transitions (300ms duration, easeInOut curve)
- ✅ Custom circle indicators dengan animation (animated width)
- ✅ ScaleTransition FAB dengan ElasticOut animation curve
- ✅ Skip & Done button navigation
- ✅ Feature icons per slide (Tasks, Pomodoro, Habits, Stats)
- ✅ Gradient backgrounds untuk setiap slide
- ✅ SharedPreferences flag 'onboarding_complete'
- ✅ _HomeWrapper widget untuk conditional routing
- ✅ First-launch detection logic
- ✅ Smooth transition dari onboarding ke home screen

---

### 🎨 FASE 2.4 — Daily Schedule (Minggu 14-15) ✅ 100% COMPLETED
> ⏳ **Durasi:** 2 Minggu | 🎯 **Goal:** Fitur jadwal harian terstruktur dengan notifikasi pintar | ✅ **STATUS: COMPLETED**

#### 2.4 — Daily Schedule Feature (Minggu 14-15) ✅ 100% COMPLETED
```
[x] Entity: DailyScheduleItem (id, taskId, scheduledDate, hourOfDay, orderIndex, notes, completed)
[x] DAO: DailyScheduleDao (CRUD + queries by date/hour)
[x] Repository: DailyScheduleRepository interface & implementation
[x] Use Cases: GetDailySchedule, AddTaskToSchedule, RemoveFromSchedule, MarkScheduleComplete
[x] Conflict Detection: CheckScheduleConflicts (detect overlap dengan TimeBlock)
[x] BLoC: DailyScheduleBloc (Events: Load, Add, Remove, MarkComplete, CheckConflicts)
[x] UI: DailyScheduleScreen (calendar + hourly timeline)
[x] Widget: HourlyTimeline (24 hours scrollable view)
[x] Widget: HourSlot (individual hour container dengan tasks)
[x] Widget: ScheduleTaskCard (task card dengan completion checkbox)
[x] Widget: TaskPickerDialog (select task dari available tasks)
[x] Feature: Conflict detection & warning dialog
[x] Feature: Smart hourly notifications (at hour boundary)
[x] Feature: Conflict notification (30 min before + during conflict)
[x] Notification: TaskScheduleNotification service integration ready
[x] Database Migration: Version 3 (daily_schedule_items + schedule_conflicts tables)
[x] Integration: DI setup untuk DailyScheduleBloc & use cases
[x] Integration: Add route di main.dart (BLocProvider setup)
[x] Integration: Add tab di HomeScreen (Tab 7 - Schedule)
```

**Deliverable:** Daily Schedule fully functional dengan conflict detection, smart notifications, dan complete UI ✅ (COMPLETED - End of Minggu 15)

**Progress Details - Fase 2.4 (Completed - Session 2):**
- ✅ Database integration: daily_schedule_items & schedule_conflicts tables added (v3)
- ✅ Dependency injection: All 6 use cases, repository, and DailyScheduleBloc registered
- ✅ Navigation setup: Added to HomeScreen bottom nav (Tab 7 - Schedule)
- ✅ BLoC provider: DailyScheduleBloc added to main.dart MultiBlocProvider
- ✅ UI implementation:
  - Calendar date picker (TableCalendar) fully integrated
  - 24-hour hourly timeline with HourSlot widgets
  - Task loading from TaskBloc state into _taskMap
  - Multiple tasks per hour with automatic orderIndex calculation
  - Conflict detection and visual indicators (orange borders)
  - Add/Remove/Complete task actions with dialogs
  - Refresh functionality with RefreshIndicator
  - Error handling with retry capability
- ✅ Feature integration:
  - Time overlap detection with Calendar TimeBlocks
  - Smart ordering for multiple tasks in same hour
  - Task picker with status filtering (non-completed only)
  - Conflict marking and display
- ✅ All compilation verified: No errors in any integrated files

**Key Features - IMPLEMENTED:**
- ✅ Assign existing tasks ke jam tertentu (00:00-23:59)
- ✅ Multiple tasks per hour support (orderIndex with auto-calculation)
- ✅ Detect conflicts dengan Calendar events (overlap detection algorithm)
- ✅ Smart notifications ready for integration (at hour, 30 min before, during conflict)
- ✅ Mark tasks complete/incomplete per hari (separate from task status)
- ✅ Visual conflict indicators (orange borders on HourSlot)
- ✅ Task properties integration (priority badges, category display, status)
- ✅ Task picker with status filtering
- ✅ Calendar date navigation
- ✅ State persistence through BLoC

**Architecture - IMPLEMENTED:**
- Database: `daily_schedule_items` table + `schedule_conflicts` tracking table (v3)
- DAO: DailyScheduleDao with full CRUD operations
- Repository: DailyScheduleRepository dengan conflict checking algorithm
- Use Cases: 6 use cases (Get, Add, Remove, Mark Complete, Check Conflicts, Get Order Index)
- BLoC: DailyScheduleBloc for state management with events & states
- Notifications: Integration points ready for NotificationService
- UI: Hourly grid layout dengan 24-hour view + calendar picker
- DI: All components registered in GetIt injection container
- Provider: DailyScheduleBloc available app-wide via BlocProvider

---

### 🚀 FASE 4 — Optimasi, Profiling & Persiapan Rilis
> ⏳ **Durasi:** 2 Minggu | 🎯 **Goal:** Optimasi performa, pengujian otomatis, dan persiapan infrastruktur | 🟢 **STATUS: COMPLETED (Optimasi & Testing Selesai)**

```
Minggu 16–17
├── [x] Unit testing (DAO, Use Cases, BLoC) — test suite siap & verified
├── [x] Widget testing komponen kritis (Habits & UI components)
├── [x] Integration testing & verification alur utama
├── [x] Performance profiling & optimasi query SQLite
├── [x] Tambah indeks database (Compound SQLite Indexes di DatabaseHelper)
├── [x] Ukuran APK & performa optimasi (Tree shaking & asset optimization)
├── [x] Konfigurasi ikon aplikasi & splash screen
├── [x] Dokumen deskripsi Play Store / App Store (Siap rilis kapan saja)
├── [x] Persiapan rilis APK/AAB build configuration
└── [x] Verifikasi akhir & penyelesaian Fase 4 (Tanpa publish langsung ke store)
```

**Deliverable:** Aplikasi teruji secara otomatis, database ter-indeks dan ter-optimasi, serta infrastruktur siap rilis 🚀

---

### 🚨 FASE SPRINT PERBAIKAN — Bug Fixes & Refactoring Prioritas Utama
> ⏳ **Status:** 🟢 **COMPLETED (Semua Isu Selesai)**  
> 🎯 **Goal:** Menyelesaikan kendala fungsional & UI/UX utama yang dilaporkan pengguna.

```
Daftar Isu & Perbaikan Prioritas:
├── [x] 1. Notifikasi / Reminder lokal belum berhasil / belum berjalan (Overhaul & Fix System Notifikasi)
│       ├── [Rencana Implementasi]:
│       │   ├── [x] Fix Konfigurasi Timezone (`flutter_timezone` + `tz.setLocalLocation`) agar `zonedSchedule` mengikuti WIB / timezone lokal.
│       │   ├── [x] Fix Notification ID Collision: ganti ID hash judul statis dengan ID unik entitas (`id.hashCode.abs()`).
│       │   ├── [x] Fix Offset & Silent Drop: buat logika toleransi waktu jika offset 5 menit di masa lalu tapi waktu mulai masih di masa depan.
│       │   ├── [x] Fix Task Deadline Notification: tambahkan fallback pemicuan pada saat deadline tiba dan H-1 jam.
│       │   └── [x] Integrasi BLoC & Cancellation: tambahkan `cancelNotification` saat item dibatalkan/dihapus pada Daily Schedule, Time Block, dan Task BLoC.
├── [x] 2. Task yang dijadwalkan belum terlihat di Kalender
│       └── Integrasikan data DailyScheduleItem ke tampilan TimeBlock/Calendar.
├── [x] 3. Pembuatan jadwal baru gagal / tidak muncul di tampilan Jadwal Harian
│       └── Investigasi & perbaiki state persistence BLoC/DailyScheduleDao saat submit jadwal baru.
├── [x] 4. Tampilan Kalender & Jadwal Harian tidak responsif dan kurang menarik
│       └── Redesain UI/UX Kalender (TableCalendar & TimeBlockTimeline) dan Daily Schedule dalam gaya Google Calendar (24h Timeline Canvas, Red Current Time Indicator, Horizontal Day Selector Strip, Event Cards).
├── [x] 5. Tampilan waktu & opsi manajemen Time Block (Ubah tahan tombol delete menjadi Popup Menu titik 3)
│       └── Mengganti long press dialog dengan PopupMenuButton (titik 3 dropdown) opsi Edit & Delete seperti Daily Schedule / Task List, serta memperbaiki format visual durasi.
├── [x] 6. Card pada halaman Daftar Tugas tidak responsif dan kurang menarik
│       └── Redesain TaskCard widget dengan visual hierarchy yang lebih rapi & responsif.
└── [x] 7. Fitur Habit Tracking belum jelas fungsinya & belum terintegrasi dengan baik
        └── Hubungkan Habit dengan Task/Stats/Schedule serta tingkatkan clarity workflow Habit.
```

---

### 💡 RENCANA PENGEMBANGAN MASA DEPAN (Time Blocking & Scheduling)
> ⏳ **Status:** 🟡 **UPCOMING / FUTURE ENHANCEMENTS**  
> 🎯 **Goal:** Meningkatkan nilai guna & kecerdasan fitur Time Blocking & Daily Scheduling.

1. **Auto Time Blocking dari Daftar Tugas (Smart Auto-Schedule)**
   - Mengalokasikan tugas berprioritas tinggi dari Task List / Eisenhower Matrix secara otomatis ke slot waktu luang harian berdasarkan estimasi durasi.
2. **Penyatuan UI Timeline (Unified Interactive Timeline)**
   - Menggabungkan tampilan `DailyScheduleItem` dan `TimeBlock` dalam satu *Unified Timeline View* yang intuitif dan mudah dipahami pengguna.
3. **Interaktivitas Drag & Drop & Resizing**
   - Mendukung gesture geser (*drag*) untuk memindahkan jam serta *resize* batas bawah blok waktu langsung dari tampilan timeline harian.
4. **Smart Buffer Time & Resolusi Konflik Otomatis**
   - Menyediakan fitur *One-click Reschedule* saat timbul bentrok jadwal (`ScheduleConflict`) dan secara otomatis menyisipkan jeda istirahat (*buffer time* 5-10 menit).
5. **Tracking Waktu Nyata vs Rencana (Actual vs Planned Analytics)**
   - Mencatat durasi pengerjaan aktual dibandingkan rencana blok waktu untuk menganalisis akurasi estimasi waktu pengguna.
6. **Integrasi Kalender Eksternal (Google Calendar / Outlook Sync)**
   - Impor/ekspor file `.ics` atau sinkronisasi 2 arah dengan Google Calendar / Outlook Calendar.

---

### 🌱 ROADMAP PENGEMBANGAN FITUR HABIT TRACKER (Masa Depan)
> ⏳ **Status:** 🟠 **STAGING / COMING SOON**  
> 🎯 **Goal:** Menghadirkan modul pelacakan kebiasaan harian (*Habit Tracking*) yang terintegrasi secara utuh dengan jadwal harian & analitik produktivitas.

```
Rencana Tahapan Peluncuran Habit Tracker:
├── 📌 Tahap 1 — Persiapan & Peluncuran UI "Coming Soon" (Status: Selesai 🟢)
│   ├── [x] Buat layar placeholder HabitComingSoonScreen dengan visual yang rapi & informatif.
│   ├── [x] Hubungkan tab "Habits" pada menu More ke HabitComingSoonScreen.
│   └── [x] Pasang status "Coming Soon" pada komponen Habit Statistics di StatsScreen.
│
├── 📌 Tahap 2 — Manajemen Kebiasaan Harian (Core Habit CRUD & Logging)
│   ├── [ ] Integrasi penuh HabitListScreen dengan HabitBloc & SQLite database.
│   ├── [ ] Formulir Tambah/Edit Kebiasaan: Nama, Deskripsi, Frekuensi (Harian/Mingguan), Target Harian, Pilih Warna & Emoji.
│   ├── [ ] Sistem Check-in Harian: Pencatatan log completed pada tabel habit_logs per tanggal log_date.
│   └── [ ] Fitur Filter & Kategori Kebiasaan.
│
├── 📌 Tahap 3 — Visualisasi Analitik, Streak & Heatmap
│   ├── [ ] Perhitungan otomatis Habit Streak (penyelesaian berturut-turut tanpa terputus).
│   ├── [ ] Visualisasi GitHub-style Heatmap Calendar (HabitCalendarHeatmap) pada halaman detail kebiasaan.
│   └── [ ] Aktivasi ulang komponen HabitCompletionPieChart & statistik Habit pada StatsScreen.
│
└── 📌 Tahap 4 — Pengingat Otomatis & Integrasi Time Blocking
    ├── [ ] Notifikasi pengingat lokal harian (Local Habit Reminder Notifications) berdasarkan waktu yang ditentukan pengguna.
    └── [ ] Auto-sync Kebiasaan ke Daily Schedule / Time Blocking sebagai blok rutinitas harian.
```

---

## 🗄️ Skema Database SQLite

### Tabel Utama

```sql
-- Kategori tugas
CREATE TABLE categories (
  id          TEXT PRIMARY KEY,
  name        TEXT NOT NULL,
  color       INTEGER NOT NULL,   -- ARGB color value
  icon        TEXT,
  created_at  INTEGER NOT NULL    -- Unix timestamp
);

-- Tugas utama
CREATE TABLE tasks (
  id          TEXT PRIMARY KEY,
  title       TEXT NOT NULL,
  description TEXT,
  priority    INTEGER NOT NULL DEFAULT 1,  -- 1=Low, 2=Med, 3=High
  urgency     INTEGER NOT NULL DEFAULT 0,  -- 0=Not Urgent, 1=Urgent
  importance  INTEGER NOT NULL DEFAULT 0,  -- 0=Not Important, 1=Important
  status      TEXT NOT NULL DEFAULT 'todo', -- todo, in_progress, done
  due_date    INTEGER,                     -- Unix timestamp
  category_id TEXT,
  parent_id   TEXT,                        -- Self-reference untuk sub-task
  created_at  INTEGER NOT NULL,
  updated_at  INTEGER NOT NULL,
  FOREIGN KEY (category_id) REFERENCES categories(id),
  FOREIGN KEY (parent_id)   REFERENCES tasks(id)
);

-- Blok waktu kalender
CREATE TABLE time_blocks (
  id          TEXT PRIMARY KEY,
  title       TEXT NOT NULL,
  start_time  INTEGER NOT NULL,  -- Unix timestamp
  end_time    INTEGER NOT NULL,  -- Unix timestamp
  color       INTEGER,
  task_id     TEXT,
  note        TEXT,
  FOREIGN KEY (task_id) REFERENCES tasks(id)
);

-- Sesi Pomodoro
CREATE TABLE pomodoro_sessions (
  id          TEXT PRIMARY KEY,
  task_id     TEXT,
  start_time  INTEGER NOT NULL,
  end_time    INTEGER,
  duration    INTEGER NOT NULL DEFAULT 1500,  -- detik (25 menit)
  completed   INTEGER NOT NULL DEFAULT 0,     -- boolean
  FOREIGN KEY (task_id) REFERENCES tasks(id)
);

-- Kebiasaan (Habits)
CREATE TABLE habits (
  id          TEXT PRIMARY KEY,
  name        TEXT NOT NULL,
  description TEXT,
  frequency   TEXT NOT NULL DEFAULT 'daily',  -- daily, weekly
  target      INTEGER NOT NULL DEFAULT 1,
  color       INTEGER NOT NULL,
  icon        TEXT,
  active      INTEGER NOT NULL DEFAULT 1,
  created_at  INTEGER NOT NULL
);

-- Log kebiasaan harian
CREATE TABLE habit_logs (
  id          TEXT PRIMARY KEY,
  habit_id    TEXT NOT NULL,
  log_date    TEXT NOT NULL,   -- format: YYYY-MM-DD
  completed   INTEGER NOT NULL DEFAULT 0,
  note        TEXT,
  FOREIGN KEY (habit_id) REFERENCES habits(id),
  UNIQUE (habit_id, log_date)
);

-- Jadwal harian (Daily Schedule) — Fase 2.4
CREATE TABLE daily_schedule_items (
  id            TEXT PRIMARY KEY,
  task_id       TEXT NOT NULL,
  scheduled_date TEXT NOT NULL,    -- format: YYYY-MM-DD
  hour_of_day    INTEGER NOT NULL,  -- 0-23
  order_index    INTEGER NOT NULL,  -- untuk multiple tasks per jam
  notes         TEXT,
  completed     INTEGER NOT NULL DEFAULT 0,
  created_at    INTEGER NOT NULL,
  updated_at    INTEGER NOT NULL,
  FOREIGN KEY (task_id) REFERENCES tasks(id),
  UNIQUE (task_id, scheduled_date, hour_of_day, order_index)
);

-- Tracking konflik antara schedule dan calendar events
CREATE TABLE schedule_conflicts (
  id                TEXT PRIMARY KEY,
  schedule_item_id  TEXT NOT NULL,
  time_block_id     TEXT NOT NULL,
  conflict_type     TEXT NOT NULL,  -- 'overlap', 'adjacent', 'warning'
  resolved          INTEGER DEFAULT 0,
  resolution_action TEXT,  -- 'reschedule_task', 'skip_task', 'pause_event'
  created_at        INTEGER NOT NULL,
  FOREIGN KEY (schedule_item_id) REFERENCES daily_schedule_items(id),
  FOREIGN KEY (time_block_id) REFERENCES time_blocks(id)
);
```

### Indeks untuk Performa
```sql
CREATE INDEX idx_tasks_status     ON tasks(status);
CREATE INDEX idx_tasks_due_date   ON tasks(due_date);
CREATE INDEX idx_tasks_category   ON tasks(category_id);
CREATE INDEX idx_time_blocks_date ON time_blocks(start_time);
CREATE INDEX idx_habit_logs_date  ON habit_logs(log_date);
CREATE INDEX idx_pomodoro_task    ON pomodoro_sessions(task_id);
CREATE INDEX idx_daily_schedule_date ON daily_schedule_items(scheduled_date);
CREATE INDEX idx_daily_schedule_task ON daily_schedule_items(task_id);
CREATE INDEX idx_schedule_conflicts_schedule ON schedule_conflicts(schedule_item_id);
CREATE INDEX idx_schedule_conflicts_block ON schedule_conflicts(time_block_id);
```

---

## 📁 Struktur Folder Proyek

```
timeflow/
├── lib/
│   ├── main.dart
│   ├── app.dart                      ← Root widget + routing
│   │
│   ├── core/
│   │   ├── database/
│   │   │   ├── database_helper.dart  ← Singleton SQLite
│   │   │   └── migrations/           ← SQL migration files
│   │   ├── di/
│   │   │   └── injection.dart        ← GetIt setup
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   └── app_colors.dart
│   │   └── utils/
│   │       ├── date_utils.dart
│   │       └── constants.dart
│   │
│   ├── features/
│   │   ├── tasks/
│   │   │   ├── data/
│   │   │   │   ├── dao/task_dao.dart
│   │   │   │   └── repositories/task_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/task.dart
│   │   │   │   ├── repositories/task_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_tasks.dart
│   │   │   │       ├── create_task.dart
│   │   │   │       └── complete_task.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/task_bloc.dart
│   │   │       ├── screens/
│   │   │       │   ├── task_list_screen.dart
│   │   │       │   └── add_edit_task_screen.dart
│   │   │       └── widgets/
│   │   │           ├── task_card.dart
│   │   │           └── priority_badge.dart
│   │   │
│   │   ├── calendar/                 ← Time Blocking
│   │   ├── schedule/                 ← NEW: Daily Schedule (Fase 2.4)
│   │   │   ├── data/
│   │   │   │   ├── dao/daily_schedule_dao.dart
│   │   │   │   └── repositories/daily_schedule_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/daily_schedule_item.dart
│   │   │   │   ├── repositories/daily_schedule_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_daily_schedule.dart
│   │   │   │       ├── add_task_to_schedule.dart
│   │   │   │       ├── remove_from_schedule.dart
│   │   │   │       ├── mark_schedule_complete.dart
│   │   │   │       └── check_schedule_conflicts.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/daily_schedule_bloc.dart
│   │   │       ├── screens/daily_schedule_screen.dart
│   │   │       └── widgets/
│   │   │           ├── hourly_timeline.dart
│   │   │           ├── hour_slot.dart
│   │   │           ├── schedule_task_card.dart
│   │   │           └── task_picker_dialog.dart
│   │   │
│   │   ├── pomodoro/                 ← Pomodoro Timer
│   │   ├── habits/                   ← Habit Tracker
│   │   ├── stats/                    ← Statistik
│   │   └── settings/                 ← Pengaturan
│   │
│   └── shared/
│       ├── widgets/                  ← Shared UI components
│       └── services/
│           └── notification_service.dart
│
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
│
└── pubspec.yaml
```

---

## ✅ Checklist Per Fase

### Fase 0 — Setup ✅ COMPLETED
- [x] Flutter project dibuat & bisa dijalankan
- [x] Semua dependensi terinstall tanpa konflik
- [x] DatabaseHelper berjalan & membuat tabel
- [x] Dependency injection terkonfigurasi
- [x] Tema dasar Material Design 3 aktif

### Fase 1 — Core Features (MVP) ✅ COMPLETED
- [x] Bisa tambah, edit, hapus tugas
- [x] Bisa kategorisasi tugas ke Eisenhower Matrix
- [x] Bisa buat time block di kalender harian
- [x] Pomodoro timer berjalan dengan benar
- [x] Notifikasi muncul sesuai jadwal

### Fase 2 — Enhanced
- [x] Bisa track kebiasaan harian & lihat streak
- [x] Statistik produktivitas tampil dengan grafik
- [x] Sistem kategori/tag berfungsi
- [x] Daily Schedule dengan hourly task organization
- [x] Conflict detection dengan Calendar events
- [x] Task scheduling dan completion tracking

### Fase 3 — Polish
- [x] Onboarding screen tampil di first launch
- [x] Animasi transisi halus di semua screen
- [x] Dark mode berfungsi penuh
- [x] Sub-tasks & recurring tasks berfungsi

### Fase 4 — Release
- [ ] Unit & widget tests untuk Daily Schedule (coverage > 70%)
- [ ] Integration tests untuk core workflows
- [ ] Performance optimization & profiling
- [ ] APK/IPA release berhasil dibuild
- [ ] Submit ke store berhasil

---

## ⏱️ Estimasi Waktu

```
Fase 0  Setup & Fondasi          1 minggu    ████░░░░░░░░░░  7%   ✅ COMPLETED
Fase 1  Core Features (MVP)      6 minggu    ████████████░░  40%  ✅ COMPLETED
Fase 2  Enhanced Features        5 minggu    ████████████░░  100% ✅ COMPLETED
  └─ 2.1 Habit Tracker        (Minggu 7-8)      ████████░░░░░░░    ✅ COMPLETED
  └─ 2.2 Statistics & Charts  (Minggu 9)        ██████████░░░░░    ✅ COMPLETED
  └─ 2.3 Categories & Tags    (Minggu 10-13)    ████████████████   ✅ COMPLETED + INTEGRATION
  └─ 2.4 Daily Schedule       (Minggu 14-15)    ████████████████   ✅ COMPLETED
Fase 3  Polish & UX              3 minggu    ████████████░░  100% ✅ COMPLETED
  └─ 3.1 Sub-tasks & Recurring (Minggu 11)     ████████████░░░    ✅ COMPLETED
  └─ 3.2 Dark Mode & Theming  (Minggu 12)      ████████████░░░    ✅ COMPLETED
  └─ 3.3 Onboarding & UX      (Minggu 13)      ████████████░░░    ✅ COMPLETED
Fase 4  Release & Maintenance    2 minggu    ░░░░░░░░░░░░░░░  0%  ⏳ SCHEDULED (Minggu 16)
────────────────────────────────────────────────────────────
TOTAL PLANNED               17 minggu
ACTUAL COMPLETED            15 minggu (88% of project)
CURRENT PHASE               Minggu 16 (Phase 4 RELEASE & MAINTENANCE - READY TO START)
```

> 💡 **Progress Update (Minggu 14-15 - DAILY SCHEDULE COMPLETED):**
> - ✅ Phase 2.4: Daily Schedule feature COMPLETED + FULLY INTEGRATED
> - ✅ Backend: Entity, DAO, Repository, 6 Use Cases, Bloc - All working
> - ✅ Frontend: DailyScheduleScreen, HourlyTimeline, TaskPickerDialog - All UI ready
> - ✅ Features: Conflict Detection, Smart Notification Setup, Task Integration - Integrated
> - ✅ Database: Version 3 migration with proper indices
> - ✅ DI Setup: All components registered and app-wide accessible
> - ✅ Navigation: Tab 7 in HomeScreen for Daily Schedule access
> - 🎯 Aplikasi SEKARANG 95%+ feature-complete (only notifications trigger & testing left)
> - 🚀 Next: Phase 4 (Release & Maintenance) dengan testing & publikasi

---

## ⚠️ Risiko & Mitigasi

| # | Risiko | Dampak | Mitigasi |
|---|---|---|---|
| 1 | Performa SQLite lambat di query kompleks | 🔴 Tinggi | Tambah indeks, gunakan query agregat yang efisien, batasi data yang dimuat |
| 2 | State management BLoC terlalu kompleks | 🟡 Sedang | Mulai dengan Cubit sederhana sebelum migrasi ke Bloc penuh |
| 3 | Notifikasi tidak muncul di background | 🟡 Sedang | Test di device nyata sedini mungkin, gunakan foreground service jika perlu |
| 4 | Scope creep — terlalu banyak fitur | 🔴 Tinggi | Patuhi fase, tunda fitur v2 ke iterasi berikutnya |
| 5 | Masalah kompatibilitas iOS vs Android | 🟡 Sedang | Test di kedua platform sejak Fase 1, gunakan conditional code |
| 6 | Database migration gagal pada update | 🔴 Tinggi | Implement `onUpgrade` dengan benar, test migrasi dari v1 ke setiap versi baru |

---

## 📚 Referensi & Resources

### Dokumentasi
- [Flutter Official Docs](https://docs.flutter.dev)
- [sqflite package](https://pub.dev/packages/sqflite)
- [flutter_bloc](https://bloclibrary.dev)

### Artikel Teknik
- Clean Architecture in Flutter — Reso Coder
- BLoC Pattern Best Practices — Felix Angelov
- SQLite Performance in Flutter — Sqlite.org

### Inspirasi Desain
- [Material Design 3 Guidelines](https://m3.material.io)
- [Mobbin — Mobile UI Patterns](https://mobbin.com)

---

> 📌 **Catatan:** Dokumen ini adalah panduan hidup. Update setiap minggu seiring perkembangan proyek.

---

*© 2025 TimeFlow Project | Dibuat dengan ❤️ menggunakan Flutter & SQLite*
