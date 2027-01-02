#!/usr/bin/env sh

set -eu

find components -iname '*.qml' | xargs /usr/local/lib/qt6/bin/qmlformat -i
find plugin -type f \( -iname '*.hpp' -o -iname '*.cpp' \) -exec clang-format -i {} +
