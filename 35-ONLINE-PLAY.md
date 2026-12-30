# 35. Online play: rollback, replays, and what is missing for the real internet

Two ways are built: **rollback** for fast fights with few numbers, and **one host decides** for walking and carrying together. The kit is `proof/arcade/kit/net`. The room to try it is *Long Line* (`games/net_duel`): a duel on a bad line you can switch, and *Haul* for one to four people. *Last Lantern* (`games/arena`) and *Lantern Row* (`games/street`) use the same kit as whole games: lobby, match, rematch, goodbye. Start from them. All tests ran on one machine. That is said again at the end, because it matters.

![Long Line, 249 ms ping and 13 % loss, the far end in the small picture](design/arcade/net-duel-far-end.png)

## 1. Which way for which game

| Game | Way | Why |
|---|---|---|
| Fighting, arcade sports, 2 players | rollback | each step counts, the state is small |
| Co-op with physics | one host decides | Godot's physics isn't the same on every machine |
| Turn-based | send the choices | nothing is fast |
| Many players, money, ranks | own server | not in this handbook |

## 2. Rollback in plain words

1. Each machine sends its buttons, never places or health.
2. Your buttons count after a small delay, 2 steps. You don't feel it.
3. The other one's buttons are late. The game **guesses**: he still holds what he held.
4. The guess was wrong? Go back to that step, put in the true buttons, and play the steps again, all inside one picture.

| Number | Value |
|---|---|
| Delay of your own buttons | 0 to 4 steps, usually 2; a function picks it from the ping |
| Steps it may go back | 8 (at most 10); beyond that the game waits |
| States kept | 32 |
| Each packet carries | all buttons that aren't confirmed yet, so a lost packet costs nothing |
| Trouble shown, line lost | after 45 and after 300 silent steps |

*Measured on a line made by code:*

| Line | Goes back at most | Steps it had to wait |
|---|---|---|
| 50 ms ping, no loss | 0: the delay of 2 hides it | 0 |
| 120 ms ping, 5 % loss | 4 steps | 0 |
| 120 ms ping, 20 % loss | 8 steps | 0-1 |
| 200 ms ping, no loss | 5 steps | 0 |
| 200 ms ping, 20 % loss | 8 steps | 2-4 |

Each match had 2,400 steps and was the same at both ends as on one machine. The worst step took 0.2 to 2 ms (once 7.5 ms, with other programs running). Data 2.8 to 4.5 kB per second.

## 3. What the rules must be

- **Whole numbers.** A fraction can come out different on another machine.
- **Own chance.** The generator belongs to the saved state.
- **`save()` holds everything `step()` reads.** Forget one variable and the games drift apart after minutes. So a test lists all variables of the class and changes each one. *Measured:* 45 variables of a fighter, all saved, each comes back.
- **Fast.** Going back 8 steps means 9 steps in one picture. *Measured:* 17,600 to 19,800 steps and 30,500 to 33,300 saves with loads per second.
- **The picture never writes into the rules.** Sounds and sparks are events. An event that is played again after going back must not sound twice (`NetEvents`).

**Start here even for an offline game.** Rules that can be saved and played again give you replays, bots at 300 times the speed and honest tests. Added later, it is a rewrite.

## 4. When the two games differ (desync)

Every 30 steps both send a check number of the whole state. If they differ, the match ends honestly and writes both states into a file, **with the names of the numbers that differ**. "health of player 2" tells you where to look. Without names you search for days.

## 5. Replays

A replay is the setup plus the buttons, packed. *Measured:* 18 seconds of a fight are 1,850 bytes. It also keeps the check numbers. An old replay after a change of the rules says "from step 412 on it is different" instead of showing nonsense. A state every 60 steps lets you jump to any place.

Replays are also your bug reports: "send me the file".

## 6. Together, one host decides (*Haul*)

One to four people carry a coil of 90 kg over the roofs before the storm. The host moves the coil with real physics (Jolt). The others move themselves at once and show the coil as the host says.

