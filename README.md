# Flutter Notes App with Supabase & Riverpod

This is a premium-feeling Notes application built with Flutter, Supabase, and Riverpod.

## 🚀 Features

- **Authentication**: Secure Email/Password Signup and Login (Supabase Auth).
- **CRUD Operations**: Create, Read, Update, Delete notes securely.
- **Search**: Client-side search by title.
- **State Management**: Robust state handling with Flutter Riverpod.
- **UI/UX**: Modern, clean design with grid layout and validation.
- **Security**: Row Level Security (RLS) ensures users only see their own notes.

## 🛠 Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **Backend**: [Supabase](https://supabase.com) (Auth + Database)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Routing**: [GoRouter](https://pub.dev/packages/go_router)
- **Icons**: [Cupertino Icons](https://pub.dev/packages/cupertino_icons)

## 📦 Setup & Installation

### 1. Prerequisites

- Flutter SDK (Latest Stable)
- Android Studio / Android Emulator (for APK)
- A Supabase Project

### 2. Supabase Configuration

1.  Create a new project on [Supabase](https://supabase.com).
2.  Go to the **SQL Editor** and run the following script to set up the database and security:

```sql
-- Create the Notes table
create table notes (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  title text,
  content text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable Row Level Security (RLS)
alter table notes enable row level security;

-- Create Policy: Users can only see their own notes
create policy "Users can view thier own notes" on notes
  for select using (auth.uid() = user_id);

-- Create Policy: Users can insert their own notes
create policy "Users can create their own notes" on notes
  for insert with check (auth.uid() = user_id);

-- Create Policy: Users can update their own notes
create policy "Users can update their own notes" on notes
  for update using (auth.uid() = user_id);

-- Create Policy: Users can delete their own notes
create policy "Users can delete their own notes" on notes
  for delete using (auth.uid() = user_id);
```

### 3. App Configuration

1.  Open `lib/core/constants/supabase_constants.dart`.
2.  Replace `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_ANON_KEY` with your project credentials (found in Supabase Settings > API).

### 4. Run Locally

```bash
flutter pub get
flutter run
```

### 5. Build APK

```bash
flutter build apk --release
```

[Download APK](https://drive.google.com/file/d/1wNX4_mbZ5_07cYFcmCuDc-MYZjn4HWzr/view?usp=sharing)

## 📱 Screenshots

<table>
  <tr>
    <td><img src="https://res.cloudinary.com/dck7ucle5/image/upload/v1767717448/appcrew/1.jpg" width="300"></td>
    <td><img src="https://res.cloudinary.com/dck7ucle5/image/upload/v1767717448/appcrew/2.jpg" width="300"></td>
    <td><img src="https://res.cloudinary.com/dck7ucle5/image/upload/v1767717448/appcrew/3.jpg" width="300"></td>
    <td><img src="https://res.cloudinary.com/dck7ucle5/image/upload/v1767717448/appcrew/4.jpg" width="300"></td>
    <td><img src="https://res.cloudinary.com/dck7ucle5/image/upload/v1767717448/appcrew/5.jpg" width="300"></td>
  </tr>
</table>


