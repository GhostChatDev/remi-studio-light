# Online kit: what it does and what it does not

**Use it.** `NetMatch` replaces the step loop of a game (see the head of `net_match.gd`). `NetLobby` brings two machines to the same setup. `NetReplay` keeps a match as a small file.

**What must be true for rollback.** The rules are whole numbers, `save()` holds everything that `step()` reads, chance comes from the saved generator, and the picture never writes into the rules. A new variable in the rules must go into `save()`.

**The way from one house to another.** `NetEnet` reaches an address that answers: the same machine, the same house, a VPN, or a host whose router forwards UDP port 47810. Most home routers do not let a stranger in, and many mobile lines share one address between thousands of people. For a game that is sold you need one of these:
1. A platform's own network (Steam, console, Epic): players find each other by friend list, the platform opens the way or carries the packets. Write one more `NetLine` with six functions around it.
2. Your own small server that tells both ends their outside addresses so that both can send first (hole punching). This works for most pairs of home routers, not for all.
3. A relay that carries the packets for the rest. It costs money every month and adds the way to the relay to the ping. A match needs about 5 kB a second in each direction.

None of these three is in this kit, and none was tested.

**Safety.** Packets are not secret and the sender is not proven. Every number that comes in is checked, no objects are decoded, and true buttons are never changed afterwards. A player with a changed program can still see the whole state, because rollback gives it to both.

**Voice.** `NetVoice` sends 8-bit sound at 16 kHz, about 17 kB a second for each listener, only to players who stand near. It has no echo removal and no noise filter: tell players to wear headphones.
