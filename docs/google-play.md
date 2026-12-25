# Quotey on Google Play

Texts, images and answers for Play Console. Package: `com.abdullcadre.quotey`.

## Images

They are in [`docs/play-store`](play-store).

| Image | File | Size |
|---|---|---|
| App icon | `icon-512.png` | 512 × 512, 32-bit PNG |
| Feature graphic | `feature-graphic-1024x500.png` | 1024 × 500, PNG without transparency |
| Phone screenshots | `phone-1.png` to `phone-8.png` | 1080 × 1920 |

To take the screenshots, connect the phone and run [`capture-store.ps1`](../B4A/capture-store.ps1). It asks for one screen at a time and saves the originals in `phone-raw`.

### Alt text

| Image | Text |
|---|---|
| App icon | Quotey icon: a white speech bubble with quotation marks on a red background |
| Feature graphic | The words Your words, ready to share, beside a quote, a post and a piece of code made with Quotey |
| 1 Editor | Editor with a post over a photo and the style tools |
| 2 Highlight | Highlight tab, with the words of the sentence to choose from |
| 3 Code | A piece of B4X code with coloured words and line numbers |
| 4 Background | Background tab with gradients, a photo, brightness, blur and zoom |
| 5 Card | Card tab with colours, opacity, corners and the button to centre it |
| 6 Guides | The card being moved, with the centre lines visible |
| 7 Dark | Editor in the dark theme, with the poster style |
| 8 My posts | List of saved posts, with their dates |

## English (United States), en-US

**App name**

```text
Quotey: Quote & Code Images
```

**Short description**

```text
Turn sentences and code into images ready to share. Highlight words. Offline.
```

**Full description**

```text
Quotey turns a sentence or a piece of code into an image ready to share. Write the text, choose a style, highlight the words that matter, and save or share the image. Everything is made on your phone, without the internet.

FOUR STYLES
• Post: a card with your picture, name and username.
• Quote: a centred sentence and its author.
• Poster: large bold letters, for titles and announcements.
• Code: a window with coloured words, file name and line numbers, for B4X, JavaScript, Python, PHP, Java, C#, SQL and HTML.

HIGHLIGHT WHAT MATTERS
Tap the words you want to highlight, or write them between asterisks, *like this*. Choose color, marker, underline or bold.

MAKE IT YOURS
• 12 gradients, or one of your photos with zoom, blur and brightness.
• Card color, opacity and corners.
• Five fonts, alignment and size.
• Four formats: 1:1, 4:5, 9:16 for stories and 16:9.
• Lines that show when the card is in the centre.
• Surprise me: another look with one tap.

NOTHING IS LOST
• Undo and redo.
• The posts you save or share stay in My posts, so you can change them later.
• Share a text from another app with Quotey and it becomes an image.

HIGH DEFINITION
Images have up to 2160 pixels on the short side.

YOUR WORDS STAY WITH YOU
Quotey has no account and no advertising, and it asks for no permissions, not even the internet. Your texts, photos and images only leave the phone if you share them.

The app is in English and Portuguese, with a light and a dark theme. The badge beside the name is only a decoration and does not verify any account.

Questions or problems: abdullcadre@gmail.com
```

## Portuguese (Portugal), pt-PT

**App name**

```text
Quotey: Frases em Imagens
```

**Short description**

```text
Transforme frases e código em imagens. Destaque palavras e partilhe, offline.
```

**Full description**

```text
O Quotey transforma uma frase ou um trecho de código numa imagem pronta a partilhar. Escreva o texto, escolha um estilo, destaque as palavras importantes e guarde ou partilhe a imagem. Tudo é feito no telemóvel, sem internet.

QUATRO ESTILOS
• Publicação: um cartão com a sua foto, nome e utilizador.
• Citação: uma frase centrada e o seu autor.
• Cartaz: letras grandes, para títulos e avisos.
• Código: uma janela com palavras coloridas, nome do ficheiro e números de linha, para B4X, JavaScript, Python, PHP, Java, C#, SQL e HTML.

DESTAQUE O QUE IMPORTA
Toque nas palavras que quer destacar, ou escreva-as entre asteriscos, *assim*. Escolha cor, marcador, sublinhado ou negrito.

DÊ-LHE O SEU ESTILO
• 12 gradientes, ou uma foto sua com zoom, desfoque e brilho.
• Cor, opacidade e cantos do cartão.
• Cinco tipos de letra, alinhamento e tamanho.
• Quatro formatos: 1:1, 4:5, 9:16 para estados e stories, e 16:9.
• Linhas que mostram quando o cartão está ao centro.
• Surpreenda-me: outro visual com um toque.

NADA SE PERDE
• Anular e refazer.
• O que guardar ou partilhar fica em As minhas publicações, para alterar depois.
• Partilhe um texto de outra aplicação com o Quotey e ele transforma-se em imagem.

ALTA DEFINIÇÃO
As imagens têm até 2160 píxeis no lado menor.

AS SUAS PALAVRAS FICAM CONSIGO
O Quotey não tem conta nem publicidade e não pede permissões, nem sequer a de internet. Os seus textos, fotos e imagens só saem do telemóvel se os partilhar.

A aplicação está em português e inglês, com tema claro e escuro. O selo ao lado do nome é apenas um enfeite e não confirma nenhuma conta.

Dúvidas ou problemas: abdullcadre@gmail.com
```

## Release notes

```text
<en-US>
Quotey is back, rebuilt from the start: four styles, highlighted words, code images and high definition.
</en-US>
<pt-PT>
O Quotey está de volta, refeito de raiz: quatro estilos, palavras destacadas, imagens de código e alta definição.
</pt-PT>
```

## Store settings

| Field | Answer |
|---|---|
| App or game | App |
| Category | Art & Design |
| Price | Free. A free app cannot be changed to paid later |
| Email | abdullcadre@gmail.com |
| Website | https://abdullcadre.github.io/quotey/en/ |
| Privacy policy | https://abdullcadre.github.io/quotey/en/privacy.html |

## App content

| Form | Answer |
|---|---|
| App access | All functionality is available without special access |
| Ads | No ads |
| Content rating | Utility app. No violence, sexual content, gambling, drugs, user chat or shared location. Users make images on their own phone; nothing is published inside the app |
| Target audience | 18 and over |
| Data safety: collects or shares user data | No. The app has no internet permission and nothing is sent to the developer |
| Advertising ID | Not used |
| Government, financial or health app | No |
| News app | No |

## App bundle

1. In B4A, use *Tools > Private Sign Key* and load the keystore. It can be the same upload key of another app.
2. Select *Release* and use *Project > Build App Bundle*. The file is `B4A/Objects/Quotey.aab`.
3. For each new upload, increase `VersionCode`. Play refuses a number that was already used.
4. In *App signing*, keep the key generated by Google. It is not possible to lose it, and each app has its own.
5. Keep a copy of the keystore and its password outside the computer. Never put them in this repository.

If an APK is also published on GitHub, it is signed with the keystore and not with the key of Google. Phones with that APK have to uninstall it before installing from Google Play.
