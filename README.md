# Awakening 📚

![Project Icon](https://img.icons8.com/color/48/000000/dragon.png)

> **"Even in the darkest dungeons, I will rise. No monster can eclipse my will."** – *Sung Jinwoo*

## ✨ Overview
Awakening is a **Flutter** based mobile app that brings the thrilling world of *Solo Leveling* to your fingertips. Seamlessly blend **RPG mechanics**, **dynamic UI**, and **rich animations** to create an immersive experience that feels straight out of an anime.

## 📦 Features
- 🎮 **Adventure Mode** – Embark on quests, hunt monsters, and level up.
- 🧭 **Dynamic Routing** with *go_router* for smooth navigation.
- 🌙 **Dark Theme** – Inspired by the night‑shrouded dungeons of the story.
- 🌈 **Custom Animations** – Fluid transitions that echo the *speed of a hunter*.
- 📱 **Cross‑Platform** – Runs on Android, iOS, Web, Windows, macOS and Linux.

## 🚀 Getting Started
### Prerequisites
- Flutter SDK **≥ 3.19**
- Dart **≥ 3.3**
- Android Studio / Xcode for device emulation

### Installation
```bash
# Clone the repository
git clone https://github.com/techsavvymohan/Awakening.git
cd Awakening

# Install dependencies
flutter pub get
```

### Running the App
```bash
# For Android / iOSlutter run

# For Web
flutter run -d chrome
```

## 🎨 UI & Theming
The app employs a **dark‑mode‑only** theme, mirroring the nocturnal hunts of a solo hunter.
```dart
themeMode: ThemeMode.dark,
```
> *"The night is my ally; darkness fuels my power."*

## 🛠️ Development
- **State Management** – Riverpod is used for a clean, testable architecture.
- **Local Persistence** – Hive stores user data (levels, inventory, etc.).
- **Routing** – *go_router* provides declarative navigation.

### Adding a New Feature
1. Create a new screen under `lib/screens/`.
2. Register the route in `core/router/app_router.dart`.
3. Add a provider in `lib/providers/` if you need state.
4. Update the UI theme if necessary.

## 📚 Documentation
- [Flutter Docs](https://docs.flutter.dev/)
- [Riverpod Guide](https://riverpod.dev/)
- [Hive Documentation](https://docs.hivedb.dev/)

## 🤝 Contributing
We welcome contributions! Follow these steps:
1. Fork the repo.
2. Create a feature branch (`git checkout -b feat/your-feature`).
3. Commit your changes with clear messages.
4. Open a Pull Request.

> *"A hunter never walks alone; allies make the journey stronger."*

## 📄 License
This project is licensed under the **MIT License** – see the [LICENSE](LICENSE) file for details.

---

**Stay hungry, stay strong.**

*— Sung Jinwoo, the Shadow Monarch*
