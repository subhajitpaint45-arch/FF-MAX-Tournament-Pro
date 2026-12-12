# FF MAX Tournament Pro — Flutter source starter

यह source-code starter ZIP है, installable APK नहीं। इस environment में Flutter/Android build tools उपलब्ध नहीं हैं।

## Setup
1. Computer पर Flutter SDK और Android Studio install करें.
2. इस folder में terminal खोलें: `flutter create .`
3. `flutter pub get`
4. `dart pub global activate flutterfire_cli`
5. `flutterfire configure` चलाकर Firebase project `ff-tournament-pro-2a88f` चुनें.
6. `lib/main.dart` में `import 'firebase_options.dart';` जोड़ें और Firebase.initializeApp को `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` करें.
7. Firebase Authentication में Email/Password enabled रखें.
8. Firestore Rules में `firestore.rules` publish करें.
9. `flutter build apk --release`

## Admin सुरक्षा
दिया गया Admin email Firebase Auth में user मात्र है; इससे अपने-आप Admin अधिकार नहीं मिलते। Admin custom claim (`admin: true`) trusted server पर Firebase Admin SDK से assign करना होगा। Client app में email देखकर Admin अधिकार न दें। Firestore rules उसी secure claim को check करती हैं.

## Tournament data fields
`tournaments` collection: `title`, `mode` (Solo/Duo/Squad), `status` (upcoming/completed), `scheduleText`, `slots`, `prizeDescription`, `sponsorName`.
यह starter केवल free-entry और sponsor-funded model के लिए है। इसमें entry fee, deposits, betting या player-funded prize pool नहीं है। Launch से पहले applicable law और game publisher rules की qualified review लें.
