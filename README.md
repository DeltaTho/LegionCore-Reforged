# LegionCore-Reforged: old-world quest restoration

A fork of [Titans-Project/LegionCore-Reforged](https://github.com/Titans-Project/LegionCore-Reforged), a World of
Warcraft: Legion (7.3.5, build 26972) server core. Building, installing and running are the same as upstream: see the
upstream README.

## The goal of this fork

The end goal is a Legion core that gives a similar experience to
[AzerothCore with Playerbots](https://github.com/mod-playerbots/azerothcore-wotlk) and
[mod-individual-progression](https://github.com/ZhengPeiRu21/mod-individual-progression): a world one player, or a few
friends, can level through from the first quest to the last, zone by zone and expansion by expansion, with every quest
working the way it did on retail.

That needs the levelling zones to work first, and that is what this fork does today. The quests are fixed in our
[Mists of Pandaria 5.4.8 core](https://github.com/DeltaTho/Legends-of-Azeroth-Pandaria-5.4.8) first, ported forward to
7.3.5 here, and then polished and tested on this core. Each port is checked against the 7.3.5 client data and the
rows Legion already has: where Legion's own version is as good or better it is kept, and faults that only exist on
Legion are fixed here.

## For upstream developers

Everything here is offered to LegionCore-Reforged. Take the whole branch, a zone, or single commits.

- One fix per commit. The message says what the player sees now, what the cause was and where the data comes from
  (sniffed databases, 7.3.5 DB2, quest comments of the time), and what is our own choice where no source exists.
- `Ported-From:` names the 5.4.8 commit a fix came from. `Legion-only` marks a fix that has no 5.4.8 counterpart.
- Database changes are files under `sql/updates/`, named by date and zone. Scripts are under `src/server/scripts/`.
- Upstream's commits are unchanged, so the branch merges with upstream `main`. It is only ever added to, never
  rewritten.
- "Not tested in game" in a message means what it says: the change was dry-run against the database or compiled, and
  the play test is still to come. The table below shows which zones have had theirs.

## Zones

Every zone we have worked on, on either core. Zones not listed have not been looked at yet.

- **Needs Port**: fixed on the 5.4.8 core, not brought to this core yet.
- **Ported**: on this branch, not yet play-tested from start to finish on this core.
- **Tested**: ported and play-tested on this core.

"(partial)" means single chains or fixes, not a pass over the whole zone.

| Zone | Levels | Factions | Status |
|---|---|---|---|
| Deathknell | 1-5 | Horde (partial) | Ported |
| Tirisfal Glades | 1-10 | Horde (partial) | Ported |
| Valley of Trials | 1-5 | Horde | Ported |
| Echo Isles | 1-5 | Horde | Ported |
| Durotar | 1-10 | Horde | Ported |
| Camp Narache | 1-5 | Horde | Ported |
| Mulgore | 1-10 | Horde | Ported |
| Kezan | 1-5 | Horde | Ported |
| The Lost Isles | 1-12 | Horde | Ported |
| Gilneas City | 1-5 | Alliance (partial) | Ported |
| Gilneas | 1-12 | Alliance (partial) | Ported |
| Silverpine Forest | 10-20 | Horde (partial) | Ported |
| Ruins of Gilneas | 10-20 | Horde (partial) | Ported |
| Northern Barrens | 10-20 | Horde | Ported |
| Azshara | 10-20 | Horde | Needs Port |
| Hillsbrad Foothills | 20-25 | Horde, Alliance (partial) | Ported |
| Ashenvale | 20-25 | Horde | Needs Port |
| Arathi Highlands | 25-30 | Horde, Alliance | Ported |
| Northern Stranglethorn | 25-30 | Horde, Alliance | Needs Port |
| Stonetalon Mountains | 25-30 | Horde | Needs Port |
| The Cape of Stranglethorn | 30-35 | Horde, Alliance | Needs Port |
| The Hinterlands | 30-35 | Horde, Alliance (partial) | Ported |
| Western Plaguelands | 35-40 | Horde, Alliance | Ported |
| Eastern Plaguelands | 40-45 | Horde, Alliance | Ported |
| Badlands | 44-48 | Horde, Alliance | Ported |
| Searing Gorge | 47-51 | Horde, Alliance | Ported |
| Burning Steppes | 49-52 | Horde, Alliance | Ported |
| Swamp of Sorrows | 52-54 | Horde, Alliance | Ported |
| Blasted Lands | 54-60 | Horde, Alliance | Needs Port |

## Other changes

- Core and spell fixes found while porting (quest credit, phasing, vehicles, SmartAI actions that behaved differently
  from 5.4.8).
- A module loader: see [modules/README.md](modules/README.md).

## Credits and license

All credit for the core goes to the LegionCore-Reforged team, the LegionCore contributors before them and the
TrinityCore authors. This fork is under the same license as upstream: see [LICENSE](LICENSE).
