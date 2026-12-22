#!/bin/sh
# Windows (MSYS2, CC set): gtypist.exe the way upstream's configure-w32
# builds it (MINGW defined, PDCurses in the console, wide characters), but
# with clang, PDCurses 3.9 (asciiverse/win-pdcurses.sh) and libiconv linked
# statically, and NLS off as on the other platforms. Upstream's Windows
# code keeps gtypistrc and gtypist-bestlog in %APPDATA%; the lessons are
# read from the lessons folder beside the program (PATCHES.md).
set -eu
cd "$(dirname "$0")/.."
sh asciiverse/win-pdcurses.sh
pdc=$(cygpath -m "$PWD/build/pdcurses")
mkdir -p build/win
cat > build/win/config.h <<'H'
#define PACKAGE "gtypist"
#define VERSION "2.10.1"
#define HAVE_PDCURSES 1
H
rm -f gtypist.exe
"${CC:-cc}" -std=gnu11 -O2 -DHAVE_CONFIG_H -DMINGW -DPDC_WIDE -DPDC_FORCE_UTF8 \
  -I"$pdc" -Ibuild/win -Isrc -o gtypist.exe src/error.c src/script.c \
  src/cursmenu.c src/gtypist.c src/getopt.c src/getopt1.c src/utf8.c \
  src/speedbox.c src/infoview.c src/banner.c src/cmdline.c \
  "$pdc/pdcurses.a" -static -s -liconv
echo "built gtypist.exe"
