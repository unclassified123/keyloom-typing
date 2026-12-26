![Keyloom practice screen](practice.png)

# Keyloom

An offline touch typing tutor for English QWERTY keyboards. Start with the bumps on F and J. Each of the 88 lessons has a guided half and a review. Space finishes each line except the last. A miss holds the cursor in place. Press the highlighted key to continue.

Reach 95% across both halves to unlock the next lesson. Accuracy counts correct presses divided by all attempts. There is no speed requirement. Finishing below 95% adds a short drill for the most missed key on retry. Best accuracy for each completed lesson stays in the local Qt data directory, normally `~/.local/share/keyloom/progress.ini`. Closing mid-lesson restarts that lesson on the next launch if it is the furthest unlocked.

| Keys | Action |
| --- | --- |
| Ctrl P | Open progress and key drills |
| Ctrl L | Open lessons, select with arrows and Enter |
| Ctrl K | Show or hide the keyboard |
| Ctrl R | Restart |
| Enter | Continue from results |
| Escape | Return to practice |
| F1 or Ctrl ? | Show shortcuts |
| Ctrl Q or Ctrl W | Quit |

## Build on Arch Linux

Use CMake, a C++ compiler, Qt 6 Base, Declarative, SVG and Wayland. Run `bin/test` to build and test offscreen. Two theme tests need permission to listen on temporary local sockets. Install for the current user with `cmake --install build --prefix ~/.local`.

## Practice and progress

Lessons 1–44 pair new reaches with consolidation. Lessons 45–66 build word patterns and fluency. Lessons 67–78 add numbers and symbols. Lessons 79–88 practice short passages. The first release's scores stay attached to their original lessons, with the new intervening exercises available for review.

![Progress with example data](progress.png)

Progress retains the last 100 completed attempts locally, including repeat attempts and separate drills. Each chart reads from oldest to newest. Red bars indicate accuracy below 95%. Speed uses five correct characters per word including spaces. The clock stops when the app loses focus or you open a menu and restarts on the next input. The history table lists the newest attempts first. Select a key in the breakdown to practice it using unlocked material. This replaces the current exercise without changing course scores or unlocks.

## Multiple Linux accounts

A system package installs the same executable, launcher, icon and license under `/usr` for all users. Run Keyloom as the signed-in desktop user. The app reads and writes that account's own Qt application data file, `$XDG_DATA_HOME/keyloom/progress.ini` (normally `~/.local/share/keyloom/progress.ini`). No Keyloom login is required. The file contains both scores and analytics. Installing, upgrading or removing the package leaves this file alone. Users sharing a single Linux login also share a Keyloom history.
