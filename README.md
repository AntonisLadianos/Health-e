# Health-e 📱

![License](https://img.shields.io/badge/license-MIT-green) ![Version](https://img.shields.io/badge/version-1.0-blue)

Health-e is a Flutter app that helps people with chronic conditions or pain track their symptoms and pain levels every day. Entries appear in a calendar and in charts, so patients and doctors can quickly see how things change over time.

I built it as my BSc thesis in Informatics Engineering, during my internship.

## Features

- Log symptoms and pain, with dates and intensity
- Calendar view of past entries
- Charts of symptoms and pain over time
- Pain severity questionnaire
- List of chronic conditions
- Local accounts with salted, hashed passwords

## Built with

- **Flutter** and **Dart**
- **Provider** for state management
- **SQLite** (sqflite) for local storage
- **Syncfusion** charts and calendar

## Getting started

```bash
git clone https://github.com/AntonisLadianos/Health-e.git
cd Health-e
flutter pub get
flutter run
```

Run the tests with `flutter test`.

## Known limitations

- All data stays on the device. There is no backend or sync.
- The local database is not encrypted.
- A forgotten password cannot be recovered. Doing that safely needs a server that can verify the user's email.

## License

MIT. See [LICENSE](LICENSE).
