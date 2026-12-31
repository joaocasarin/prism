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

1. Open the [latest release](https://github.com/joaocasarin/prism/releases/latest) and download the file that ends in `.dmg`, under **Assets**.
2. Open the downloaded file. In the window that appears, drag the **Prism** icon onto the **Applications** folder.

   <img src="docs/installer.png" width="560" alt="Installer window with the Prism icon on the left and the Applications folder on the right">

3. Close that window and open your **Applications** folder. In Finder, choose **Go › Applications**.
4. Open **Prism** from there, not from the installer window. macOS blocks it the first time, because the app isn't notarized by Apple. Click **Done**.
5. Open **System Settings › Privacy & Security**, scroll down and click **Open Anyway** next to the message about Prism. Then confirm. You only do this once per download.
6. Prism opens its window and adds its icon to the status bar, at the top of the screen. Turn on the apps that should use F1–F12.

You can now eject the **Prism** disk in Finder and delete the `.dmg` file.

## Run in Xcode

You need a Mac with Apple silicon, macOS 15 or later, and Xcode 27 or later.

1. Open `Prism.xcodeproj` in Xcode.
2. Select the **Prism** scheme and the **My Mac** destination.
3. Press `Cmd+R`.

Only one copy of Prism runs at a time. Quit any open copy before you press `Cmd+R`, or Xcode will show that copy instead of your build.

To run the tests, press `Cmd+U`.

## Release

Merge `main` into the `release` branch. GitHub Actions runs the tests, builds the `.dmg` and `prism.zip`, and publishes them in one release. `prism.zip` is Prism as a moon for Orbit, built from the same code. The release version is the project's version plus the next number, such as `0.0.1` and then `0.0.2`.

To publish a pre-release from `main`, open **Actions › Release › Run workflow** on GitHub. Its version ends in `-beta` and a number, such as `0.0.1-beta.1`.

## License

[MIT](LICENSE)
