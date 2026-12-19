# Personal Fish configuration

A curated Fish shell toolkit with cross-distro utilities and reusable helpers.

Primarily maintained for personal use, but many utilities are **cross-distro compatible**, working on Arch, Debian/Ubuntu, and RPM-based Linux systems.

Not intended as a fully stable public plugin suite, yet mature tools are documented and may be useful to others.

---

## Highlights

`installed_packages` gives unified package inspection across Arch, Debian/Ubuntu, and RPM systems, with consistent history no matter the distro. There are also interactive history helpers with range-based cleanup, a password generator with clipboard support, kernel version checks, archive creation/extraction with pigz/zstd acceleration, and Fish file formatting through `fish_indent`. Everything here is Fisher-compatible: functions, completions, and keybindings.

---

## Installation

### Using [Fisher](https://github.com/jorgebucaran/fisher)

```
fisher install fdel-ux64/fish-config
```

---

This repo also contains a personal backup setup (`backup/` — systemd service, timer, and script) for archiving this Fish config and other local git repos. It's unrelated to the Fisher plugin and isn't retrieved by `fisher install`, it's included here just for transparency.

---

### `installed_packages` (unified dispatcher)

Automatically detects your distribution and calls the appropriate backend:

- `rpm_installed` — RPM-based systems (Fedora, RHEL, CentOS…)
- `deb_installed` — Debian-based systems (Debian, Ubuntu, Mint, Pop!_OS…)
- `arch_installed` — Arch-based systems (Arch, Manjaro, EndeavourOS…)

Single portable entry point with full feature parity across all backends — `package` search, `on DATE`, and all time-based subcommands work identically on RPM, Arch, and Debian systems.

**Usage:**

```
installed_packages [OPTION]
installed_packages days N
installed_packages on DATE
installed_packages month YYYY-MM
installed_packages month NAME YEAR
installed_packages this-week
installed_packages count [OPTION]
installed_packages since DATE [until DATE]
installed_packages package NAME
installed_packages package 'PATTERN'
installed_packages --refresh
installed_packages --backend
```

| Option              | Alias | Description                                                                        |
| ------------------- | ----- | ---------------------------------------------------------------------------------- |
| `today`             | `td`  | Packages installed today                                                           |
| `yesterday`         | `yd`  | Packages installed yesterday                                                       |
| `days N`            |       | Packages installed in the last N days (today included)                             |
| `on DATE`           |       | Packages installed on an exact date — e.g. `on 2026-05-15`                         |
| `this-week`         | `tw`  | Packages installed this calendar week (Mon → today)                                |
| `last-week`         | `lw`  | Packages installed in the last 7 days                                              |
| `this-month`        | `tm`  | Packages installed this calendar month                                             |
| `last-month`        | `lm`  | Packages installed in the previous month                                           |
| `month YYYY-MM`     |       | Packages installed in a specific month — e.g. `month 2026-06` or `month june 2026` |
| `per-day`           |       | Count packages per day                                                             |
| `per-week`          |       | Count packages per week                                                            |
| `package NAME`      |       | Full install history for an exact package name                                     |
| `package 'PATTERN'` |       | Full install history with glob — e.g. `'kern*'`, `'*lib*'`                         |

Aliases are case-insensitive (TD, Td, etc.).

| Flag        | Description                          |
| ----------- | ------------------------------------ |
| `--backend` | Show detected backend                |
| `--refresh` | Refresh cache (delegated to backend) |

**Examples:**

```
installed_packages today
installed_packages days 3
installed_packages tw
installed_packages lw
installed_packages on 2026-05-15
installed_packages month 2026-06
installed_packages month june 2026
installed_packages count this-week
installed_packages count last-week
installed_packages count on 2026-05-15
installed_packages count month 2026-06
installed_packages since 2026-02-01
installed_packages package cups
installed_packages package 'kern*'
installed_packages --backend
```

Always quote patterns containing `*`. Without quotes, Fish expands them as filesystem globs before the function sees them. Exact names like `cups` need no quotes.

---

### `rpm_installed`

