#!/bin/sh
# Flutter web normally fetches the Hindi font from Google at run time. Bundle it into the
# build in the current folder, so the app also displays where outside requests are blocked.
set -eu

fonts=$(grep -oE '(notosans|notosansdevanagari|roboto)/v[0-9]+/[A-Za-z0-9_.-]+[.](ttf|woff2)' main.dart.js | sort -u)
test -n "$fonts"
for font in $fonts; do
  curl -fsS --retry 3 --create-dirs -o "fonts/$font" "https://fonts.gstatic.com/s/$font"
done
# curl creates private folders, which the web server could not read.
chmod -R a+rX fonts

sed -i 's|_flutter.loader.load({|_flutter.loader.load({config: {fontFallbackBaseUrl: "/fonts/"},|' flutter_bootstrap.js
grep -q 'fontFallbackBaseUrl: "/fonts/"' flutter_bootstrap.js
