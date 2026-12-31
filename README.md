# This game lays siege to a town for 15 bucks

**We do not use this app now (`2026-12-31`).**
You can read this repo, but no one works on it.

`fifteen-dollar-siege` turns one meme into a siege game.
You lead 100 men, picked at chance, with clubs and slingshots.
They fight a town of 2,000 in the year 1100 AD.
You have 15 bucks to spend on boosts from a list of 25.
The list holds boosts from "+50 men" to 300 paper wasps.
The game shows no words.
It tells you things through small signs, coins, and counts.
It also tells you things through the way things move, and through sound.

The team wrote the game in GDScript for Godot 4.7.2.
It has a Linux desktop build.
It also has a web build, and that build runs on one thread.
It also has an Android build for your phone.

## These steps install and run the game

```bash
# You run the first line once, and once more after each pull.
# It sets up the tools, GUT, the hooks, and links to the big files.
./install.sh
# This line shows the game in a window with sound on, in dev mode.
# In dev mode, the F12 key adds a note to the frame.
./run.sh
# This line takes you straight to a siege.
./run.sh --mode=watch --loadout=double_men,fifty_men --seed=7
```

## The game has three modes

You pick a mode on the hub.
You buy up to 15 bucks of boosts in the shop.
Then you press go.

- In **Watch**, the siege plays out on its own, and you watch it.
- In **Command**, you get the same siege, and you lead it.
- In **Command**, you plant a rally flag and call a charge.
- In **Command**, you can also call the men back.
- In **Lab**, the game runs your kit a lot of times.
- Then **Lab** shows how much of the time that kit wins.

A win earns up to three stars.
A cheap band of men earns more stars.
The hub keeps the best stars for each mode.
It keeps the boosts that won you a siege.
It also keeps your best win rate in **Lab**.

## These keys drive the game

The hub, the shop, and the end screen take these keys:

- The keys `1`, `2`, `3`, and `4` pick big buttons left to right.
- Some screens have just three big buttons, so they skip the `4` key.
- The `Backspace` key takes you back one screen.

The shop takes one more key:

- The `2` key hits the die sign.
- The die picks a whole kit at chance.

The fight takes these keys:

- The `Space` key puts the fight on hold.
- The keys `1` to `4` set the speed to `x1`, `x2`, `x4`, or `x8`.
- The `Enter` key calls a charge.
- The `Backspace` key calls the men back.
- The `0` key fits the fight in the view.
- The wheel zooms the view in and out.
- You pan the view with a drag.
- A click plants the rally flag.

Each screen takes these keys:

- The `Esc` key brings up the pause menu.
- In that menu, the keys `4` and `5` set how loud the songs play.
- In that menu, `6` and `7` set how loud the other sounds play.
- In dev mode, the `F12` key adds a note to the frame.

A pad drives the game through the focus and its face buttons.
On a touch screen, you press the same buttons with your hand.
There, the menu button takes the place of the `Esc` key.
On a phone, the back button brings up the menu in a siege.
On the other screens, it takes you back to the start screen.
On the start screen, it quits the game.

The `run.sh` script makes a film of your play.
The `game_recording` tool from `kuhyx/utils` makes that film.
The `./install.sh` script sets up that tool.
The `scripts/recordings.sh latest` line lists the key spots in the last film.

## These scripts test the game with your help

```bash
# This line runs each task in turn.
# Each task starts the game in a set state.
# Then you give it a yes or a no.
scripts/playtest.sh
# This line runs just the task whose file starts with 04.
scripts/playtest.sh 04
```

Each task in `scripts/handoff/` starts the game, or the browser.
It shows you one thing that only you can judge.
Then it asks you one thing.
After a no, it asks you to write one line on what went wrong.
The tool writes your words to `feedback/playtest-answers.jsonl`.
Just the sound task plays sound.
Each task also takes the `--check` flag.
That flag runs the same start with no sound, on a private screen.
In that run, the task asks you nothing.

## These scripts check the code

```bash
# GUT runs the tests with no screen.
scripts/test.sh
# The bot plays each mode on a private Xvfb screen.
scripts/autodrive_all.sh
# This line lists the gate groups, and each group runs in less than 60 seconds.
scripts/check.sh --list
# This line runs the fast group first.
# Then you run play, bots, tools, sim, build, web, and handoff.
scripts/check.sh --group fast
```

Each agent must read `CLAUDE.md` first.
That file holds the run rules and the deals that the code keeps.
It also holds the save guard.

## This list shows where things are

- `src/core/` holds the boosts, the kit rules, the sim, and the Lab.
- That code holds pure rules and no screen code.
- `src/view/` and `src/ui/` hold the flow, the screens, and the small signs.
- `src/audio/` holds the sound lead.
- `tools/audio/` holds the code that makes the songs and the sounds.
- `src/autodrive/` holds the bot that runs with `--autodrive=<mode>`.
- `src/dev/` holds this game's side of the dev mode, the host glue.
- The `godot_dev_tools` code from `kuhyx/utils` gives the dev mode.
- The `install.sh` script mounts that mode at `addons/dev_tools`.
- `tools/recording/` holds the way this game sets up the film tool.
- The `game_recording` tool from `kuhyx/utils` makes that film.
- `scripts/handoff/` and `scripts/playtest.sh` hold the test tasks and the script that runs them.
- `tests/` and `scripts/` hold the GUT and `unittest` suites and each gate.
- `DOCS-design.md` holds the goal, the rules, and the core API.
- That file also names the source of each fixed value.
- `DOCS-features.md` maps each part of the game and the core flows.
- `CREDITS.md` tells you where the code, the tools, and the art come from.
