# Online play and other devices: what a prototype builds

Read when the brief is written, and only when the person's words ask for online play, VR, a
phone or a console. A prototype is one Godot project run on one machine: nothing here is played
over a network or on the device itself, and the brief says so in plain words before anything is
built.

## Online play: name the level

Online play comes in five levels. Name the one their words ask for on the brief's Out of scope,
in its plain words, with what this prototype builds instead. When the genre's sheet has an
Online line, its stand-in is the one for that genre; this table names the level.

| Level | What they ask for | What the prototype builds instead |
|---|---|---|
| on one screen | friends playing together at one screen, keyboard or set of gamepads | that, as asked: it is not online at all |
| async | leaderboards, ghosts, daily challenges, turns taken over days | a daily seed from the date with a code to share it, a local leaderboard, a ghost of your own best run |
| session | a match or co-op with friends on their own machines | players on one screen, and bots in the empty seats, named as bots |
| dedicated servers | ranked or competitive play against strangers | bots in the seats, named as bots, with lag only as a tuning value |
| persistent world | a world many players share at once, an MMO | bot players on this machine, named as bots, and the character saved here |

- **The brief's line:** `Online: <the level>: needs a server, so not built; built instead: <the
  stand-in>`. On one screen has no Online line: it is built as asked.
- **More than one level** (a co-op game with a leaderboard): one Online line, the highest level
  named, and each stand-in after it.
- **LAN play asked for by name:** the prototype may use Godot's high-level multiplayer
  (`ENetMultiplayerPeer`, two instances on one machine), and the line says `Online: LAN, as you
  asked: not checked (the check runs one instance)`.
- **The stand-in never proves the online game.** A bot is not a person and a tuning value is not
  real lag: the stand-in shows whether the idea is fun, not whether it holds up over a network.

## VR

`Platform: VR: this toolkit has no route for VR (no checks and no proof that a VR game works).
The prototype is a flat-screen game instead.`

It is built flat only on Build it with this line on the brief; Change something asks what they
would like instead. With nobody there, it is built flat and the line is *provisional*.

## A phone

`Platform: phone: the prototype runs on the desktop; touch controls are built from your words
as mouse stand-ins, and no check plays them. An Android or iOS export comes later.`

## A console

`Platform: console: a console port goes through a licensed porting partner (the console makers'
kits are private, so this toolkit cannot build or check one); the desktop prototype is where it
starts.`

Their goal stays as they said it; the prototype is built as for any other.
