<p align="center"><img src="docs/icon.png" width="128" alt="Prism icon"></p>

# Prism

Prism is a macOS status bar app that switches your Mac's top-row keys based on the app in focus.

Pick the apps that need F1–F12, such as a game. While one of them is in focus, the keys work as F1–F12 without holding `fn`. In every other app, they go back to your Mac's default, such as brightness, volume and media controls. The status bar icon fills in while F1–F12 are on.

Some games open through a launcher that has the same name and icon. Start the game first, then turn on the game, not the launcher. For Tibia, choose `com.tibia.client`.

## Contents

- [Install](#install)
- [Run in Xcode](#run-in-xcode)
- [Release](#release)
- [License](#license)

## Install

You need a Mac with Apple silicon and macOS 15 or later.

1. Install [Orbit](https://github.com/joaocasarin/orbit#install) and open it.
2. Click **Find Moons**, then **Download** next to Prism.

## Run in Xcode

You need a Mac with Apple silicon, macOS 15 or later, and Xcode 27 or later.

1. Open `Prism.xcodeproj` in Xcode.
2. Select the **Prism** scheme and the **My Mac** destination.
3. Press `Cmd+R`.

Only one copy of Prism runs at a time. Quit any open copy before you press `Cmd+R`, or Xcode will show that copy instead of your build.

To run the tests, press `Cmd+U`.

## Release

Merge `main` into the `release` branch. GitHub Actions runs the tests, builds `prism.zip`, the file Orbit downloads, and publishes it in a release. The release version is the project's version plus the next number, such as `0.0.1` and then `0.0.2`.

To publish a pre-release from `main`, open **Actions › Release › Run workflow** on GitHub. Its version ends in `-beta` and a number, such as `0.0.1-beta.1`.

## License

[MIT](LICENSE)
