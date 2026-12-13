# Third-party notices

The [MIT licence](LICENSE) at the root of this repository covers the work of its
author. It does **not** cover the third-party material listed here, which stays
under its owners' terms. Entries marked **unverified** have an origin or a
licence that could not be established; do not assume you may redistribute them.

## Summary

| Material | Where | Licence | Status |
|---|---|---|---|
| Phone field and country table | `widget_kit/lib/src/inputs/phone_field/` | MIT | established |
| Pull-to-refresh | `widget_kit/lib/src/effects/refresh_trigger/` | BSD-3-Clause | established |
| Guide icons (Tabler) | `flutter_kits_cli/guide/theme-icons.css` | MIT | established |
| Flutter template files and icons | platform folders of the examples, `docs/web/` | BSD-3-Clause | established |
| Amiri Quran fonts | `quran_madina_kit/assets/fonts/AmiriQuran*.ttf` | SIL OFL 1.1 | established |
| KFGQPC fonts | `quran_madina_kit/assets/fonts/Hafs.ttf`, `UthmanTN_v2-0.ttf` | KFGQPC end-user licence (not open source) | **restricted** |
| me_quran font | `quran_madina_kit/assets/fonts/me_quran-Regular.ttf` | Free for **non-commercial** use only | **restricted** |
| Layout databases and runtime port | `quran_madina_kit/assets/db/`, `quran_madina_kit/lib/` | Upstream states both Waqf GPL 2.0 and ISC | **unverified** |
| Quran text inside the databases | `quran_madina_kit/assets/db/` | Tanzil, CC BY 3.0, verbatim only | **unverified** |
| Page geometry behind the databases | `quran_madina_kit/assets/db/` | no licence stated | **unverified** |
| Sura border drawing | `quran_madina_kit/assets/img/sura_border_sym4.svg` | upstream repository's terms | **unverified** |
| CLI guide page shell | `flutter_kits_cli/guide/index.html`, `docs.css`, `docs.js` | none recorded | **unverified** |

`commerce_kit` is due to be replaced and was not reviewed.

## Phone field and country table

`widget_kit`'s international phone field is derived from
[flutter_intl_phone_field](https://pub.dev/packages/flutter_intl_phone_field)
(it still loads that package's flag images by name), itself a fork of
[intl_phone_field](https://pub.dev/packages/intl_phone_field). The country table
`countries.dart` matches intl_phone_field 3.2.0, with edits to some dial codes
and number lengths. Its header cites Wikipedia's list of country calling codes.

```text
MIT License

Copyright (c) 2021 Arvind Sangwan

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

```text
MIT License

Copyright (c) 2021 Vansh Goel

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

## Pull-to-refresh

`RefreshTrigger` and its theme, stages and default indicator are derived from
[shadcn_flutter](https://pub.dev/packages/shadcn_flutter).

```text
Copyright 2026 Thito Yalasatria Sunarya

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS “AS IS” AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## Guide icons

The icons in `theme-icons.css` are [Tabler Icons](https://tabler.io/icons), as
published in the Iconify set.

```text
MIT License

Copyright (c) 2020-2026 Paweł Kuna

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

## Flutter template files

The `ios/` and `macos/` runner projects of the examples and the default Flutter
logo icons in `docs/web/` come from `flutter create`. The Flutter name and logo
are trademarks of Google LLC; the licence below does not grant rights to them.

```text
Copyright 2014 The Flutter Authors. All rights reserved.

Redistribution and use in source and binary forms, with or without modification,
are permitted provided that the following conditions are met:

    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
      copyright notice, this list of conditions and the following
      disclaimer in the documentation and/or other materials provided
      with the distribution.
    * Neither the name of Google Inc. nor the names of its
      contributors may be used to endorse or promote products derived
      from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## quran_madina_kit

### Amiri Quran and Amiri Quran Colored

Converted from the `.woff2` files of quran-madina-html to `.ttf`
(`quran_madina_kit/tool/convert_fonts.py`). The licence below is the one in the
font files and in the [Amiri repository](https://github.com/aliftype/amiri).

```text
Copyright 2010-2022 The Amiri Project Authors (https://github.com/aliftype/amiri).

This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
https://openfontlicense.org/


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded, 
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
```

### KFGQPC Uthmanic Script HAFS and Uthman Taha Naskh

Copyright King Fahd Glorious Quran Printing Complex (<https://fonts.qurancomplex.gov.sa/>).
The licence is embedded in each font file (name ID 13). It permits use, copying
and distribution free of charge, and says the font "cannot be Sold, Modified,
Altered, Translated, Reverse Engineered, Decompiled, Disassembled, Reproduced".
The files here were converted from `.woff2` to `.ttf`; whether the licence
allows that conversion is **unverified**.

### me_quran

The font's own notice reads: "Typeface and data (c) 2005, Meor Ridzuan. Free
for non commercial use. Other use, contact meory@yahoo.com". It may not be used
commercially without the author's permission.

### Databases and runtime port

`assets/db/` is copied unchanged from
[quran-madina-html](https://github.com/tarekeldeeb/quran-madina-html) by Tarek
Eldeeb, and the Dart runtime in `lib/` is a port of its web runtime. That
project's `LICENSE.md` says code and assets are under the
["Waqf" General Public License 2.0](https://github.com/ojuba-org/waqf/tree/master/2.0),
which requires modified versions to be redistributed under the same licence,
while its `package.json` and README say ISC. Until that is settled, treat the
MIT licence here as **not** covering `quran_madina_kit`.

### Quran text

The upstream build script downloads the Uthmani text from
[Tanzil](https://tanzil.net). Tanzil publishes it under
[Creative Commons Attribution 3.0](https://tanzil.net/docs/text_license): copy
verbatim only, name Tanzil as the source and link to tanzil.net. The databases
split the text into lines and words and adjust some characters for the fonts, so
whether they satisfy "verbatim" is **unverified**.

### Page geometry and sura border

The upstream build script also downloads a page and glyph database from
[quran-android-images-helper](https://github.com/murtraja/quran-android-images-helper),
which states no licence. `sura_border_sym4.svg` was added to quran-madina-html
without a note of who drew it.

## CLI guide page shell

The HTML, CSS and script around the guide's pages came from a documentation
starter template for which no author or licence is recorded.
