# Asciiverse patches

GNU Typist 2.10.1, from the signed release tarball at
<https://ftp.gnu.org/gnu/gtypist/>, packaged for the Asciiverse. The
first commit is the tarball as released.

GNU Typist is a classic: the tutor, its lessons and its screens are
upstream's, unchanged. The one source change is small and meant for
upstream.

## Source

- **Default lesson found through `GTYPIST_PATH`.** gtypist already
  searches `GTYPIST_PATH` for a lesson named on the command line, but
  with no lesson named it only looked in the directory compiled in at
  build time. Now it searches `GTYPIST_PATH` for `gtypist.typ` first and
  falls back to the compiled-in directory as before. This lets an
  install that isn't in its configured prefix, like av's, open the main
  course, with or without options such as `-b`. (`src/gtypist.c`)
- **Windows: lessons beside the program** (since 2.10.1-av.3). Upstream's
  MinGW build reads lessons from a `lessons` folder under the current
  folder; ours reads the `lessons` folder beside `gtypist.exe`, wherever
  it is started from. Windows only. (`src/gtypist.c`)

## Packaging

- Built by `asciiverse/build.sh`: upstream's configure with `--prefix=/usr
  --disable-nls`, then `make -C src`. Only the program is built; the
  lessons are plain files, and the manual ships as upstream's HTML.
- **No translations of the program's own messages** (NLS off): they
  need gettext catalogues at a fixed path, which an av install can't
  provide. All the lessons, including the Spanish, Czech, Romanian,
  Russian and KTouch ones, are included and work.
- The av archive holds a start script, the binary and lessons in `lib/`,
  and the manual in `doc/`. The start script adds `lib/lessons` to
  `GTYPIST_PATH`, so `gtypist esp.typ` and the like work.
- Personal bests and settings stay where upstream keeps them:
  `~/.gtypist-bestlog` and `~/.gtypistrc`.
- Linux builds are static (Alpine). Alpine has the wide-character
  `ncurses.h` only at the top of `/usr/include`, and on macOS the
  system's ncurses is used; on both, `asciiverse/build.sh` puts them
  under the `ncursesw` names configure looks for.

## Windows (since 2.10.1-av.3)

- `gtypist-<target>.zip` for Windows x64 and ARM64
  (`x86_64-pc-windows-gnu`, `aarch64-pc-windows-gnu`): `gtypist.exe` at
  the top, `lessons/` beside it, the manual in `doc/`. Built in MSYS2 with
  clang by `asciiverse/build-windows.sh` the way upstream's
  `configure-w32` builds it (`MINGW` defined, wide characters), against
  PDCurses 3.9 (`asciiverse/win-pdcurses.sh`, pinned by its commit), which
  draws in the Windows console, with PDCurses and libiconv linked
  statically. NLS is off, as on the other platforms.
- `src/utf8.c`, `src/infoview.c`, Windows only: `wint_t` and `wchar_t`
  are 16 bits there, so `get_wch()` fills a `wint_t` that is then copied
  to the `int`, and the info screen keeps its key in an `int`, the type
  `get_widech()` writes (it wrote 4 bytes into a 2-byte `wchar_t`);
  `MultiByteToWideChar()` gets 0, not `NULL`, for its size. (Upstream's
  gcc only warned; clang refuses.)
- Settings and personal bests are where upstream's Windows code keeps
  them: `gtypistrc` and `gtypist-bestlog` in `%APPDATA%`.
