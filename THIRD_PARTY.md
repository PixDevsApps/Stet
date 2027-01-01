# Third-party notices

Stet's own code, its icons (`assets/brand/`, `assets/icons/`) and its test fixtures are MIT
licensed; see [LICENSE](LICENSE). Asset provenance is in [docs/ASSETS.md](docs/ASSETS.md).

## System libraries

Stet links dynamically to system libraries that Arch Linux packages and licenses separately:
GTK 4, libadwaita, GtkSourceView 5, GLib, Pango, Cairo, graphene, PCRE2 and fontconfig (LGPL,
MIT or BSD-style licenses; GtkSourceView's language definitions keep their own licenses).
Stet does not bundle them or restrict their replacement. See `/usr/share/licenses/` and each
package's metadata for the installed versions. At run time Stet may also call Omarchy's
`omarchy-theme-color` script and fontconfig's `fc-match`; neither is bundled.

## Language definitions

`app/resources/language-specs/blood.lang`, compiled into the `stet` binary, is derived from the
TextMate grammar of the Blood programming language (`editors/textmate/blood.tmLanguage.json` in
https://github.com/anomalyco/blood at tag `v0.0.30`), under this license:

```
MIT License

Copyright (c) 2026 Anomaly

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Rust crates

The Rust crates compiled into the `stet` binary, with their declared licenses and
repositories, are listed in `packaging/dependency-licenses.json`. It is generated from the
locked Cargo graph by `tools/license-report.py`, which follows the `stet` package's normal
dependencies (proc-macro crates and their dependencies included, which over-reports slightly)
and copies each crate's license texts into `packaging/licenses/<crate>-<version>/`. The package
installs both under `/usr/share/licenses/stet/`.

At the time of writing (2026-10-01, after M2 and M5: 130 crates) every recorded crate is
available under MIT, Apache-2.0 (some with the LLVM exception), Unlicense, Unicode-3.0,
BSD-3-Clause (`encoding_rs`'s data, with MIT or Apache-2.0 for its code) or Zlib (`foldhash`)
terms, several under a choice of them; the JSON file is the authoritative list.
