#!/bin/bash
if [ ! -d "scripts" ]; then
  cd ..
fi

./flutterw clean

sed -i 's|plugins/services_.*|plugins/services_google|g' "pubspec.yaml"
sed -i 's|plugins/report_.*|plugins/report_crashlytics|g' "pubspec.yaml"

./flutterw pub get

mkdir flavors
cp pubspec.lock flavors/pubspec_play.lock
cp pubspec.yaml flavors/pubspec_play.yaml
