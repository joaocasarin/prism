<p align="center"><img src="Prism/Icon.png" width="128" alt="Prism icon"></p>

# Prism

Prism is a moon for [Orbit](https://github.com/joaocasarin/orbit), the Mac app that holds small tools. It switches your Mac's top-row keys based on the app in focus.

Pick the apps that need F1–F12, such as a game. While one of them is in focus, the keys work as F1–F12 without holding `fn`. In every other app, they go back to your Mac's default, such as brightness, volume and media controls.

Prism doesn't open by itself. Orbit downloads it, shows its screen and keeps it working in the background.

## Contents

- [Install](#install)
- [Use](#use)
- [Develop](#develop)
- [Release](#release)
- [License](#license)

## Install

You need a Mac with Apple silicon and macOS 15 or later.

1. [Install Orbit](https://github.com/joaocasarin/orbit#install) and open it.
2. Click **Find Moons**, then **Download** next to Prism. It turns on as soon as the download ends.

New versions also show up in **Find Moons**. Your chosen apps stay when you update.

If you have the old Prism app, turn off **Open at login** in its window, quit it and delete it. With both running, they compete for the keyboard. The apps you chose there don't come along, so choose them again in Orbit.

## Use

1. Open Prism from Orbit's window or from Orbit's menu in the menu bar.
2. Turn on the apps that should use F1–F12. Open apps are in the list, along with the ones you changed before.

Prism works only while Orbit is running. To have it back after a restart, open the **…** menu in Orbit's window and turn on **Open at Login**. When you turn Prism off or quit Orbit, the keys go back to your Mac's default.

## Develop

You need a Mac with Apple silicon, macOS 15 or later, and Xcode 27.3 or later. Open `Prism.xcodeproj` and select the **Prism** scheme and the **My Mac** destination.

| To check | Use |
|---|---|
| Prism working, with your apps and keyboard | `Cmd+R` |
| How the screen looks while you edit it | The preview |
| The rules, the keyboard and the built moon | The tests, with `Cmd+U` |
| The moon inside Orbit, before a release | A build in Orbit |

### Run it

1. If Prism is on in Orbit, turn it off there. Two copies compete for the keyboard.
2. Press `Cmd+R`. Prism opens in a plain window and works as it does in Orbit, with breakpoints and the console available.
3. Turn on an app, switch to it and press a key such as `F1`.
4. Close the window to finish. This puts the keys back to your Mac's default, which **Stop** in Xcode may not do.

The window comes from `PrismRunner`, a small app that stands in for Orbit. It keeps its own settings, and releases don't include it.

### Preview the screen

Open `Prism/UI/AppList.swift` and show the canvas with **Editor › Canvas**. It updates as you edit the code. The preview keeps its own settings and doesn't change the keyboard.

### Try a build in Orbit

Build the moon with a version higher than the one you have:

```bash
scripts/build-moon.sh 0.0.3
```

The script creates `build/prism.zip`. Then follow [Try it in Orbit](https://github.com/joaocasarin/orbit/blob/main/DEVELOP.md#try-it-in-orbit), which shows how to serve that file to a development build of Orbit.

## Release

Merge `main` into the `release` branch. GitHub Actions runs the tests, builds `prism.zip` and publishes it in a release. Orbit's catalog looks for new versions every hour. The release version is the project's version plus the next number, such as `0.0.1` and then `0.0.2`.

To publish a pre-release from `main`, open **Actions › Release › Run workflow** on GitHub. Its version ends in `-beta` and a number, such as `0.0.1-beta.1`. Orbit doesn't list pre-releases.

## License

[MIT](LICENSE)
