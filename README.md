# NutriLens — Food-Recognition Diet App for Gym Users

> **Know what you eat, before you eat it.**

NutriLens is a modern, dark-mode-first Flutter application designed for gym-goers, fitness enthusiasts, and diet-conscious individuals. By pointing your camera at a meal or drink, NutriLens automatically validates that the photo contains edible food, recognizes the dish and category, estimates calories and macros (protein, carbs, fat), and logs consumption against personalized daily targets calculated via the **Mifflin–St Jeor** formula.

---

## 🌟 Core Features

- 📸 **F1 — Photo Capture & Gallery Import:** Capture live camera photos with torch control or import existing food photos from gallery.
- 🚫 **F2 — Food-Only Image Validation:** Automatically rejects non-food photos (objects, screenshots, animals, empty plates) with friendly UI feedback.
- 🤖 **F3 — Multimodal Gemini Vision AI:** Powered by Google's `gemini-2.0-flash` model for instant dish identification and macro estimation in structured minified JSON format.
- 📊 **F4 — Dynamic Result Card:** Displays food name, confidence percentage badge, total calories, protein, carbs, and fat breakdown.
- 🎚️ **F5 — Live Portion Adjuster:** Interactive slider and quick multiplier chips (`0.5x`, `1.0x`, `1.5x`, `2.0x`) with linear macro recalculation.
- 📦 **F6 — Barcode Scanning & Open Food Facts:** On-device barcode lookup for packaged grocery products.
- 🔍 **F7 — Manual USDA Food Search Fallback:** Search verified USDA FoodData Central database when manual entry or correction is preferred.
- 📈 **F8 — Daily Dashboard & Calorie Ring:** Real-time donut chart calorie progress, macro progress bars, and logged meal feed.
- ⚙️ **F9 — Mifflin–St Jeor Goal Setup:** Automated BMR, TDEE, and macro target calculation (Fat Loss, Maintain, Muscle Gain).
- ☁️ **F10 — Auth & Firestore Sync:** Firebase Auth email + Google Sign-In with guest mode offline caching.
- 📅 **F11 — Meal History & Management:** Date navigation with swipe-to-delete and instant undo capability.

---

## 🎨 Design System

- **Primary Accent:** Emerald Mint (`#12D18E`)
- **Default Theme:** Dark Mode (`#0B0F14` background, `#141A21` surface)
- **Typography:** `Inter` via `google_fonts` with tabular numeric figures for macro clarity
- **Navigation:** Bottom navigation bar with center Scan FAB

---

## 🛠️ Architecture & Project Structure

NutriLens follows a feature-first Clean Architecture pattern using **Riverpod** for state management and **go_router** for declarative navigation.

```
lib/
├─ main.dart                         # Entrypoint, Hive init, Firebase fallback
├─ app.dart                          # MaterialApp.router, theme configuration
├─ core/
│  ├─ config/env.dart               # Environment keys via --dart-define
│  ├─ theme/                        # AppColors, AppTypography, AppTheme
│  ├─ router/app_router.dart        # go_router declarative shell & navigation
│  ├─ network/dio_client.dart       # Central Dio HTTP client & error handler
│  ├─ errors/failures.dart          # Typed failure classes
│  ├─ utils/nutrition_calculator.dart # Mifflin-St Jeor BMR, TDEE, macro formulas
│  └─ widgets/                      # CustomButton, MacroRingDashboard, ShimmerSkeleton
├─ models/                          # Nutrition, FoodResult, MealEntry, UserProfile
├─ services/
│  ├─ firebase/                     # AuthRepository, FirestoreRepository
│  ├─ nutrition/                    # OpenFoodFactsService, UsdaService
│  └─ local/                        # LocalStorageService (SharedPreferences / Hive)
└─ features/
   ├─ scan/                         # CameraScreen, AnalyzingScreen, ResultScreen, RejectedScreen
   ├─ barcode/                      # BarcodeScannerScreen
   ├─ search/                       # ManualSearchScreen
   ├─ onboarding/                   # OnboardingScreen
   ├─ auth/                         # AuthScreen
   ├─ diary/                        # DashboardScreen
   ├─ history/                      # HistoryScreen
   └─ profile/                      # ProfileScreen
```

---

## 🔑 Environment Configuration & API Keys

NutriLens strictly enforces zero hardcoded secrets. Inject API keys at build time using `--dart-define`:

### Required Keys:
1. **Google Gemini API Key:** Obtain free from [Google AI Studio](https://aistudio.google.com/).
2. **USDA FoodData Central API Key:** Obtain free from [USDA API Signup](https://fdc.nal.usda.gov/api-key-signup.html).

### Local Running / Testing Command:
```bash
flutter run \
  --dart-define=GEMINI_API_KEY=YOUR_GEMINI_KEY \
  --dart-define=USDA_API_KEY=YOUR_USDA_KEY
```

---

## ☁️ Codemagic CI/CD Build Setup

NutriLens includes a production-ready `codemagic.yaml` pipeline configured for automated MAC/Linux cloud builds.

### Setting up Codemagic:
1. Connect your repository to **Codemagic**.
2. Add global environment variables (or Environment variable group) containing:
   - `GEMINI_API_KEY` = your secret key
   - `USDA_API_KEY` = your secret key
   - `GOOGLE_SERVICES_JSON` = base64 encoded string of `android/app/google-services.json`
3. Trigger the **android-build** workflow to compile release `.apk` and `.aab` binaries.

---

## 🧪 Testing

Run automated unit and widget tests:

```bash
# Run all unit & widget tests
flutter test
```

### Included Tests:
- `test/unit/nutrition_calculator_test.dart` — Mifflin–St Jeor BMR, TDEE, goal target math.
- `test/unit/gemini_service_test.dart` — Gemini JSON schema parsing & non-food rejection logic.
- `test/unit/portion_math_test.dart` — Linear portion multiplier scaling.
- `test/widget/macro_ring_test.dart` — Calorie ring and progress bar rendering.
- `test/widget/rejected_screen_test.dart` — Rejection UI and action button rendering.

---

## 🧠 Optional Phase 2: On-Device TFLite Classifier

Inside `notebooks/food_classifier_training.ipynb`, you will find a self-contained Google Colab notebook for training a MobileNetV3-Small binary classifier (`food` vs `not_food`) on Food-101 and exporting `food_filter.tflite` (<5MB).