Backend for RPM-based systems. Also available as a standalone plugin:
<https://github.com/fdel-ux64/fish-rpm-installed>

Lists installed RPM packages by installation date, grouped by day, with caching for faster repeated queries. Ensures consistent date parsing using the US English locale.

**Scope:** RPM-based distributions (Fedora, RHEL, CentOS…)

**Usage:**

```
rpm_installed [OPTION]
rpm_installed days N
rpm_installed on DATE
rpm_installed month YYYY-MM
rpm_installed month NAME YEAR
rpm_installed this-week
rpm_installed count [OPTION]
rpm_installed since DATE [until DATE]
rpm_installed last N
rpm_installed package NAME
rpm_installed package 'PATTERN'
rpm_installed --refresh | --cache on|off | --cache | --help
rpm_installed [OPTION] --time
rpm_installed [OPTION] --reverse
```

| Option              | Alias | Description                                                                        |
| ------------------- | ----- | ---------------------------------------------------------------------------------- |
| `today`             | `td`  | Packages installed today                                                           |
| `yesterday`         | `yd`  | Packages installed yesterday                                                       |
| `days N`            |       | Packages installed in the last N days (today included)                             |
| `on DATE`           |       | Packages installed on an exact date — e.g. `on 2026-05-15`                         |
| `this-week`         | `tw`  | Packages installed this calendar week (Mon → today)                                |
| `last-week`         | `lw`  | Packages installed in the last 7 days                                              |
| `this-month`        | `tm`  | Packages installed this calendar month                                             |
| `last-month`        | `lm`  | Packages installed in the previous month                                           |
| `month YYYY-MM`     |       | Packages installed in a specific month — e.g. `month 2026-06` or `month june 2026` |
| `last N`            |       | The N most recently installed packages, any date                                   |
| `per-day`           |       | Count packages per day                                                             |
| `per-week`          |       | Count packages per week                                                            |
| `package NAME`      |       | Full install history for an exact package name                                     |
| `package 'PATTERN'` |       | Full install history with glob — e.g. `'kern*'`, `'*lib*'`                         |

| Flag              | Description                                                                                                               |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `--refresh`       | Clear and rebuild the cache on next call (caching stays enabled)                                                          |
| `--cache on`      | Enable caching (default)                                                                                                  |
| `--cache off`     | Disable caching — RPM is queried live on every call                                                                       |
| `--cache`         | Show current cache status                                                                                                 |
| `--time`, `-t`    | Show install time (HH:MM TZ) next to each package on any date-based query. Can be placed anywhere in the arguments        |
| `--reverse`, `-r` | Show newest first. Works with date queries, `last N`, `package` and count output. Can be placed anywhere in the arguments |

**Output — date range query:**

```
    📦 Installed packages — last 7 days (rolling, today excluded)

 📆 Wed 2026-03-18  (5 packages)
    onnx-libs-1.17.0-12.fc43.x86_64
    zlib-ng-2.3.3-2.fc43.x86_64
 📆 Thu 2026-03-19  (9 packages)
    firefox-148.0.2-2.fc43.x86_64
    libtasn1-4.21.0-1.fc43.x86_64
    ...
 ────────────────────────────────────
 🔢 Total: 14 packages — last 7 days (rolling, today excluded)
 💾 Cache: session cache
```

**Output — date range query with `--time`:**

```
    📦 Installed packages — today (since midnight)

 📆 Thu 2026-07-16  (2 packages)
    06:44 CEST  rsync-3.4.4-1.fc44.x86_64
    06:44 CEST  firefox-152.0.6-1.fc44.x86_64
 ────────────────────────────────────
 🔢 Total: 2 packages — today (since midnight)
 💾 Cache: session cache
```

**Output — package search:**

