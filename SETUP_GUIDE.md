# 📱 Pocket Planner - Setup & Build Guide

## ✅ Completed Features

### Fase 0: Setup & Foundasi ✅
- [x] Flutter project structure dengan Clean Architecture
- [x] SQLite database dengan semua tabel
- [x] Dependency Injection setup dengan GetIt
- [x] Material Design 3 theme (Light & Dark mode)
- [x] Pubspec.yaml dengan semua dependensi

### Fase 1.1: Task Manager ✅
- [x] Task CRUD operations (Create, Read, Update, Delete)
- [x] Task with priority (Low, Medium, High)
- [x] Task status tracking (Todo, In Progress, Done)
- [x] Task list screen with filtering
- [x] Add/Edit task screen dengan form lengkap
- [x] Delete & complete task actions
- [x] Priority dan status badges

### Fase 1.2: Eisenhower Matrix ✅
- [x] Matrix screen dengan 4 kuadran
- [x] Automatic task categorization:
  - Quadrant 1: Urgent & Important (Do First)
  - Quadrant 2: Not Urgent & Important (Schedule)
  - Quadrant 3: Urgent & Not Important (Delegate)
  - Quadrant 4: Not Urgent & Not Important (Eliminate)
- [x] Interactive quadrant cards
- [x] Task view dari matrix

### Fase 1.3: Time Blocking ✅
- [x] Calendar with day selection (table_calendar)
- [x] Time block management (CRUD)
- [x] Daily calendar view dengan time blocks
- [x] Add/Edit time block with time picker
- [x] Conflict detection untuk overlapping blocks
- [x] Time block color coding
- [x] Duration calculation

---

## 🚀 Cara Menjalankan Aplikasi

### Prerequisites
- Flutter SDK >= 3.10.0
- Dart >= 3.0.0

### Setup Steps

1. **Navigate to project directory**
   ```bash
   cd c:\xampp\htdocs\Android\pocket_planner
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

   Or run on specific device:
   ```bash
   flutter run -d chrome              # Web
   flutter run -d <device-id>         # Specific device
   ```

---

## 📁 Project Structure

```
lib/
├── main.dart                          # Entry point
├── app_home.dart                      # Main home dengan bottom nav
│
├── core/
│   ├── database/
│   │   └── database_helper.dart       # SQLite singleton
│   ├── di/
│   │   └── injection.dart             # GetIt dependency injection
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   └── utils/
│       └── constants.dart
│
└── features/
    ├── tasks/                         # Task Management Feature
    │   ├── data/
    │   │   ├── dao/task_dao.dart
    │   │   └── repositories/
    │   ├── domain/
    │   │   ├── entities/task.dart
    │   │   ├── repositories/
    │   │   └── usecases/
    │   └── presentation/
    │       ├── bloc/task_bloc.dart
    │       ├── screens/
    │       └── widgets/
    │
    ├── matrix/                        # Eisenhower Matrix Feature
    │   └── presentation/
    │       ├── screens/
    │       └── widgets/
    │
    └── calendar/                      # Time Blocking Feature
        ├── data/
        │   ├── dao/time_block_dao.dart
        │   └── repositories/
        ├── domain/
        │   ├── entities/time_block.dart
        │   ├── repositories/
        │   └── usecases/
        └── presentation/
            ├── bloc/calendar_bloc.dart
            ├── screens/
            └── widgets/
