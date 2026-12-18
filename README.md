Simple To-Do List App

A simple To-Do List application built with Flutter that allows users to manage their daily tasks. Users can add, edit, complete, and delete tasks, with changes saved locally so their tasks remain available after restarting the app.

Features
Home Screen: Displays all tasks with a summary of completed and remaining tasks.
Add Tasks: Add a task with a required title and an optional description.
Complete Tasks: Mark tasks as completed with smooth animations.
Delete Tasks: Delete tasks with an option to undo.
Task Details: View, edit, and delete individual tasks.
Theme Support: Switch between Light, Dark, and System themes.
Technologies Used
Flutter
Riverpod for state management
GoRouter for navigation
SharedPreferences for local storage
Material 3 for UI design
Project Structure

The project follows a feature-first architecture to keep the code organized and easy to maintain.

text
lib/
├── main.dart
├── app/
├── domain/
└── features/
    └── todos/
        ├── data/
        └── presentation/
            └── widgets/

Getting Started

Run the following commands:

bash
flutter pub get
flutter run


To check the project:

bash
flutter analyze
flutter test

AI Assistance

I used an AI coding assistant to help with the initial setup, project structure, Riverpod implementation, UI components, local storage, and tests. I reviewed and adjusted the generated code to make sure it met the project requirements.