```
    📦 Package history — kern*

 📆 Sat 2026-05-09  (5 packages)
    09:30 CEST  kernel-core-7.0.4-200.fc44.x86_64
    09:30 CEST  kernel-modules-7.0.4-200.fc44.x86_64
    09:30 CEST  kernel-7.0.4-200.fc44.x86_64
    ...
 📆 Thu 2026-05-14  (6 packages)
    10:50 CEST  kernel-core-7.0.6-200.fc44.x86_64
    10:50 CEST  kernel-7.0.6-200.fc44.x86_64
    ...
 ────────────────────────────────────
 🔢 11 install records matching 'kern*'
 💾 Cache: session cache
```

The filter label is always repeated in the footer, so it remains visible without scrolling up. Package search always shows install time to the minute; date-range and count queries only show it when `--time`/`-t` is passed. Cache status is shown on every listing. Output is automatically paged with `less` when it exceeds the terminal height.

`last N` shows the N most recently installed packages regardless of date. Combine it with `since`/`until` to get the N newest within a range. It cannot be combined with `count`.

**Examples:**

```
rpm_installed tw
rpm_installed lw
rpm_installed days 3
rpm_installed on 2026-05-15
rpm_installed month 2026-06
rpm_installed month june 2026
rpm_installed count this-week
rpm_installed count days 5
rpm_installed count on 2026-05-15
rpm_installed count this-month
rpm_installed count month 2026-06
rpm_installed since 2025-12-16 until 2025-12-22
rpm_installed package cups
rpm_installed package 'kern*'
rpm_installed package 'python3*'
rpm_installed --cache off
rpm_installed today --time
rpm_installed -t days 3
rpm_installed since 2026-07-01 --time
rpm_installed last 10
rpm_installed last 10 --reverse
rpm_installed days 7 -r
rpm_installed package 'kernel*' -r
rpm_installed count per-day -r
```

As before, quote any pattern with `*` or Fish will expand it as a filesystem glob first. Plain names like `cups` don't need quotes.

---

### `arch_installed`

Backend for Arch-based systems. Equivalent of `rpm_installed`, using `expac` as the data source.

**Scope:** Arch-based distributions (Arch Linux, Manjaro, EndeavourOS…)

**Dependencies:** `expac`, Fish shell, GNU date

If `expac` isn't installed, `arch_installed` prompts to install it via `sudo pacman -S expac`, no need to run it manually first.

**Usage:**

```
arch_installed [OPTION]
arch_installed days N
arch_installed on DATE
arch_installed month YYYY-MM
arch_installed month NAME YEAR
arch_installed this-week
arch_installed count [OPTION]
arch_installed since DATE [until DATE]
arch_installed last N
arch_installed package NAME
arch_installed package 'PATTERN'
arch_installed --refresh | --cache on|off | --cache | --help
arch_installed [OPTION] --time
arch_installed [OPTION] --reverse
```

| Option              | Alias | Description                                                                        |
| ------------------- | ----- | ---------------------------------------------------------------------------------- |
| `today`             | `td`  | Packages installed today                                                           |
| `yesterday`         | `yd`  | Packages installed yesterday                                                       |
| `days N`            |       | Packages installed in the last N days (today included)                             |
| `on DATE`           |       | Packages installed on an exact date — e.g. `on 2026-05-15`                         |
| `this-week`         | `tw`  | Packages installed this calendar week (Mon → today)                                |
| `last-week`         | `lw`  | Packages installed in the last 7 days                                              |
| `this-month`        | `tm`  | Packages installed this calendar month                                             |
| `last-month`        | `lm`  | Packages installed in the previous month                                           |
| `month YYYY-MM`     |       | Packages installed in a specific month — e.g. `month 2026-06` or `month june 2026` |
| `last N`            |       | The N most recently installed packages, any date                                   |
| `per-day`           |       | Count packages per day                                                             |
| `per-week`          |       | Count packages per week                                                            |
| `package NAME`      |       | Full install history for an exact package name                                     |
| `package 'PATTERN'` |       | Full install history with glob — e.g. `'linux*'`, `'*lib*'`                        |

