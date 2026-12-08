# reelmind

A new Flutter project.

## Accounts

The person icon in the feed opens email registration and sign-in. Guest quiz answers stay on the device. Signed-in answers belong to the account and load when the learner signs in on another device or reopens the app. Signing out returns to the device's guest progress and revokes that device's session.

Tap the **Answered · Correct** counter on any lesson to open **Lesson progress**. Continue with the first unanswered lesson or answer all remaining questions in feed order. If you leave early, the next round picks up with the unanswered questions. Once you’ve answered every question, you can practice the full set again. You can also retry just the questions you missed.

Tap the bookmark on a lesson to save or remove it. Open **Lessons → Saved lessons** to revisit a saved lesson. Guest bookmarks stay on the device. Account bookmarks load when you sign in on another device.

In **Lessons**, search by title or topic and filter by **Unanswered quizzes** or **Missed questions**. Either filter works with **Saved lessons**. Tap a result to revisit the lesson, or start a round for the matching questions in feed order. Each answer updates your progress, even if you leave early. A correct answer removes the lesson from **Missed questions**.

After a round, expand a question under **Answers this round** to see your answer and its explanation. Select **Open lesson in feed** to return to that question’s lesson. Missed questions also show the correct answer. If you retry them, the next summary shows the answers from that retry.

### Run the account service locally

From the project root on Windows, use Python 3.10 or later to start the Django API and its SQLite database.

```powershell
python -m venv backend/.venv
backend/.venv/Scripts/python -m pip install -r backend/requirements.txt
backend/.venv/Scripts/python backend/manage.py migrate
backend/.venv/Scripts/python backend/manage.py runserver 127.0.0.1:8000
```

On macOS and Linux, the virtual environment's interpreter is `backend/.venv/bin/python`. Run `flutter run -d chrome` in a second terminal. Debug builds use the local API on port 8000. For Android development, `adb reverse tcp:8000 tcp:8000` connects the device's loopback port to the development machine. Linux desktop builds also need the secure storage plugin's libsecret development library and a running keyring.

### Connect a release build

A web release uses its own origin for `/api/accounts/`. Route that path to the Django WSGI application `accounts.wsgi:application` with `backend` on the Python path. For native releases or an API on another origin, provide its public HTTPS origin at build time, for example `--dart-define=REELMIND_API_URL=https://accounts.example.com`.

Set `REELMIND_ENV=production`, a persistent random `DJANGO_SECRET_KEY`, and `DJANGO_ALLOWED_HOSTS` for the server. For a web app on a separate origin, set `REELMIND_WEB_ORIGINS` to its HTTPS origin. The host and origin settings accept comma-separated values. Set `REELMIND_DB_PATH` to a persistent SQLite file, run the migrations and serve the API over HTTPS. Sessions expire after seven days.

Run the API tests with `python backend/manage.py test accounts` in the backend environment and the Flutter tests with `flutter test`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
