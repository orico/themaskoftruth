# The Floor Is a Lie, in Godot 4

The same game as the Python version in the folder above, rebuilt for the Godot
4 game engine: the same levels, pictures, sounds, rules and timing.

## What you need

| Tool | Version | Used for |
|---|---|---|
| Godot | 4.8 (`brew install --cask godot`) | Running, testing and building the game |
| Java | 17 | Android build |
| Android command-line tools | Any recent | Android build; `tools/setup.sh` adds the packages Godot asks for |

## Commands

Run them from this folder.

| Command | What it does |
|---|---|
| `godot --path .` | Runs the game on the computer |
| `godot --path . -- --touch` | Runs it with the touch buttons showing, to try them with the mouse |
| `tools/test.sh` | Runs the tests with no window |
| `tools/replay_scenario.sh FOLDER` | Plays the scripted run in `../tools/scenarios.json` and saves a picture at each of its checkpoints into FOLDER, for comparing with the Python version |
| `tools/setup.sh` | One-time set-up of a Mac for phone builds |
| `tools/export_android.sh --install` | Builds the Android app and starts it on the attached phone |

## How to play

| Action | Keyboard | Touch screen |
|---|---|---|
| Start, and go on after a cleared level | Any key | Tap |
| Move | Arrow keys or W A S D | Arrow buttons |
| Put the mask on or take it off | M | MASK button |
| Restart the level | R | Restart button |
| Open the level editor | E | Editor button |
| Pause the music | B | Music button |
| Mute the music | U | Mute button |
| Jump to the exit (for testing) | C | Skip button |
| Leave the level editor | Escape | Back to Game button |

## Shared with the Python version

The files in `assets/` and the folder `levels` are links to the pictures,
sounds, fonts and levels in the folders above, so there is one copy of each
and both versions use it. A file's name here says what it is used for, for
example `assets/sprites/tile_fake.png`. Links like these need macOS or Linux.

## How it compares with the Python version

`tools/replay_scenario.sh` and the Python version's `tools/reference_frames.py`
play the same scripted run and print where the game stands at 22 checkpoints.

| What | Python version | Godot version |
|---|---|---|
| Rules, speeds, mask times, stars | As in `src/the_floor_is_a_lie` | The same; 19 of the 22 checkpoints print the same line, and the 3 others differ only for the reasons in the next rows |
| A click on a button | Acts two frames later | Acts at once |
| Leaving the level editor without saving | Restarts the level | Carries on with the attempt |
| Saving in the level editor | Writes a file the game never loads | Saves the player's own copy of the level, which is played from then on; "Restore Original" brings back the level as it came |
| Level editor toolbar | Covers the board's last column | Sits beside the board |
| A level's own mask and star settings | Read but not used | Used |
| "Level Editor" on the level-clear screen | Goes on to the next level | Opens the editor |
| Time and mask readouts | Also show on the title and result screens | Show only while playing |
| Stars on the level-clear screen | On black squares | Without the black |

## Where things are

| Folder | What is in it |
|---|---|
| `src/world` | Tiles, levels and where level files are kept |
| `src/play` | The rules: walking, the mask, animations, the score, one attempt at a level |
| `src/render` | Drawing the board, the player and what the mask puts over them |
| `src/ui` | Readouts, the title and result screens, touch buttons |
| `src/editor` | The level editor |
| `src/audio`, `src/input`, `src/config` | Sounds and music, keys, names and sizes |
| `src/app` | The start scene, which moves between the screens |
| `tests` | The tests and their runner |