| Flag           | Description                                                                                                        |
| -------------- | ------------------------------------------------------------------------------------------------------------------ |
| `--refresh`    | Clear and rebuild the cache on next call (caching stays enabled)                                                   |
| `--cache on`   | Enable caching (default)                                                                                           |
| `--cache off`  | Disable caching — expac is queried live on every call                                                              |
| `--cache`      | Show current cache status                                                                                          |
| `--time`, `-t` | Show install time (HH:MM TZ) next to each package on any date-based query. Can be placed anywhere in the arguments |
| `--reverse`, `-r` | Show newest first. Works with date queries, `last N`, `package` and count output. Can be placed anywhere in the arguments |

The filter label is always repeated in the footer, so it remains visible without scrolling up. Package search always shows install time to the minute; date-range and count queries only show it when `--time`/`-t` is passed. Cache status is shown on every listing. Output is automatically paged with `less` when it exceeds the terminal height.

`last N` shows the N most recently installed packages regardless of date. Combine it with `since`/`until` to get the N newest within a range. It cannot be combined with `count`.

**Examples:**

```
arch_installed tw
arch_installed lw
arch_installed days 3
arch_installed on 2026-05-15
arch_installed month 2026-06
arch_installed month june 2026
arch_installed count this-week
arch_installed count days 5
arch_installed count on 2026-05-15
arch_installed count this-month
arch_installed count month 2026-06
arch_installed since 2024-01-01 until 2024-02-01
arch_installed package filesystem
arch_installed package 'linux*'
arch_installed package '*lib*'
arch_installed --cache off
arch_installed today --time
arch_installed -t days 3
arch_installed since 2026-07-01 --time
```

Same rule applies here: quote patterns containing `*`, or Fish expands them as filesystem globs before the function runs. Plain names like `linux` don't need quotes.

---

### `deb_installed`

Backend for Debian-based systems. Equivalent of `rpm_installed`, reconstructing install timestamps from dpkg logs.

**Scope:** Debian-based distributions (Ubuntu, Debian, Linux Mint, Pop!_OS…)

**Dependencies:** Fish shell, awk, GNU date, zcat (for rotated logs)

**Backend details:** Reads `/var/log/dpkg.log` and rotated logs (`dpkg.log.*`, including `.gz`).

**Limitations:** Does not include Snap or Flatpak packages. Very old installs may be missing if logs were rotated or deleted. Both `install` and `upgrade` actions are captured — initial installs and `apt upgrade` updates both appear in results.

**Usage:**

```
deb_installed [OPTION]
deb_installed days N
deb_installed on DATE
deb_installed month YYYY-MM
deb_installed month NAME YEAR
deb_installed this-week
deb_installed count [OPTION]
deb_installed since DATE [until DATE]
deb_installed package NAME
deb_installed package 'PATTERN'
deb_installed --refresh | --cache on|off | --cache | --help
deb_installed [OPTION] --time
```

| Option              | Alias | Description                                                                        |
| ------------------- | ----- | ---------------------------------------------------------------------------------- |
| `today`             | `td`  | Packages installed today                                                           |
| `yesterday`         | `yd`  | Packages installed yesterday                                                       |
| `days N`            |       | Packages installed in the last N days (today included)                             |
| `on DATE`           |       | Packages installed on an exact date — e.g. `on 2026-05-15`                         |
| `this-week`         | `tw`  | Packages installed this calendar week (Mon → today)                                |
| `last-week`         | `lw`  | Packages installed in the last 7 days                                              |
| `this-month`        | `tm`  | Packages installed this calendar month                                             |
| `last-month`        | `lm`  | Packages installed in the previous month                                           |
| `month YYYY-MM`     |       | Packages installed in a specific month — e.g. `month 2026-06` or `month june 2026` |
| `per-day`           |       | Count packages per day                                                             |
| `per-week`          |       | Count packages per week                                                            |
| `package NAME`      |       | Full install history for an exact package name                                     |
| `package 'PATTERN'` |       | Full install history with glob — e.g. `'linux*'`, `'*lib*'`                        |

