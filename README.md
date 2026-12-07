# CodeAlpha Flashcard Quiz App

A flashcard app for studying, built with Flutter. The question floats inside a glowing moon on a calm night beach, and tapping the moon flips it to reveal the answer. Built as **Task 1** of the CodeAlpha App Development Internship.

## Features
- Question shown inside a floating moon on a realistic night beach background
- Tap the moon to flip it and see the answer, or use the "Show Answer" button
- "Next" and "Previous" buttons to move between cards
- Add, edit and delete your own flashcards
- Shuffle button to mix the cards
- Quiz mode: mark each card "I knew it" or "Still learning" and see your final score
- Progress bar showing how far through the deck you are
- Cards are saved on the device, so they are still there after closing the app
- Friendly message when the deck is empty
- Animated light ripples on the sea and a clean Material 3 design

## Screenshots
| Question | Answer |
|---|---|
| ![Screenshot 1](screenshots/screenshot1.png) | ![Screenshot 2](screenshots/screenshot2.png) |

| Add card | Quiz score |
|---|---|
| ![Screenshot 3](screenshots/screenshot3.png) | ![Screenshot 4](screenshots/screenshot4.png) |

## Tech Stack
- Flutter (Dart)
- shared_preferences (local storage)
- google_fonts (Poppins font)
- Material 3

## How to Run
1. Install [Flutter](https://docs.flutter.dev/get-started/install)
2. Clone this repository:
   ```
   git clone https://github.com/ashnuarr/CodeAlpha_FlashcardApp.git
   ```
3. Go into the folder and run:
   ```
   cd CodeAlpha_FlashcardApp
   flutter pub get
   flutter run -d chrome
   ```

## Author
Ashnu - [GitHub](https://github.com/ashnuarr)

## Internship
Completed as part of the App Development Internship at [CodeAlpha](https://www.codealpha.tech).