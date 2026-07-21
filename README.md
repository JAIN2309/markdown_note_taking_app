# 📝 Markdown Note-Taking App

A production-grade, distraction-free **Markdown Note-Taking Workspace** built with Flutter using **MVVM Architecture**. The application features fully-functional CRUD operations, category tag filters, dynamic searching, inline formatting shortcut tools, live markdown preview, and local persistence.

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Google Fonts](https://img.shields.io/badge/UI/UX-Outfit_&_Inter-5E5CE6?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

🚀 **Live Web App Demo:** [https://JAIN2309.github.io/markdown_note_taking_app/](https://JAIN2309.github.io/markdown_note_taking_app/)

</div>

---

## 📑 Table of Contents
- [✨ Key Features](#-key-features)
- [📂 Project Structure](#-project-structure)
- [💻 Local Installation & Setup](#-local-installation--setup)
- [🔄 Automated Git & GitHub Pages Deployment](#-automated-git--github-pages-deployment)
- [📄 License](#-license)

---

## ✨ Key Features

- **MVVM Architecture:** Clean state management utilizing `ChangeNotifierProvider` (`provider` package) to isolate business logic from UI representation.
- **Offline Persistence:** Uses platform-agnostic key-value database wrappers (`shared_preferences`) ensuring 100% data persistence on Web browsers and Mobile devices alike.
- **Markdown Live Preview Rendering:**
  - **Large Displays (Web/Desktop):** Split-pane side-by-side editing view (type on the left, watch rich formatting update on the right).
  - **Small Displays (Mobile):** Dual-tab view (Edit / Preview) for ease of typing on phone screens.
- **Interactive Markdown Formatting Bar:** Insert markdown tags easily with one-click shortcut icons (H1, Bold, Italic, Bullet lists, inline/block Code, Links, and Task checkboxes) directly at the cursor selection.
- **Notes Organizer:** Tag search tags, chip filter listing, and custom tagging panels to organize notes.
- **Export Notes:** Instant local download of notes as `.md` text files.

---

## 📂 Project Structure

```
markdown_note_taking_app/
├── frontend/
│   ├── lib/
│   │   ├── models/             # Data Models (note.dart)
│   │   ├── services/           # Exporter tools (export_helper.dart)
│   │   ├── theme/              # Slate design themes (app_theme.dart)
│   │   ├── viewmodels/         # NotesViewModel state controller (MVVM)
│   │   ├── views/              # NoteListView & NoteEditorView screens
│   │   └── main.dart           # App entrypoint
│   └── pubspec.yaml            # Project dependencies
├── deploy.ps1                  # PowerShell build & push automation script
└── README.md                   # Showcase documentation
```

---

## 💻 Local Installation & Setup

### 1. Fetch Dependencies
Navigate to the `frontend/` directory and run:
```bash
cd frontend
flutter pub get
```

### 2. Run Locally
```bash
flutter run
```

---

## 🔄 Automated Git & GitHub Pages Deployment

The project includes `deploy.ps1` to handle the deployment flow seamlessly. 

Simply run:
```powershell
./deploy.ps1
```

The script automates:
1. Git repo initialization, adding a safe `.gitignore`, and making the initial commit.
2. Checking/Creating the remote repository `markdown_note_taking_app` on your GitHub account (`JAIN2309`) via the API using your PAT.
3. Pushing source code to the remote `main` branch.
4. Compiling the Flutter web bundle: `flutter build web --base-href=/markdown_note_taking_app/`.
5. Pushing compilation static assets to the remote `gh-pages` branch for hosting.

---

## 📄 License

Licensed under the MIT License. See LICENSE for details.
```
