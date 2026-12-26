<div align="center">

<img src="assets/icon.png" width="112" alt="BeastTalk icon">

# BeastTalk for Mac and Windows

A fast, free messenger for friends, groups and classes.<br>No ads and no tracking, in English and ខ្មែរ.

**[Download](#download)** · [Website](https://beasttalk.app) · [Help](https://beasttalk.app/support) · [Release notes](https://github.com/rothxz/beasttalk-desktop/releases)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/screenshots/mac-dark.webp">
  <img src="assets/screenshots/mac-light.webp" width="860" alt="BeastTalk on a Mac: the chat list beside an open class chat with a flashcard deck and a quiz">
</picture>

<sub>BeastTalk on a Mac, with made-up people and chats.</sub>

</div>

## Download

| Your computer                            | Download                                                                                                                        | Needs                                                  |
| ---------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------ |
| **Mac with an Apple chip** (M1 or newer) | [BeastTalk-mac-arm64.dmg](https://github.com/rothxz/beasttalk-desktop/releases/latest/download/BeastTalk-mac-arm64.dmg)         | macOS 13 or later                                      |
| **Mac with an Intel chip**               | [BeastTalk-mac-intel.dmg](https://github.com/rothxz/beasttalk-desktop/releases/latest/download/BeastTalk-mac-intel.dmg)         | macOS 13 or later                                      |
| **Windows PC**                           | [BeastTalk-windows-setup.exe](https://github.com/rothxz/beasttalk-desktop/releases/latest/download/BeastTalk-windows-setup.exe) | 64-bit Windows 11, or Windows 10 version 2004 or later |

Not sure which Mac you have? Open the Apple menu and choose **About This Mac**.

On your phone, get BeastTalk from the [App Store](https://apps.apple.com/kh/app/beasttalk-messenger/id6843396178) or [Google Play](https://play.google.com/store/apps/details?id=com.beasttalk.app).

## Features

- **Chats, groups and channels.** Sign in with the same Gmail address on your phone and computer, and your chats stay in sync.
- **Classes.** Post lessons, quizzes and flashcards, and keep each question under the post it's about.
- **Photos, videos, files and voice messages.** Paste a picture or drop a file straight into a chat.
- **Edit before you send.** Crop and draw on photos, or trim a video.
- **English and Khmer,** with light and dark themes.

<div align="center">
<img src="assets/screenshots/list.png" width="190" alt="The chat list, with chats in Khmer and English">
<img src="assets/screenshots/khmer.png" width="190" alt="Typing Khmer with English letters">
<img src="assets/screenshots/flashcards.png" width="190" alt="Studying a flashcard deck">
<img src="assets/screenshots/scores.png" width="190" alt="The scores of a class">

<sub>On iPhone. The same chats are on your phone and your computer.</sub>

</div>

## Install

**Mac:** open the `.dmg` and drag BeastTalk to Applications.

**Windows:** open the installer and follow the steps.

- The installer isn't code-signed yet, so Windows may say it "protected your PC". If you downloaded it from this page, choose **More info**, then **Run anyway**.
- If your PC doesn't have them, the installer downloads two free Microsoft components, and Windows may ask for your permission to install them.

## Updates

BeastTalk downloads new versions by itself and installs one when you choose **Restart**. To look for an update yourself, open **Settings › Software Update**.

## Security

- The Mac app is signed with an Apple Developer ID and notarized by Apple.
- Every update is signed, and the app refuses one whose signature doesn't match.
- The apps are built by [the workflow in this repository](.github/workflows/release.yml), on GitHub's machines.

Each release lists the SHA-256 checksums of its files in `SHA256SUMS.txt`. To check a download, compare its checksum with the one in that list. The list names each file with its version, such as `BeastTalk-1.0.4-arm64.dmg`; the links above download the same files under shorter names.

```sh
shasum -a 256 BeastTalk-mac-arm64.dmg             # Mac
```

```powershell
Get-FileHash BeastTalk-windows-setup.exe          # Windows
```

Found a security problem? Please email [beasttalk0@gmail.com](mailto:beasttalk0@gmail.com) instead of opening an issue.

## About this repository

It holds the downloads and the workflow that builds them. The app's source code isn't published here.

[Help & Support](https://beasttalk.app/support) · [Privacy Policy](https://beasttalk.app/privacy) · [Terms of Use](https://beasttalk.app/terms)