| Number | Value |
|---|---|
| Lift of one person | 620 N, the coil weighs about 880 N: one drags, two carry |
| Hand lets go | 1.25 m from the handle |
| Clock | 130 s |
| Lightning | a ring on the floor 84 steps before, 22 % damage |
| Load on the other screens | 0.04 to 0.06 m off (*measured*, three programs on one machine) |

**The computer helper must be good enough, not perfect.** *Measured:* careful helpers arrive in 54 s with 100 %, careless ones lose after about 57 s.

What makes people laugh together: something heavy, a clock, and a voice only near people hear. `NetVoice` fades out by 14 m.

## 7. From rollback to a game: everything around the match

The fight was the easy half. Look at `arn_online.gd` and `arn_meet.gd` (3D) or `str_online.gd`, `str_session.gd` and `str_lobby.gd` (2D). They need:

| Moment | What must be there |
|---|---|
| Before | write a name and an address (letters, not game buttons), host or join, the own address to read to a friend, a way back while waiting |
| Nothing works | in plain words: "cannot be read", "Nobody answers at this address.", "Port ... is in use by another program." |
| Lobby | both choose, each sees the other's mark and the ping; the host sets rounds and stage; other rules or another version are refused at once |
| Match | names and ping on the screen. **No slow motion, no pause:** nothing may slow down one of the two |
| End | the match answers 45 steps longer (*Last Lantern*), or the other one never gets the last buttons |
| After | matches won are counted, once more with one button, choose again |
| Leaving | "Bob has left." is not the same as "does not answer any more". Say goodbye first, close the line a moment later |

- **Each picture shows an event once,** also after going back: one knock-out, one sound.
- **A game with fighters of its own** needs its own fingerprint in the lobby (`print_number`), or two versions meet and drift apart.
- *Tested:* for each of the two games two programs on one machine over UDP choose, fight, fight again, and one leaves. All check numbers were the same: 100 in the first fight of *Last Lantern* (3,024 steps), 57 in each match of *Lantern Row* (1,738 steps). *Last Lantern* also over a line made bad by code, 120 ms and one packet in twenty lost.

**Not in a browser.** A web page can't open a UDP line, so none of this works in the web build. Ask `OS.has_feature("web")` and say it on the page, as *Long Line* does. For browsers you need WebRTC or WebSocket and a server. That isn't built.

## 8. What is needed for real internet play

`NetEnet` reaches an address that answers: the same machine, the same house, a VPN, or a host whose router lets UDP port 47810 through. Most home routers don't let strangers in. For a game you sell, choose one:

| Way | Good | Cost |
|---|---|---|
| The platform's own network (Steam, consoles) | friends, invitations, carries the packets if needed | one more `NetLine` around it: six functions. Only on that platform |
| A small own server that introduces both (hole punching) | works for most homes, not all | a server, always on |
| A relay that carries everything | works nearly always | money each month, more ping |

**None of the three is built, none was tested.** Packets aren't secret either, and rollback gives both sides the whole state.

## Not proven

Two real machines, a real router, mobile lines, a real microphone, other processors. The line in the tests is made by code, with delay, wobble, loss and doubles. That proves the logic, not the internet.

## Ready prompt (after step 6, never at the end)

```
Build it: online play for {GAME}.
Read 35 and proof/arcade/kit/net/NOTES.md. Copy kit/net and kit/fight (net needs it).
1. First prove the rules: same buttons, same end; every variable saved; back 8 steps and forward again, same check number.
2. NetMatch instead of the step loop. Local, online and replay with the same lines.
3. NetLoop: 60, 120 and 200 ms, 0 and 20 % loss. Print the deepest way back, the waits and the worst step.
4. Two programs on one machine over UDP: the same check numbers.
5. The pages around the match (section 7), and a test in which one leaves in the middle.
6. Write into the report: not tested on two machines and not over the internet. Ask me which way of section 8 we take, before any account or cost.
```
