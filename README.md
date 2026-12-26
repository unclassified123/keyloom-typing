![Keyloom practice screen](practice.png)

# Keyloom

An offline touch typing tutor for English QWERTY keyboards. Start with the bumps on F and J. Each of the 22 lessons has a guided half and a review. Space finishes each line except the last. A miss holds the cursor in place. Press the highlighted key to continue.

Reach 95% across both halves to unlock the next lesson. Accuracy counts correct presses divided by all attempts. There is no speed requirement. Finishing below 95% adds a short drill for the most missed key on retry. Best accuracy for each completed lesson stays in the local Qt data directory, normally `~/.local/share/keyloom/progress.ini`. Closing mid-lesson restarts that lesson on the next launch if it is the furthest unlocked.

| Keys | Action |
| --- | --- |
| Ctrl L | Open lessons, select with arrows and Enter |
| Ctrl K | Show or hide the keyboard |
| Ctrl R | Restart |
| Enter | Continue from results |
| Escape | Return to practice |
| F1 or Ctrl ? | Show shortcuts |
| Ctrl Q or Ctrl W | Quit |

## Build on Arch Linux

Use CMake, a C++ compiler, Qt 6 Base, Declarative, SVG and Wayland. Run `bin/test` to build and test offscreen. Two theme tests need permission to listen on temporary local sockets. Install for the current user with `cmake --install build --prefix ~/.local`.
