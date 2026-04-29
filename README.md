# 🎯 Pocket Planner

**Pocket Planner** adalah aplikasi manajemen tugas dan produktivitas mobile yang komprehensif, dirancang untuk membantu Anda mengorganisir, merencanakan, dan melacak setiap aspek kehidupan Anda dengan mudah. Dibangun dengan Flutter untuk performa maksimal di iOS dan Android.

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-brightgreen)
![License](https://img.shields.io/badge/license-MIT-orange)

---

## ✨ Keunggulan Utama

- 📱 **Cross-Platform**: Berjalan sempurna di iOS dan Android
- ⚡ **Performa Tinggi**: Dibangun dengan Flutter untuk UI yang responsif
- 📊 **Data Persistence**: Semua data tersimpan lokal dengan SQLite
- 🎨 **UI/UX Modern**: Antarmuka yang intuitif dan menarik secara visual
- 🔄 **Real-time Updates**: Update instant untuk semua perubahan
- 📈 **Analytics**: Tracking detil produktivitas dan progress
- 🛠️ **Extensible Architecture**: Clean architecture dengan BLoC pattern

---

## 🚀 Fitur Utama

### 1. **📋 Task Management**
- Buat, edit, dan hapus tugas dengan mudah
- Prioritas tugas (Low, Medium, High)
- Status tracking (To-do, In Progress, Done)
- Due date dan deskripsi detail
- Kategori kustom untuk organisasi
- Subtask support untuk tugas kompleks

### 2. **🎯 Eisenhower Matrix**
- Visualisasi tugas dengan matriks Eisenhower 2x2
- Kategorisasi otomatis berdasarkan urgency dan importance
- Bantuan strategic prioritization
- Quick actions dari matrix view

### 3. **📅 Daily Calendar**
- Tampilan kalender interaktif
- Time blocking untuk scheduling
- Visual time blocks dengan color coding
- Schedule planning yang detail
- Overlap detection untuk conflict prevention

### 4. **⏲️ Pomodoro Timer**
- Teknik Pomodoro terintegrasi (25 min work + 5 min break)
- Long break setiap 4 sesi (15 menit)
- Track Pomodoro sessions per task
- History sessions untuk analytics
- Pause, Resume, Skip functionality
- Customizable durations

### 5. **📊 Statistics & Analytics**
- Dashboard produktivitas komprehensif
- Tracking tasks completed
- Pomodoro sessions analytics
- Time spent per category
- Progress visualization dengan charts
- Historical data analysis

### 6. **📁 Category Management**
- Buat kategori kustom unlimited
- Custom colors dan icons
- Drag-and-drop organization
- Filter tasks by category
- Bulk category operations

---

## 💡 Use Cases

**Untuk Professionals:**
- Manajemen proyek dan deadline
- Time blocking dan scheduling
- Productivity tracking dan improvement

**Untuk Students:**
- Assignment tracking dan deadline management
- Study session planning dengan Pomodoro
- Schedule optimization dengan calendar

**Untuk Entrepreneurs:**
- Priority management dengan Eisenhower Matrix
- Task delegation dan categorization
- Performance analytics

---

## 🛠️ Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Flutter BLoC
- **Database**: SQLite (sqflite)
- **Architecture**: Clean Architecture
- **Design Pattern**: BLoC Pattern
- **Local Storage**: Shared Preferences

---

## 📦 Dependencies

```yaml
flutter_bloc: ^8.0.0
equatable: ^2.0.5
sqflite: ^2.3.0
uuid: ^4.0.0
shared_preferences: ^2.2.0
flutter_local_notifications: ^15.0.0
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Android Studio / Xcode
- Git

### Installation

1. **Clone Repository**
   ```bash
   git clone https://github.com/yourusername/pocket_planner.git
   cd pocket_planner
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run Application**
   ```bash
   flutter run
   ```

### Build for Production

**Android:**
```bash
flutter build apk --release
# atau untuk app bundle
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

---

## 📂 Project Structure

```
lib/
├── features/
│   ├── tasks/              # Task management feature
│   ├── matrix/             # Eisenhower Matrix feature
│   ├── calendar/           # Calendar & scheduling
│   ├── pomodoro/           # Pomodoro timer
│   ├── stats/              # Analytics & statistics
│   └── categories/         # Category management
├── shared/                 # Shared services & utilities
│   └── services/
│       └── pomodoro_timer_service.dart
├── core/                   # Core utilities & constants
├── app_home.dart          # Main navigation
└── main.dart              # Entry point
```

---

## 🎯 Roadmap

### Phase 1 ✅
- [x] Core task management
- [x] Pomodoro timer
- [x] Calendar integration
- [x] Basic statistics

### Phase 2 🔄
- [ ] Cloud sync (Firebase)
- [ ] Multi-device sync
- [ ] Offline mode improvements
- [ ] Advanced reporting

### Phase 3 📋
- [ ] Team collaboration
- [ ] Sharing features
- [ ] Integration dengan calendar apps
- [ ] AI-powered recommendations

---

## 🐛 Bug Fixes & Improvements

### Latest Updates (v1.0.0)
- ✅ Fixed Pomodoro timer initialization error
- ✅ Improved app icon implementation
- ✅ Enhanced category management
- ✅ UI/UX improvements
- ✅ Performance optimizations

---

## 🤝 Contributing

Kontribusi sangat diterima! Silakan:

1. Fork repository
2. Buat branch feature (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buka Pull Request

---

## 📄 License

Distributed under the MIT License. Lihat `LICENSE` untuk detail lebih lanjut.

---

## 📞 Support & Contact

- 📧 Email: support@pocketplanner.dev
- 🐦 Twitter: [@pocketplanner](https://twitter.com)
- 💬 Issues: [GitHub Issues](https://github.com/yourusername/pocket_planner/issues)

---

## 🙏 Acknowledgments

- Flutter community untuk dokumentasi excellent
- BLoC pattern contributors
- Open source libraries yang digunakan

---

## 📸 Screenshots

![alt text](<WhatsApp Image 2026-04-29 at 5.44.09 PM-1.jpeg>)

---

**Made with ❤️ for productivity lovers**

### ⭐ Jika Anda menemukan proyek ini bermanfaat, silakan beri bintang!