| Flag           | Description                                                                                                        |
| -------------- | ------------------------------------------------------------------------------------------------------------------ |
| `--refresh`    | Clear and rebuild the cache on next call (caching stays enabled)                                                   |
| `--cache on`   | Enable caching (default)                                                                                           |
| `--cache off`  | Disable caching — dpkg logs are queried live on every call                                                         |
| `--cache`      | Show current cache status                                                                                          |
| `--time`, `-t` | Show install time (HH:MM TZ) next to each package on any date-based query. Can be placed anywhere in the arguments |

The filter label is always repeated in the footer, so it remains visible without scrolling up. Package search always shows install time to the minute; date-range and count queries only show it when `--time`/`-t` is passed. Cache status is shown on every listing. Output is automatically paged with `less` when it exceeds the terminal height.

**Examples:**

```
deb_installed tw
deb_installed lw
deb_installed days 3
deb_installed on 2026-05-15
deb_installed month 2026-06
deb_installed month june 2026
deb_installed count this-week
deb_installed count days 5
deb_installed count on 2026-05-15
deb_installed count this-month
deb_installed count month 2026-06
deb_installed since 2024-01-01 until 2024-02-01
deb_installed package cups
deb_installed package 'linux*'
deb_installed package '*lib*'
deb_installed --cache off
deb_installed today --time
deb_installed -t days 3
deb_installed since 2026-07-01 --time
```

Same rule again: quote patterns with `*`, since Fish otherwise expands them as filesystem globs first. Plain names like `cups` don't need quotes.

---

### `advanced_install_package`

A versatile package installer that supports multiple Linux distributions (Fedora, Manjaro/Arch, or Ubuntu/Debian) and provides informative feedback.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Optional Dependencies:** sudo, Internet connection

**Usage:**

```
advanced_install_package [package_name]
```

- Auto-detects your distro and installs the package
- If the package is already installed, shows a message without reinstalling
- If no package name is provided, prompts interactively

**Examples:**

```
advanced_install_package vim
advanced_install_package vim htop curl
advanced_install_package
```

---

### `kver`

Display the current kernel version and optionally compare with the latest stable release.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Usage:**

```
kver [--compare] [--open]
```

| Flag            | Description                                                     |
| --------------- | --------------------------------------------------------------- |
| `-c, --compare` | Fetch and compare with the latest stable kernel from kernel.org |
| `-o, --open`    | Open kernel.org in the default browser and exit                 |
| `-h, --help`    | Display help information                                        |

- Version comparison is numeric per segment (avoids lexicographic issues e.g. `6.9` vs `6.10`)
- Requires `curl` — fetches from `kernel.org/finger_banner`

**Examples:**

```
$ kver
Current kernel: 7.0.11-200.fc44.x86_64

$ kver --compare
Current kernel: 7.0.11-200.fc44.x86_64
Latest stable:  7.0.11
Up to date.

$ kver --compare --open
Current kernel: 7.0.11-200.fc44.x86_64
Latest stable:  7.0.11
Up to date.
Opening kernel.org...

$ kver --open
Opening kernel.org...
```

---

### `fisher_update_select`

Interactive and non-interactive helper to update Fisher plugins selectively, by name, or in bulk.

**Scope:** Fish shell with Fisher plugin manager

**Requirements:** Fish shell, Fisher

**Usage:**

```
fisher_update_select
fisher_update_select --all
fisher_update_select --all --yes
fisher_update_select --yes
fisher_update_select owner/repo
fisher_update_select owner
fisher_update_select owner/repo --yes
```

| Flag           | Description                                                                      |
| -------------- | -------------------------------------------------------------------------------- |
| `--all`        | Update all installed plugins, with confirmation                                  |
| `--yes`, `-y`  | Skip confirmation prompt (works standalone, with `--all`, or with a plugin name) |
| `--help`, `-h` | Show help                                                                        |

- No arguments: presents a numbered list of installed plugins in `fisher list` order. Accepts single, multiple (space-separated), or all (`a`) selections. Safe exit without changes (`n` or `q`)
- Plugin name argument: matches against installed plugins — full `owner/repo`, or just `owner` if it's unambiguous — and updates that one plugin directly, skipping the picker
  - Unique match: prompts `Update owner/repo?` (or updates immediately and prints `Updating: owner/repo` with `--yes`)
  - No match: reports the query as not installed, no changes made
  - Ambiguous match (e.g. `owner` with multiple repos under that owner): lists the candidates and asks you to be more specific

