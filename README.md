<p align="center">
  <a href="https://abdullcadre.github.io/"><img src="docs/images/banner.png" alt="Quotey: words and code, ready to share. Android app made with B4A. By Abdul Cadre." width="100%"></a>
</p>

<p align="center">
  Created by <a href="https://abdullcadre.github.io/"><strong>Abdul Cadre</strong></a>, software developer, lecturer and ICT trainer in Mozambique<br>
  <a href="https://abdullcadre.github.io/">Portfolio</a> &middot; <a href="https://www.linkedin.com/in/abdullcadre">LinkedIn</a> &middot; <a href="mailto:abdullcadre@gmail.com">Email</a>
</p>

# Quotey

Quotey turns a sentence or a piece of code into an image ready to share. Write the text, choose a style, highlight the words that matter, and save or share the image. It works offline, in Portuguese and English, with a light and a dark theme.

**[See the page of Quotey and try it in the browser](https://abdullcadre.github.io/quotey/en/)**

**[Download Quotey.apk for Android](https://github.com/abdullcadre/Quotey/releases/latest/download/Quotey.apk)** (Android 8 or later). See [Installing](#installing).

It is written in [B4A](https://www.b4x.com/b4a.html) and uses only the libraries that come with it.

![The four styles: post, quote, code and poster](docs/preview.png)

![The app on the phone: editor, highlighted words, code and dark theme](docs/images/app.png)

## Contents

- [How it works](#how-it-works)
- [Styles](#styles)
- [Highlighting words](#highlighting-words)
- [Features](#features)
- [Colours](#colours)
- [Installing](#installing)
- [Building](#building)
- [Repository structure](#repository-structure)
- [Roadmap](#roadmap)
- [Privacy](#privacy)
- [Author and credits](#author-and-credits)

## How it works

```mermaid
flowchart LR
    A[Write the text<br/>or paste code] --> B[Choose a style<br/>and a format]
    T[Text shared<br/>from another app] --> B
    B --> C[Adjust with<br/>live preview]
    C --> D[Save in<br/>the gallery]
    C --> E[Share with<br/>any app]
    D --> F[(My posts)]
    E --> F
    F --> C
```

The preview and the final image are drawn by the same code, so what you see is what you get.

## Styles

| Style | Good for |
|---|---|
| **Post** | A card with picture, name, username and an optional badge |
| **Quote** | A centred sentence with quotation marks and its author |
| **Poster** | Large bold text, for titles and announcements |
| **Code** | A code window with coloured syntax, file name and line numbers |

The code style knows B4X, JavaScript, Python, PHP, Java, C#, SQL and HTML.

## Highlighting words

There are three ways, and all of them give the same result:

1. In the **Highlight** tab, tap the words.
2. In the text page, select the words and tap **Highlight**.
3. Write them between asterisks, as in WhatsApp: `Great ideas start with *one simple sentence*.`

Then choose how they look (color, marker, underline or bold) and one of nine colors.

## Features

| Feature | What it does |
|---|---|
| Live preview | Every change appears at once. Tap the image to edit the text |
| Centre guides | While the card moves, two lines show the middle. They get stronger, with a light vibration, when the card is centred |
| Formats | 1:1, 4:5, 9:16 and 16:9, in high definition: 2160 pixels on the short side, or 1080 on phones with very little memory |
| Backgrounds | 12 gradients, or a photo with zoom, position, blur and brightness |
| Card | Color, opacity, corners and a button to centre it |
| Badge | Optional, in blue or one of eight other colors |
| Fonts | Inter, Inter Black, Roboto Condensed, serif and mono |
| Automatic fit | Long texts get smaller until they fit the image |
| Undo and redo | Up to 40 steps |
| Surprise me | Another look for the same words, with one tap |
| My posts | Saved and shared posts stay in the app, to be changed later. Unsaved work is kept when you start another post |
| Receive text | Select a text in any app, share it with Quotey, and it becomes a post |
| After saving | Asks whether to open the image. The answer can become the rule, and be changed in Settings |
| Accessibility | Icon buttons and controls have names for TalkBack |

## Colours

The app uses the palette of [LoteDoc](https://github.com/abdullcadre/LoteDoc).

| Use | Light | Dark |
|---|---|---|
| Primary | `#DE3A1F` | `#DE3A1F` |
| Accent text | `#CF3318` | `#FF7A45` |
| Background | `#F5F5FA` | `#16191D` |
| Cards | `#FFFFFF` | `#282D33` |
| Text | `#26262B` | `#F5F6F7` |
| Badge (default) | `#1877F2` | `#1877F2` |

## Installing

1. On the phone, download [`Quotey.apk`](https://github.com/abdullcadre/Quotey/releases/latest/download/Quotey.apk) and open it.
2. If Android asks, allow the browser to install apps and choose *Install*.
3. To update, download the new `Quotey.apk` and install it over the old one. The saved posts stay.

The version on Google Play is signed with another key, so the two cannot update each other. To change from one to the other, uninstall Quotey first. This deletes *My posts*; the images saved in the gallery stay.

## Building

You need B4A 13.7 or later. The app runs on Android 8 (API 26) or later and targets Android 16 (API 36).

1. Clone the repository.
2. Open `B4A/Quotey.b4a`.
3. Connect a phone with B4A-Bridge or USB, and press **F5**.

Libraries, all included with B4A: Core, XUI, B4XPages, JavaObject, Phone, IME and FileProvider. There are no layout files: the screens are built in code.

To publish your own version, change the package name in *Project > Build Configurations* and sign it with your own key.

## Repository structure

```
Quotey/
├── B4A/
│   ├── Quotey.b4a              Project, manifest and main activity
│   ├── B4XMainPage.bas         Editor, side menu, undo, save and share
│   ├── TextPage.bas            Message, code, name and username
│   ├── AvatarPage.bas          Crop of the profile picture
│   ├── PostsPage.bas           My posts
│   ├── SettingsPage.bas        Language, theme and what to do after saving
│   ├── AboutPage.bas           About
│   ├── PostRenderer.bas        Draws the preview and the final image
│   ├── PostState.bas           Everything that describes a post
│   ├── PostStore.bas           Posts kept in the app
│   ├── Markup.bas              Highlighted words
│   ├── CodeColors.bas          Syntax colours
│   ├── MediaStoreHelper.bas    Photos, gallery and sharing
│   ├── UIKit.bas               Buttons, dialogs and messages
│   ├── Theme.bas               App colours, icons and links
│   ├── Ui.bas                  Colours and formats of the posts
│   ├── Lang.bas, Prefs.bas     Language and choices of the user
│   └── Files/                  Fonts, icons and Portuguese texts
├── docs/                       Pictures of this page, texts and images for Google Play
├── licenses/                   Licences of the fonts and icons
└── PRIVACY.md
```

To add a language, copy `B4A/Files/lang_pt.txt`, translate the right side of each line, and add the language to `SettingsPage.bas`.

## Roadmap

- [x] Rebuilt without external libraries (2.0.0)
- [x] Code style, highlighted words, centre guides, My posts, undo, light and dark themes (2.1.0)
- [x] Screenshots of the app on this page
- [x] Android APK on GitHub (2.1.0)
- [ ] Google Play release
- [ ] More than one image per post (carousel)

## Privacy

Quotey has no account, no ads and no server. Your photos and texts stay on the device. The full text is in the [privacy policy](PRIVACY.md).

## Author and credits

Developed by **Abdul Cadre Hassamo**: [abdullcadre.github.io](https://abdullcadre.github.io/).

The first version was published in 2022 on the [B4X forum](https://www.b4x.com/android/forum/threads/free-post-maker-app.144046/), for anyone who wants to learn from it.

- Icons: [Lucide](https://lucide.dev), [ISC License](licenses/Lucide-ISC.txt)
- Inter: [SIL Open Font License 1.1](licenses/Inter-OFL.txt)
- Roboto Condensed: [Apache License 2.0](licenses/Roboto-Apache-2.0.txt)
