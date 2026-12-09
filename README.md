# ScamSathi

**Your friendly companion to detect, report and learn about online scams.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?logo=nodedotjs&logoColor=white)
![Express](https://img.shields.io/badge/Express-000000?logo=express&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-47A248?logo=mongodb&logoColor=white)
![Google Gemini](https://img.shields.io/badge/Gemini_AI-8E75B2?logo=googlegemini&logoColor=white)

ScamSathi is a mobile and web app that helps people in India spot scams before they lose money. Paste a suspicious message or link, upload a screenshot, or scan a QR code, and the app shows how risky it is, explains why, and tells you what to do next. It works in **English, Hindi and Marathi**.

**[Try the live web app](https://ephemeral-zuccutto-5dc67b.netlify.app)** | **[Download the Android APK](https://github.com/madhurigulbhile/scam_sathi/build\app\outputs\flutter-apk\app-release.apk)**

---

## Why ScamSathi?

Fake KYC messages, UPI "collect" requests, fake job offers, parcel and "digital arrest" calls target everyday users. Most people cannot tell a scam from a real message in the moment. ScamSathi gives one clear verdict with simple reasons, so users can stop and verify before they click, pay or share an OTP.

## Features

| Feature | What it does |
| --- | --- |
| **Scam Message Checker** | Paste an SMS, WhatsApp or email message. It is checked by an offline rule engine, by Gemini AI, and for dangerous links, then combined into one verdict with reasons and recommendations. |
| **Screenshot Scanner** | Upload a screenshot of a chat or message. The AI reads the text in the image and runs the same checks. |
| **Check Suspicious Links** | Checks a link against the URLhaus malware database, community reports and common scam patterns (shortened links, fake brand names, risky domains and more). |
| **QR Code Scanner** | Scans QR codes with the camera and identifies whether they contain a link, a UPI payment request or plain text, then checks them. |
| **Community Reports** | Check or report phone numbers, UPI IDs and links. Reports from users warn others. |
| **Scan History** | Every scan is saved on the device, with filters for links and messages. |
| **Emergency Help** | Quick guidance and helpline information if you have already been scammed. |
| **Learn About Scams** | Short safety tips on OTPs, links, payments, fake jobs and reporting cybercrime. |
| **Awareness Quiz** | A quiz of 10 questions per round, picked from a larger question bank. Questions do not repeat until the bank is used up. |
| **Login** | Secure sign-up and login with JWT authentication. |
| **Multi-language** | English, Hindi and Marathi. |

## Screenshots

| Home | Message Checker | Screenshot Scanner |
| :---: | :---: | :---: |
| ![Home](screenshots/home.png) | ![Message Checker](screenshots/message-checker.png) | ![Screenshot Scanner](screenshots/screenshot-scanner.png) |

| Link Checker | QR Scanner | Community Reports |
| :---: | :---: | :---: |
| ![Link Checker](screenshots/link-checker.png) | ![QR Scanner](screenshots/qr-scanner.png) | ![Community Reports](screenshots/community-reports.png) |

| Scan History | Learn About Scams | Quiz |
| :---: | :---: | :---: |
| ![Scan History](screenshots/scan-history.png) | ![Learn About Scams](screenshots/learns.png) | ![Quiz](screenshots/quiz.png) |

## How it works

**Scam Message Checker and Screenshot Scanner**

1. **Rule engine (offline):** looks for known scam patterns such as OTP requests, urgency, fake KYC, digital arrest, fake jobs, prize and lottery messages, loan harassment, remote-access apps, APK files and link shorteners.
2. **AI analysis:** the backend sends the text (or the image) to Gemini, which returns a risk level, score, scam categories, warning signs and recommendations.
3. **Link check:** any links in the message are checked against a threat database.
4. **Combined verdict:** the three results are merged into one clear verdict card with the top reasons.

**Check Suspicious Links**

1. Checks the URLhaus malware database through the backend.
2. Looks for warning signs in the link itself, such as shortened links, IP addresses, look-alike brand names and risky domain endings.
3. Looks up community reports for the same link.
4. Shows a risk score with the reasons.

## Tech stack

| Layer | Technology |
| --- | --- |
| App | Flutter (Android, web) |
| Backend | Node.js, Express 5 |
| Database | MongoDB (Atlas) with Mongoose |
| AI | Google Gemini (through the backend) |
| Auth | JWT |
| Threat data | URLhaus, community reports |
| Local storage | shared_preferences |
| QR scanning | mobile_scanner |
| Hosting | Netlify (web), cloud-hosted backend |

## Project structure

```text
scam_sathi/
├── lib/
│   ├── main.dart                        # App entry, home screen, learn screen
│   ├── config.dart                      # Backend URL (apiBase)
│   ├── auth_service.dart                # Login token handling
│   ├── login_screen.dart
│   ├── locale_controller.dart           # Language switching
│   ├── emergency_help_screen.dart
│   ├── scam_message_checker_screen.dart
│   ├── screenshot_scanner_screen.dart
│   ├── link_checker_screen.dart
│   ├── qr_scanner_screen.dart
│   ├── community_reports_screen.dart
│   ├── scan_history_screen.dart
│   ├── scan_history_storage.dart
│   ├── quiz_screen.dart
│   ├── verdict_card.dart
│   ├── scam_type_labels.dart
│   ├── models/                          # Risk result models
│   ├── services/                        # Rule engine, combined verdict, report service
│   └── l10n/                            # English, Hindi and Marathi translations
├── backend/
│   └── server.js                        # Express server (port 3000)
├── assets/
├── screenshots/                         # Images used in this README
└── pubspec.yaml
```

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Node.js](https://nodejs.org/) (LTS)
- A [MongoDB Atlas](https://www.mongodb.com/atlas) cluster
- A [Gemini API key](https://aistudio.google.com/)


### Install on Android

1. Download the APK on your Android phone using the link above.
2. Open the downloaded file.
3. If asked, allow **Install unknown apps** for your browser or file manager.
4. Tap **Install**. If Google Play Protect shows a warning, choose **Install anyway**.

The APK works on Android only.
### 1. Clone the project

```bash
git clone https://github.com/madhurigulbhile/scam_sathi.git
cd scam_sathi
```

### 2. Set up the backend

```bash
cd backend
npm install
```

Create a `backend/.env` file:

<!-- Check these variable names against your own backend/.env -->

```env
PORT=3000
MONGODB_URI=your_mongodb_atlas_connection_string
JWT_SECRET=a_long_random_secret
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=your_gemini_model_name
```

Start the server:

```bash
npm start
```

You should see `ScamSathi backend running at http://localhost:3000` and `MongoDB connected successfully!`.

### 3. Run the Flutter app

Open a second terminal in the project root:

```bash
flutter pub get
flutter run -d chrome
```

The app talks to `http://localhost:3000` by default. To use a hosted backend, change `apiBase` in `lib/config.dart`.

### Troubleshooting

- **MongoDB connection fails or times out:** in MongoDB Atlas, go to *Security → Network Access* and add your current IP address. Also check that the cluster is not paused.
- **QR scanner shows a camera error on the web:** allow camera access in the browser.

## API overview

| Endpoint | Purpose |
| --- | --- |
| `POST /check` | Checks a URL against URLhaus |
| `POST /api/scam-messages/analyze-message` | AI analysis of a message |
| `POST /api/message-links/check-message-links` | Finds and checks links inside a message |
| `POST /api/scam-image/analyze-image` | AI analysis of a screenshot |

The backend also provides routes for authentication, scan history and community reports.

## Build and deploy

**Android APK**

```bash
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`.

**Web (Netlify)**

```bash
flutter build web
```

Deploy the `build/web` folder to Netlify.

**Backend:** deploy the `backend` folder to a Node.js host, set the environment variables above, and allow the host to connect to your MongoDB Atlas cluster.

## Disclaimer

ScamSathi is a safety aid, not a guarantee. A link or message that is not flagged is not necessarily safe. Always verify through the official app or website of your bank or service provider, and never share your OTP, PIN or CVV.

If you have lost money to online fraud in India, call **1930** and report at **[cybercrime.gov.in](https://cybercrime.gov.in)** as soon as possible.

## Future improvements

- Dark mode
- More rule-engine tests
- Additional threat databases such as Google Safe Browsing
- More languages

## Author

**Madhuri Gulbhile**
GitHub: [madhurigulbhile ](https://github.com/madhurigulbhile) | LinkedIn: [madhuri-gulbhile](https://www.linkedin.com/in/madhuri-gulbhile-964436373/)
