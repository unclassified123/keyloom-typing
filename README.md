# Keyloom

**Learn touch typing on Linux, one pair of keys at a time.** Keyloom starts with the raised marks on **F** and **J**. By lesson 88 you’re typing full passages with punctuation, times, prices and dates.

![Keyloom showing the first lesson and its finger guide](practice.png)

Keyloom runs offline as a native Qt 6 app. It follows your Omarchy theme and works on other Linux desktops with a built-in dark theme. The current course uses **English US QWERTY**.

## Install on Omarchy or Arch Linux

For a tagged release, open [Releases](https://github.com/unclassified123/keyloom-typing/releases). Run `uname -m` to choose the package that matches your machine. Download the matching `.pkg.tar.zst` file and `SHA256SUMS` to the same folder. From that folder, run the following for version 0.2.2.

```bash
pkg="keyloom-0.2.2-1-$(uname -m).pkg.tar.zst"
grep -F "  $pkg" SHA256SUMS | sha256sum --check - && sudo pacman -U "./$pkg"
```

Open **Keyloom** from the app launcher or run `keyloom` as your regular user. The package installs for every Linux account. Each account gets separate progress automatically. For a manual package upgrade, repeat the install with the new release.

## Your first session

Rest your index fingers on F and J. Type the highlighted character and use a thumb for spaces, including at the end of each line. If you miss a key, the cursor waits until you press it correctly. There’s no need to backspace.

Each lesson combines guided practice with a review. **95% accuracy** unlocks the next lesson at any speed. After a missed target, retrying adds a warm-up for your most missed key.

| Lessons | Skills |
| --- | --- |
| 1–44 | Home row, upper and lower reaches, capitals and short sentences |
| 45–66 | Common letter pairs, word endings and rhythm |
| 67–78 | Numbers, dates, email addresses and symbols |
| 79–88 | Conversations, notes and short stories |

## Find what to practice next

![Progress charts and ranked key accuracy using sample data](progress.png)

**Ctrl+P** opens Progress. Click a key to build a separate drill from unlocked material. Starting a drill replaces the current exercise and leaves course scores unchanged.

- The charts show recent attempts from oldest to newest. Red bars mark accuracy below 95%.
- Accuracy is correct presses divided by all attempts. Five correct characters count as one word, including spaces.
- The timer pauses when you switch apps or open a menu. It resumes on your next input.

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| Ctrl+L | Browse lessons with the arrow keys and Enter |
| Ctrl+P | View progress and practice individual keys |
| Ctrl+K | Toggle the keyboard guide |
| Ctrl+R | Restart the exercise |
| Enter | Continue after a lesson |
| Esc | Return to practice |
| F1 or Ctrl+? | Toggle shortcut help |
| Ctrl+Q or Ctrl+W | Quit |

## Build from a source checkout

On Arch Linux, install the build dependencies and run the test suite.

```bash
sudo pacman -S --needed base-devel cmake qt6-base qt6-declarative qt6-svg qt6-wayland ttf-liberation
bin/test
./build/keyloom
```

Two theme tests need permission to create local Unix sockets. For a user-only source install run `cmake --install build --prefix ~/.local`. Avoid mixing this with a system package since a local launcher or executable can take precedence.

## Local data

Keyloom saves best scores and the last 100 completed attempts in `$XDG_DATA_HOME/keyloom/progress.ini`, normally `~/.local/share/keyloom/progress.ini`. Back up this file to keep your history. The app reopens at the furthest unlocked lesson. Unfinished exercises restart. People sharing a Linux login share the same history.

## Contributing

Issues and pull requests are welcome. For a layout problem include your window size, theme and a screenshot. For course corrections include the lesson number. Run `bin/test` before submitting changes. Please keep personal progress files out of reports.

Released under the [MIT license](LICENSE).
