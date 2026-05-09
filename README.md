# FlutChat

FlutChat is a simple Flutter + Firebase chat application built for Android. It demonstrates:

- Firebase Authentication for email/password login and registration
- Cloud Firestore for users, messages, unread counts, and chat previews
- a dark UI that keeps chat bubbles readable on mobile screens
- a lightweight 1:1 messaging flow that is easy to understand and extend

The app was designed as a clean learning project, so the Firebase structure and Flutter code stay simple and organized.

## What It Does

- lets users create an account and log in with email and password
- shows other registered users you can chat with
- opens a one-to-one chat screen for sending and receiving messages
- stores messages in Firestore in real time
- keeps unread conversations at the top of the home screen
- shows an unread badge when a new message arrives
- uses a dark theme so the chat bubbles stay visible

## APK

A ready-to-install Android APK is included in the repo:

- [apk/FlutChat-release.apk](apk/FlutChat-release.apk)

The APK is the easiest way to test the app on your own phone without rebuilding the project.

## Screenshots

### Authentication

| Login | Register |
| --- | --- |
| ![Login screen](assets/screenshots/login-page.png) | ![Register screen](assets/screenshots/register-page.png) |

### Home and chats

| Home with unread chat | People list |
| --- | --- |
| ![Home screen](assets/screenshots/home-chats-unread.png) | ![People list](assets/screenshots/home-people-a.png) |

### Chat screen

| Chat thread |
| --- |
| ![Chat screen](assets/screenshots/chat-thread-phone.png) |

### Additional captures

| Filled register form | Alternate home view | Another people view |
| --- | --- | --- |
| ![Filled register form](assets/screenshots/register-filled.png) | ![Alternate home view](assets/screenshots/home-people-b.png) | ![Another people view](assets/screenshots/home-people-c.png) |

## Project Structure

```text
lib/
|-- auth/
|   |-- auth_gate.dart
|   |-- auth_service.dart
|   `-- login_or_register.dart
|-- chat/
|   `-- chat_service.dart
|-- components/
|   |-- my_button.dart
|   |-- my_drawer.dart
|   |-- my_textfield.dart
|   `-- user_tile.dart
|-- models/
|   `-- message.dart
|-- pages/
|   |-- chat_page.dart
|   |-- home_page.dart
|   |-- login_page.dart
|   |-- register_page.dart
|   `-- settings_page.dart
`-- themes/
    `-- dark_mode.dart
android/
|-- app/
|   `-- google-services.json
docs/
|-- HAD_Project_Explanation.docx
|-- Project_Explanation.md
|-- had.pdf
`-- had1.pdf
assets/
`-- screenshots/
apk/
`-- FlutChat-release.apk
```

## Firebase Setup

This app uses Firebase in two main places:

- **Firebase Authentication** for user accounts
- **Cloud Firestore** for user profiles, messages, unread counters, and chat previews

### Authentication

Firebase Auth is used for:

- creating accounts with `createUserWithEmailAndPassword()`
- signing in with `signInWithEmailAndPassword()`
- logging out with `signOut()`
- listening to auth state using `authStateChanges()`

### Firestore collections

The app uses two main Firestore areas:

- `Users`
- `chat_rooms`

`Users` stores the registered user list.  
`chat_rooms` stores the actual message history between two users.

Conversation previews are stored under:

- `Users/{uid}/conversations/{otherUserID}`

Those preview docs hold:

- the other user ID and email
- the latest message
- the last activity timestamp
- the unread count

## How It Works

1. The app starts and initializes Firebase.
2. `AuthGate` checks whether a user is signed in.
3. If signed out, the login/register flow is shown.
4. If signed in, the home screen loads.
5. The home screen shows:
   - chats with unread messages first
   - a people list below for starting new conversations
6. Opening a chat loads messages from Firestore.
7. Sending a message writes the message to Firestore, updates the sender preview, and increments the receiver unread count.
8. When the receiver opens the chat, the unread count resets.

## Firebase Data Model

```text
Users
|-- {uid}
|   |-- uid
|   |-- email
|   `-- conversations
|       `-- {otherUserID}
|           |-- otherUserID
|           |-- otherUserEmail
|           |-- lastMessage
|           |-- lastMessageTimestamp
|           `-- unreadCount

chat_rooms
`-- {sortedUserIdPair}
    `-- messages
        `-- {messageDoc}
            |-- senderID
            |-- senderEmail
            |-- receiverID
            |-- message
            `-- timestamp
```

## Design Notes

- Dark UI was chosen to make message bubbles easier to read.
- Sent messages use a brighter teal bubble.
- Received messages use a darker bubble with light text.
- The home screen is split into:
  - `Chats` for active/unread conversations
  - `People` for starting a new chat
- The app stays intentionally simple so the Firebase flow is easy to study.

## How To Run From Source

1. Open the project in Android Studio or VS Code.
2. Make sure Flutter, Dart, and Android SDK tools are installed.
3. Confirm this file exists:
   - `android/app/google-services.json`
4. In a terminal inside the project folder, run:

```powershell
flutter pub get
flutter run
```

## How To Install The APK On A Phone

1. Copy `apk/FlutChat-release.apk` to your Android phone.
2. Enable installation from unknown sources if your phone asks for it.
3. Open the APK from your file manager.
4. Tap install.
5. Launch the app and sign in or register.

## Documentation

If you want the full technical explanation, open:

- [docs/Project_Explanation.md](docs/Project_Explanation.md)
- [docs/HAD_Project_Explanation.docx](docs/HAD_Project_Explanation.docx)
- [docs/had.pdf](docs/had.pdf)
- [docs/had1.pdf](docs/had1.pdf)

That document covers:

- project structure
- Firebase implementation
- Firestore data model
- app flow
- UI and theme setup
- explanation of the main Dart files

## Tech Stack

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Android Studio for building/testing

## Notes

- The repository includes a ready APK for testing.
- The source is intentionally kept simple for study and demonstration.
- If you want to use your own Firebase project, replace `android/app/google-services.json` and rebuild the app.
