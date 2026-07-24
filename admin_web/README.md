# NutriLens — Standalone Flutter Web Admin Control Panel

This directory contains the standalone Flutter Web admin dashboard for **NutriLens** (`nutrilens-c590d`).

It is completely separated from the mobile app codebase to ensure admin management logic is never bundled into or shipped inside the Android/iOS release packages.

---

## 🌟 Key Features

1. **Role-Gated Admin Authentication**:
   - Authenticates against Firebase Auth and strictly verifies that `users/{uid}.role == "admin"` and `disabled: false` in Firestore.
   - Non-admin users are automatically signed out and denied access with visual alerts.

2. **Dashboard Analytics (`fl_chart`)**:
   - Realtime metric cards for registered users, global foods, review queue, and system uptime.
   - Platform activity line charts and macronutrient average bar charts.

3. **User Management**:
   - Live search across users by name, email, or UID.
   - Promote / demote user roles (`admin` / `user`).
   - Ban / unban user accounts (`disabled: true` / `false`).
   - Permanently delete user document records.

4. **Global Foods Database CRUD**:
   - Manage verified USDA and custom food items (Name, Category, Calories, Protein, Carbs, Fat, Serving Size, Barcode).
   - Create, edit, and delete food items.

5. **Recognition Review Queue (Reports)**:
   - Moderation queue for user-flagged AI meal photo recognitions and low-confidence predictions.
   - Approve, resolve, or dismiss reports.

6. **Broadcast Announcements CRUD**:
   - Create and publish broadcast announcements for mobile app users.
   - Toggle Active status or remove announcements.

7. **User Feedback & Support**:
   - Read user feedback messages submitted from the mobile app and mark items as Resolved.

8. **Admin System Settings**:
   - Configure global target calculation parameters (fat loss deficit, muscle gain surplus, default calorie goal) and system maintenance flags.

---

## 🎨 Branding & Aesthetics

- **Dark Mode Palette**: Base `#0B0F14`, Surface 1 `#141A21`, Surface 2 `#1C242D`, Surface 3 `#232D38`.
- **Brand Accent**: Emerald Mint (`#12D18E`) & Emerald Bright (`#2AF0A6`).
- **Typography**: Google Fonts Inter.
- **Layout**: Responsive desktop dashboard shell with collapsable left sidebar navigation.

---

## 🛠 Local Build & Testing

### 1. Install Dependencies
```bash
cd admin_web
flutter pub get
```

### 2. Run Locally in Web Browser
```bash
flutter run -d chrome
```

### 3. Build Web Bundle (Release)
```bash
flutter build web --release
```
The production bundle will be generated in `admin_web/build/web`.

---

## 🚀 Firebase Hosting Deployment

### Manual Deployment via Firebase CLI

1. Ensure Firebase CLI is installed:
```bash
npm install -g firebase-tools
```
2. Login to Firebase:
```bash
firebase login
```
3. Deploy hosting from repository root:
```bash
firebase deploy --only hosting --project nutrilens-c590d
```

---

## ⚡ Automated CI/CD Deployment via Codemagic

The repository includes the `admin-web-deploy` workflow configured in `codemagic.yaml`:

- **Workflow Name**: `admin-web-deploy`
- **Environment**: macOS M2 / Flutter Stable / Node 20
- **Build Command**: `cd admin_web && flutter build web --release`
- **Deploy Command**: `firebase deploy --only hosting --project "nutrilens-c590d" --token "$FIREBASE_TOKEN"`

---

## 🔒 Security Rules

Firestore security rules in `firestore.rules` enforce that only authenticated users with `role == "admin"` can perform administrative reads, updates, and deletes across `users`, `foods`, `announcements`, `feedback`, and `reports` collections.
