# CORDRILA Operations & Cash Tracker

Flutter Web + Firebase starter application for station-wise expense and operational tracking.

## Excel mapped modules

1. Petty Cash
2. Vehicle Run Data
3. Delivery Associate Run
4. UTR Staff Data
5. Stations

The uploaded Excel contains 6 stations:

- ALWD - Alwaye
- COKD - Kakkanad
- KTUI - Pattimattom
- TRVM - Kozhenchery
- TRVY - Ranni
- TVCY - Thiruvanathapuram

## Firebase setup

Enable:

- Firebase Authentication: Email/password
- Cloud Firestore
- Firebase Hosting

Run:

```bash
flutterfire configure
```

This will replace `lib/firebase_options.dart` with your actual Firebase configuration.

## Firestore collections

- users
- stations
- expense_categories
- expenses
- station_requests
- category_requests
- notifications

Use `seed/firestore_seed.json` to create initial stations and categories.

## User roles

Admin:

- Can view all stations and all expenses
- Can approve requests
- Can manage stations, users, and categories

Station user:

- Can add expenses only for assigned station
- Can create expenses only for today or yesterday in Flutter UI
- Can request new station/category

## Deploy

```bash
flutter pub get
flutter build web
firebase deploy
```
