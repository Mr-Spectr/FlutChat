# HAD Project Explanation

## Overview

FlutChat is a simple Flutter + Firebase chat app built around email/password authentication and Cloud Firestore messaging. The project is intentionally small and clean so the Firebase flow, app structure, and UI logic are easy to understand.

## Project Structure

The codebase is split into a few focused folders:

- `lib/auth/` for authentication flow
- `lib/chat/` for chat and unread logic
- `lib/components/` for reusable widgets
- `lib/models/` for app data models
- `lib/pages/` for the actual screens
- `lib/themes/` for dark UI styling

### What each folder does

- `auth/` handles login, registration, logout, and deciding which screen to show.
- `chat/` handles message sending, reading, unread counts, and chat previews.
- `components/` stores reusable UI pieces like buttons, text fields, and chat tiles.
- `models/` contains the message model used when saving data to Firestore.
- `pages/` contains the login, register, home, chat, and settings screens.
- `themes/` defines the dark theme and color choices.

## Firebase Implementation

The app uses Firebase in two main ways:

### 1. Firebase Authentication

Authentication is used for:

- creating new accounts with email and password
- signing users in
- signing users out
- listening to auth state changes so the app can automatically switch screens

The important Firebase Auth methods used are:

- `createUserWithEmailAndPassword()`
- `signInWithEmailAndPassword()`
- `signOut()`
- `authStateChanges()`

### 2. Cloud Firestore

Firestore stores:

- registered user profiles
- chat messages
- chat previews
- unread message counts

The main Firestore areas are:

- `Users`
- `chat_rooms`

## Firestore Data Model

### Users

Each user document stores:

- `uid`
- `email`

It also has a `conversations` subcollection for chat preview data.

### Conversation previews

Each preview document stores:

- `otherUserID`
- `otherUserEmail`
- `lastMessage`
- `lastMessageTimestamp`
- `unreadCount`

These preview docs are what let the home screen show unread badges and sort active chats to the top.

### Chat rooms

Messages are stored in:

- `chat_rooms/{sortedUserIdPair}/messages`

Each message contains:

- sender ID
- sender email
- receiver ID
- message text
- timestamp

## How the App Works

### Startup

1. The app starts.
2. Firebase is initialized.
3. The app checks whether a user is signed in.
4. If signed in, the home page opens.
5. If not, the login/register flow is shown.

### Registration

1. The user enters email and password.
2. The app creates a Firebase Auth account.
3. A Firestore user document is saved.
4. The user is taken to the home screen.

### Login

1. The user enters email and password.
2. Firebase Auth checks the credentials.
3. If valid, the user goes to the home screen.

### Home screen

The home page shows two sections:

- `Chats` for active conversations
- `People` for starting new chats

Chats with unread messages appear at the top.

### Chat screen

1. The message stream is loaded from Firestore.
2. New messages appear live.
3. Sending a message writes to Firestore.
4. The receiver's unread count increases.
5. When the chat opens, the unread count is cleared.

## Unread Message Logic

Unread tracking is stored in the conversation preview document.

- If User A sends a message to User B, User B's `unreadCount` increases.
- When User B opens that conversation, the count is reset to zero.

This gives the app:

- unread badges
- top sorting for active chats
- a basic inbox-style experience

## UI and Design

The app uses a dark theme because:

- it makes the chat bubbles easier to see
- it gives the app a cleaner mobile look
- it works better for screenshots and demo videos

The color setup keeps:

- sent messages in a brighter teal
- received messages in a darker bubble
- text readable in both cases

## Main Files

- `main.dart` initializes Firebase and starts the app.
- `auth_gate.dart` chooses between auth screens and the home screen.
- `auth_service.dart` wraps Firebase Auth actions.
- `chat_service.dart` handles chat writes, reads, previews, and unread state.
- `home_page.dart` shows chats and people.
- `chat_page.dart` displays the conversation and marks it as read.
- `dark_mode.dart` defines the theme.

## Summary

FlutChat is a simple learning project that demonstrates how to combine Flutter, Firebase Authentication, and Cloud Firestore into a working chat application. The structure is intentionally small, the data model is simple, and the UI is readable on mobile devices.
