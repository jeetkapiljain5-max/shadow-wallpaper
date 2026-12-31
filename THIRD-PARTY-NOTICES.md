# Third-party notices

Shadow Wallpaper is MIT-licensed (see [LICENSE](LICENSE)). It includes code adapted from these projects:

| What | From | Licence |
|---|---|---|
| The liquid-glass optics of the search bar and glass surfaces (`wallpaper/glassbar.js`, parts of `wallpaper/index.html`) | [Liquid Glass Studio](https://github.com/iyinchao/liquid-glass-studio) by Charles Yin | MIT, [wallpaper/vendor/liquid-glass-studio-LICENSE.txt](wallpaper/vendor/liquid-glass-studio-LICENSE.txt) |
| The circle-shaped edge bend of the clock's glass (in `clockGlass()` in `wallpaper/index.html`), ported from Kotlin/AGSL to WebGL GLSL and changed | [AndroidLiquidGlass](https://github.com/Kyant0/AndroidLiquidGlass) by Kyant | Apache-2.0, [wallpaper/vendor/android-liquid-glass-LICENSE.txt](wallpaper/vendor/android-liquid-glass-LICENSE.txt) |

Not included, downloaded on the user's own PC at install time, under their own terms:

- **SF Pro** font from [Apple](https://developer.apple.com/fonts/) (Apple's licence). Never shipped with Shadow.
- **[Lively Wallpaper](https://github.com/rocksdanister/lively)** (GPL-3.0), the separate app Shadow runs on, with the .NET Desktop Runtime and Visual C++ runtime its installer brings.
- **[7-Zip](https://www.7-zip.org/)** (LGPL), used privately by the installer to open Apple's font download, then deleted.
- **Python** (embeddable) and **[fontTools](https://github.com/fonttools/fonttools)** (MIT), used once to make the clock font, then deleted.
