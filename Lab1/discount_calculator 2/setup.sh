#!/bin/bash
# Ruleaza o singura data, din folderul proiectului:  bash setup.sh
# Genereaza folderul android/ (compatibil cu Flutter-ul instalat la tine)
# fara sa strice lib/main.dart.
set -e
cp lib/main.dart /tmp/main_backup.dart
flutter create --project-name discount_calculator --platforms=android .
cp /tmp/main_backup.dart lib/main.dart
flutter pub get
echo ""
echo "Gata. Alege emulatorul Pixel in Android Studio / VS Code si apasa Run."
