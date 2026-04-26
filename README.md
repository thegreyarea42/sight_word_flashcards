# Sight Word Flashcards

A beautiful, minimalist Flutter application for practicing sight words using flashcards. Designed for students learning to read using evidence-based phonics approaches (UFLI) and high-frequency word lists (Dolch).

## Features

- **Heart Words**: High-frequency words with irregular parts marked with hearts to help students learn which parts they need to know "by heart."
- **Pre-built Lists**: Includes full Dolch and UFLI word lists.
- **Custom Lists**: Create, rename, and manage your own word lists and custom words.
- **Progress Tracking**: Mark words as "Practice" or "Known." The app uses a smart queue system to prioritize words that need review.
- **Clean UI**: A minimalist design focusing on the words, using the "Century Gothic" font for maximum readability for young learners.
- **Local Storage**: All your words and progress are saved locally on your device.
- **Web Support**: Fully functional as a web application.

## Getting Started

### Prerequisites

- Flutter SDK (latest version recommended)

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/sight_word_flashcards.git
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## Development

This project was built with:
- [Flutter Riverpod](https://pub.dev/packages/flutter_riverpod) for state management.
- [Shared Preferences](https://pub.dev/packages/shared_preferences) for local persistence.
- [Flutter Card Swiper](https://pub.dev/packages/flutter_card_swiper) for the flashcard interface.

## Live Demo

A live web version of the application is available at:
[https://thegreyarea42.github.io/sight_word_flashcards/](https://thegreyarea42.github.io/sight_word_flashcards/)

## Download APK

You can download the latest Android APK from the [Releases](https://github.com/thegreyarea42/sight_word_flashcards/releases) page or from the GitHub Actions artifacts.

## Deployment

This project uses GitHub Actions to automatically build and deploy the app.

### Web Deployment
Every push to the `main` branch automatically builds the web version and deploys it to GitHub Pages.

### Android APK
Every push to the `main` branch builds the release APK and uploads it as a workflow artifact. To create an official GitHub Release with the APK attached, simply push a new tag:
```bash
git tag v1.0.0
git push origin v1.0.0
```