```

---

## 🎯 Navigation Structure

**Bottom Navigation Bar dengan 3 Tabs:**
1. **Tasks** - Task list dengan CRUD
2. **Matrix** - Eisenhower Matrix 4 kuadran
3. **Calendar** - Daily calendar dengan time blocking

---

## 📊 Database Schema

### Tabel: tasks
```sql
- id (TEXT PRIMARY KEY)
- title (TEXT NOT NULL)
- description (TEXT)
- priority (INTEGER: 1=Low, 2=Medium, 3=High)
- urgency (INTEGER: 0=Not Urgent, 1=Urgent)
- importance (INTEGER: 0=Not Important, 1=Important)
- status (TEXT: 'todo', 'in_progress', 'done')
- due_date (INTEGER - Unix timestamp)
- category_id (TEXT - Foreign Key)
- parent_id (TEXT - Self-reference untuk sub-tasks)
- created_at (INTEGER)
- updated_at (INTEGER)
```

### Tabel: time_blocks
```sql
- id (TEXT PRIMARY KEY)
- title (TEXT NOT NULL)
- start_time (INTEGER - Unix timestamp)
- end_time (INTEGER - Unix timestamp)
- color (INTEGER - ARGB color value)
- task_id (TEXT - Foreign Key)
- note (TEXT)
```

### Tabel: categories, pomodoro_sessions, habits, habit_logs
Sudah tersedia untuk fase berikutnya

---

## 🔧 Key Technologies Used

- **Flutter** - UI Framework
- **BLoC** - State Management
- **sqflite** - SQLite database
- **GetIt** - Dependency Injection
- **table_calendar** - Calendar widget
- **equatable** - Equality comparisons
- **uuid** - Generate unique IDs
- **google_fonts** - Custom fonts
- **Material Design 3** - Design system

---

## 🎨 Features by Screen

### Tasks Screen
- View all tasks
- Create new task
- Edit existing task
- Delete task
- Mark task as complete
- Priority & status badges
- Pull-to-refresh

### Eisenhower Matrix Screen
- 4-quadrant grid layout
- Auto-categorization
- Quadrants:
  - Do First (Urgent & Important)
  - Schedule (Not Urgent & Important)
  - Delegate (Urgent & Not Important)
  - Eliminate (Not Urgent & Not Important)
- Tap task to edit
- See status at a glance

### Daily Calendar Screen
- Calendar picker (table_calendar)
- Time blocks for selected day
- Create time block
- Edit time block
- Delete time block
- Conflict detection warning
- Color-coded blocks
- Duration display

---

## 📝 Next Steps (Fase 1.4 - 1.5)

- [ ] Pomodoro Timer feature (25/5/15 minutes)
- [ ] Notifications system
- [ ] Habit tracking
- [ ] Statistics & graphs
- [ ] Sub-tasks support
- [ ] Categories/Tags
- [ ] Dark mode polish
- [ ] Performance optimization

---

## 🧪 Testing the App

### Manual Testing Checklist

**Tasks**
- [ ] Create task with title & description
- [ ] Edit task
- [ ] Delete task
- [ ] Mark task complete
- [ ] Filter by priority
- [ ] Set due date

**Eisenhower Matrix**
- [ ] Set urgency & importance
- [ ] View tasks in correct quadrant
- [ ] Edit task from matrix
- [ ] See task count per quadrant

**Time Blocking**
- [ ] Select date
- [ ] Create time block
- [ ] Check conflict detection
- [ ] Edit time block
- [ ] Delete time block
- [ ] See time blocks sorted by time

---

## 💾 Database Path

Database file tersimpan di:
- **Android**: `/data/data/com.example.pocket_planner/databases/pocket_planner.db`
- **iOS**: `Documents/pocket_planner.db`

---

## 📞 Troubleshooting

### App won't build
```bash
flutter clean
flutter pub get
flutter run
```

### Database issues
```bash
# Delete app and reinstall
flutter clean
flutter pub get
```

### Hot reload not working
- Use Hot Restart (Shift+F5 in Android Studio)
- Or stop and re-run the app

---

## 📈 Progress Summary

**Completed:** 75% of Phase 1 (Core MVP Features)
- Task Manager ✅
- Eisenhower Matrix ✅
- Time Blocking ✅
- Pomodoro Timer (Next)
- Notifications (Next)

**Total Lines of Code:** ~2000+ lines
**Database Tables:** 6 tables configured
**BLoCs:** 2 (TaskBloc, CalendarBloc)
**Screens:** 6 main screens
**Widgets:** 10+ custom widgets

---

Generated: April 25, 2026
Status: Ready for Phase 1.4 Development