**Examples:**

```
$ fisher_update_select fdel-ux64/fish-config
Update fdel-ux64/fish-config? [y/N]: y

$ fisher_update_select fdel-ux64 --yes
Updating: fdel-ux64/fish-config
```

---

### `generate_password`

Generate secure random passwords using Fish shell only — no external generators required.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)
**Environment-aware:** Desktop-friendly, server-safe

**Features:**

- Cryptographically secure randomness via `/dev/urandom`
- Guaranteed character class coverage — at least one lowercase, uppercase, digit, and special character in every password
- Optional ambiguous character exclusion (`--no-ambiguous`) for passwords meant to be typed manually
- Optional clipboard copy on Wayland desktops via `--clipboard` — auto-clears after timeout, survives terminal close via systemd

**Usage:**

```
generate_password [OPTIONS] [LENGTH] [COUNT]
```

| Flag                        | Description                                                        |
| --------------------------- | ------------------------------------------------------------------ |
| `--clipboard`               | Copy first password to clipboard (requires Wayland + wl-clipboard) |
| `--clipboard-timeout <sec>` | Set clipboard clear timeout in seconds (default: 30, min: 1)       |
| `--no-ambiguous`            | Exclude visually similar characters (`0`,`O`,`l`,`1`,`\|`,`I`)     |
| `-h, --help`                | Show help                                                          |

**Defaults and bounds:** `LENGTH=16`, `COUNT=1` — minimum length is 4, recommended minimum is 12, maximum `LENGTH=256`, `COUNT=1000`. Values above the maximum are accepted and clamped with a warning.

**Examples:**

```
generate_password 20
generate_password 15 5
generate_password 32 2 --clipboard --clipboard-timeout 5
generate_password 16 3 --no-ambiguous
generate_password 16 1 --clipboard --no-ambiguous
```

---

## Image Utilities

### `resize_image`

Resize a single image or a batch of images in a directory by percentage or max dimension.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Dependencies:** `ImageMagick` (`magick` command, v7+)

**Usage:**

```
resize_image [--strip-meta] <image|dir> [size]
```

| Option         | Description                                                   |
| -------------- | ------------------------------------------------------------- |
| `--strip-meta` | Remove EXIF/XMP/IPTC metadata from output (default: preserve) |

- `size ≤ 100` → percentage resize
- `size > 100` → max dimension (preserves aspect ratio, never upscales)
- Output saved alongside originals with a `-resized` suffix
- Batch mode skips files already named `*-resized.*`
- Supported formats: jpg, jpeg, png, gif, webp, tiff, bmp
- Always prints storage savings (original size, resized size, % saved) — negative values indicate an upscale

**Examples:**

```
resize_image photo.jpg 50
resize_image photo.jpg 1200
resize_image ~/Pictures/trip/ 800
resize_image --strip-meta photo.jpg 75
resize_image --strip-meta ~/Pictures/trip/ 1200
```

**Example output — batch:**

```
📁 Found 4 image(s) in .
  ✅ photo-a.jpg → photo-a-resized.jpg
  ✅ photo-b.jpg → photo-b-resized.jpg
─────────────────────────────
Done:     4 succeeded, 0 failed
Original: 3.2 MB
Resized:  2.2 MB
Saved:    32.1%
```

---

## Archive Utilities

### `create_archive`

Create a compressed archive from a file or directory, with smart format detection and optional acceleration via `pigz` or `zstd`.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Dependencies:** `tar`; `zstd` for `.tar.zst` (default format); `pigz` optional for faster `.tar.gz`

**Usage:**

```
create_archive [OPTIONS] <source> [output]
create_archive [OPTIONS] <source> <dest-dir>/
```

