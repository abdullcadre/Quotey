# Quotey

Android app that turns a sentence into an image ready to share. Written in [B4A](https://www.b4x.com/b4a.html) with B4XPages, using only the libraries that ship with the IDE.

![Layout preview of the three styles](docs/preview.png)

## Features

- Three styles: post, quote and poster
- Four formats: 1:1, 4:5, 9:16 and 16:9, exported at 1080 px on the short side
- Live preview: tap to edit the text, drag to move the card
- Backgrounds: 12 gradients or a photo, with zoom, position, blur and brightness
- Card color, opacity, corner radius and optional badge
- Five font families, alignment and automatic text contrast
- Profile picture with circular crop, or initials when there is no picture
- Save to the gallery and share, without storage permissions
- Portuguese and English, following the device language
- Works offline; the last post is restored when the app opens

## Requirements

- B4A 13.7 or later (`targetSdkVersion` 36)
- Android 7.0 (API 24) or later

Internal libraries used: Core, XUI, B4XPages, JavaObject, Phone, IME, FileProvider. Nothing needs to be added to the Additional Libraries folder.

## Build

1. Clone the repository.
2. Open `B4A/Quotey.b4a` in B4A.
3. Run with **F5**.

To publish your own version, change the package name in *Project > Build Configurations* and sign it with your own key.

## Code

| File | Purpose |
| --- | --- |
| `B4XMainPage.bas` | Editor: preview, tabs and tools |
| `PostRenderer.bas` | Draws the preview and the exported image |
| `PostState.bas` | Current post and its persistence |
| `TextPage.bas` | Message, name, username and profile picture |
| `AvatarPage.bas` | Profile picture crop |
| `MediaStoreHelper.bas` | Load, save and share images |
| `AboutPage.bas` | About |
| `Ui.bas` | Colors, option lists and language helper |

All screens are built in code, so there are no layout files.

## Credits

Made by [Abdul Cadre](https://abdullcadre.github.io/). First published in 2022 on the [B4X forum](https://www.b4x.com/android/forum/threads/free-post-maker-app.144046/).

Fonts: Inter (SIL Open Font License) and Roboto (Apache License 2.0). See [`licenses`](licenses).