| Option             | Description                                                                  |
| ------------------ | ---------------------------------------------------------------------------- |
| `-f/--type TYPE`   | Archive format: `tar` \| `tar.gz` \| `tgz` \| `tar.zst` (default: `tar.zst`) |
| `-F/--force`       | Overwrite existing archive without prompting                                 |
| `-d/--date`        | Append today's date (`YYYY-MM-DD`) to the archive name                       |
| `-e/--exclude PAT` | Exclude files or directories matching `PAT` (repeatable)                     |
| `-h/--help`        | Show help                                                                    |

- If `output` is omitted, the archive is named after the source
- If `output` ends with `/`, it is treated as a destination directory
- Format is inferred from the output filename when `-f` is not given; falls back to `tar.zst`
- If `-f` is given alongside an output filename that already has a recognised extension, they must agree — a mismatch is an error
- With `-d`, the date goes before the extension, for example `project_2026-12-04.tar.zst`
- `-e` can be repeated. A pattern like `.git` matches at any depth. Quote globs such as `'*.log'` so the shell does not expand them
- Uses `pigz` for parallel `.tar.gz` compression when available
- Uses `zstd -T0` for multi-threaded `.tar.zst` compression
- On failure, partial output is removed automatically
- If the archive already exists and `--force` is not set, prompts interactively in a terminal (default: N); errors in non-interactive mode

**Examples:**

```
create_archive myproject
create_archive myproject backup.tar.gz
create_archive -f tar.gz myproject
create_archive --force myproject
create_archive importantfolder ~/backups/
create_archive -d myproject
create_archive -e .git -e node_modules myproject
create_archive -e '*.log' myproject
```

---

### `extract_archive`

Extract an archive into its own directory, with atomic extraction and overwrite protection.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Optional dependencies:** `pigz` (faster `.tar.gz`), `zstd` (`.tar.zst`, `.zst`), `unrar` (`.rar`)

**Supported formats:** `tar`, `tar.gz`, `tgz`, `tar.bz2`, `tar.xz`, `tar.zst`, `zip`, `gz`, `bz2`, `xz`, `zst`, `rar`

**Usage:**

```
extract_archive [OPTIONS] <archive>
```

| Option       | Description                                           |
| ------------ | ----------------------------------------------------- |
| `-F/--force` | Overwrite existing output directory without prompting |
| `-q/--quiet` | Suppress output on success                            |
| `-h/--help`  | Show help                                             |

- Output directory is placed alongside the archive, named after it (extension stripped)
- Extraction is staged in a temp directory; the output directory only appears on success
- If the archive contains a single top-level directory with the same name as the archive, it is flattened to avoid double-nesting (e.g. `project.tar.gz` → `project/` not `project/project/`)
- On failure, both the temp directory and output directory are cleaned up
- If the output directory already exists and `--force` is not set, prompts interactively in a terminal (default: N); errors in non-interactive mode
- Format detection uses regex matching, not shell globs — works correctly with non-ASCII filenames regardless of locale

**Examples:**

```
extract_archive archive.tar.gz
extract_archive --force archive.tar.zst
extract_archive -q archive.zip
```

---

## Fish Dev Utilities

### `fishfmt`

Format `.fish` files using `fish_indent`.

**Scope:** Fish shell

**Dependencies:** `fish_indent` (bundled with Fish), `find`

**Usage:**

```
fishfmt [OPTIONS] FILE|DIR [...]
```

| Option            | Description                                     |
| ----------------- | ----------------------------------------------- |
| `-r, --recursive` | Recurse into subdirectories when a DIR is given |
| `-h, --help`      | Show this help                                  |

- Formats a single `.fish` file, or all `.fish` files in a directory
- By default, directory mode is one level deep — use `-r` to recurse
- Non-`.fish` files and permission-denied paths are skipped with a warning, not treated as failures
- Format errors (e.g. syntax issues caught by `fish_indent`) are counted separately and printed with the error message
- Always prints a summary: files formatted, skipped, and failed
- Exits non-zero if any file failed to format — safe for scripting and CI

**Examples:**

```
$ fishfmt myfunc.fish
 ✔ Formatted: myfunc.fish

 Done — 1 formatted, 0 skipped, 0 failed

$ fishfmt ~/.config/fish/functions
 ✔ Formatted: /home/user/.config/fish/functions/myfunc.fish
 ✔ Formatted: /home/user/.config/fish/functions/kver.fish

 Done — 2 formatted, 0 skipped, 0 failed

$ fishfmt -r ~/.config/fish/functions
 ✔ Formatted: /home/user/.config/fish/functions/myfunc.fish
 ✔ Formatted: /home/user/.config/fish/functions/subfolder/helper.fish

 Done — 2 formatted, 0 skipped, 0 failed

$ fishfmt func_a.fish func_b.fish
 ✔ Formatted: func_a.fish
 ✔ Formatted: func_b.fish

 Done — 2 formatted, 0 skipped, 0 failed
```

---

## History & Shell UX Helpers

### `search_history`

Search command history with optional interactive cleanup.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Usage:**

```fish
search_history [OPTIONS] [PATTERN]
```

| Flag            | Description                                     |
| --------------- | ----------------------------------------------- |
| `-c, --cleanup` | Offer to clean up matching entries after search |
| `-h, --help`    | Show help                                       |

- Uses ripgrep if available, falls back to grep
- Can be triggered with `CTRL+H`
- With `-c`: accepts `all`, `select`, direct numbers (e.g. `1 3 5`), ranges (e.g. `2-5`), mixed (e.g. `2-5 7`), or `n`/`q` to skip
- Overlapping ranges and numbers are deduplicated (e.g. `2-5 3` removes only 4 entries)

**Examples:**

```fish
search_history git
search_history -c 'git push'
search_history -c rpm
search_history -c cd      # then: 2-5 7  to delete a range + extra entry
```

---

### `cleanup_history`

Standalone interactive history cleanup tool.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Usage:**

```
cleanup_history PATTERN
```

- Displays matching entries with numeric indexes
- Accepts space-separated numbers, ranges (e.g. `4-7`), or any mix of both (e.g. `1 4-7 12`)
- Duplicates are silently deduplicated — `4-7 5` deletes 4 entries, not 5
- Accepts `all` to remove every match, or `n`/`q` to quit safely
- Uses exact, case-sensitive deletion to avoid accidental removals

**Examples:**

```
cleanup_history 'git add'
cleanup_history rpm
```

**Note:** For an integrated search + cleanup workflow, use `search_history -c` instead.

---

### `clean_session_history`

Clear the current Fish shell session history with a visual countdown and final confirmation.

**Scope:** Cross-distro (Fedora / Arch / Debian-based)

**Usage:**

```
clean_session_history [OPTIONS]
```

| Flag                 | Description                                          |
| -------------------- | ---------------------------------------------------- |
| `-y, --yes`          | Clear immediately without countdown or prompt        |
| `-w, --wait SECONDS` | Countdown duration in seconds (default: 10, max: 60) |
| `-h, --help`         | Show help                                            |

- Default flow: progress bar countdown, then a final confirmation prompt
- Press `Ctrl-C` at any time during the countdown to abort without clearing
- Requires `--yes` in non-interactive shells to prevent accidental clearing
- Only clears the current session — use `history clear` for all saved history

**Examples:**

```
clean_session_history            # 10s countdown, then confirm
clean_session_history -y         # clear instantly, no prompt
clean_session_history -w 5       # 5s countdown, then confirm
clean_session_history -w 5 -y    # clear instantly (--yes takes precedence)
```

---

### `inspect_function`

Search, display, and optionally edit Fish shell functions.

**Optional dependencies:** `bat` for paging, `fzf` for fuzzy selection

**Usage:**

```
inspect_function [FUNCTION_NAME or PATTERN]
```

- Uses fzf for selection when multiple matches are found, falls back to numbered list
- Long functions are displayed in a pager (`bat` or `less`)
- Can edit user-defined functions with `$EDITOR`

**Examples:**

```
inspect_function kver
inspect_function generate_password
```

---

**⌨️ Keybindings Summary:**

| Keybinding | Function         |
| ---------- | ---------------- |
| `CTRL+H`   | `search_history` |
