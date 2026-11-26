-- Creature flees follow MoP (mop_world) as the authority, after a playtest report that many creatures flee when wounded
-- without the emote, and many should not flee at all. Research note: internal notes flee-mop-authority.md.
-- * MoP has the creature but no flee: the flee-for-assist row is deleted (198 rows, plus Scourge Deathspeaker's doubled row; of which the ones marked [inert] belong to
--   creatures that are not SmartAI in Legion and never ran; deleted as cleanup). Exceptions kept: Vile Fin Tadpole (quest), Wayward
--   Plainstrider (quest "Unbidden Visitors" is about making them flee), creatures with a sniffed Legion flee text, and three
--   creatures MoP has no AI for that Cataclysm flees (Slimeshell Makrura, Crown Lackey, Crazed Digger).
-- * The flee sends the creature's own creature_text with BroadcastTextID 1150 if it has one (Creature::DoFleeToGetAssistance), so
--   withEmote 1 on top of it, or a separate "Say Text at 15% HP" row for the same group, showed "attempts to run away in fear!"
--   two or three times. Those flees get withEmote 0 (41) and the extra Talk rows go (53, including the ones of
--   creatures whose flee is deleted, which would otherwise emote without fleeing).
-- * Flees MoP (or, for Slimeshell Makrura, Cataclysm) has that still ran silently get withEmote 1 (13, plus Scourge Deathspeaker's doubled row below).
-- * The Black Knight's 10 s joust flee loses the emote again (it is no wounded flee), Riverpaw Runt stops emoting on pull.
-- * 54 generated creature_text rows for broadcast text 1150 (comment "combat Flee") had Type 2, which this core sends as
--   CHAT_MSG_PARTY instead of a monster emote; they become Type 16 like the sniffed rows.

-- generated flee texts: monster emote, not party chat
UPDATE `creature_text` SET `Type` = 16 WHERE `BroadcastTextID` = 1150 AND `Type` = 2 AND `comment` = 'combat Flee';

-- flees MoP does not have
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `action_type` = 25 AND (`entryorguid`, `id`) IN (
(-81113, 11), -- 38300 Spitescale Wavethrasher: MoP SmartAI for this creature has no flee
(-81110, 11), -- 38324 Darkspear Tribesman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(-81081, 11), -- 38046 Wildmane Cat: MoP SmartAI for this creature has no flee
(474, 11), -- 474 Rogue Wizard: MoP SmartAI for this creature has no flee
(476, 11), -- 476 Kobold Geomancer: MoP SmartAI for this creature has no flee
(596, 11), -- 596 Brainwashed Noble: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(881, 11), -- 881 Surena Caledon: MoP SmartAI for this creature has no flee
(1512, 2), -- 1512 Duskbat: MoP has no SmartAI for it and no other core (Cata/AC) flees it
(1534, 1), -- 1534 Wailing Ancestor: MoP SmartAI for this creature has no flee
(1536, 4), -- 1536 Scarlet Missionary: MoP SmartAI for this creature has no flee
(1838, 0), -- 1838 Scarlet Interrogator: MoP SmartAI for this creature has no flee
(1843, 2), -- 1843 Foreman Jerris: MoP SmartAI for this creature has no flee
(1848, 0), -- 1848 Lord Maldazzar: MoP SmartAI for this creature has no flee
(1885, 2), -- 1885 Scarlet Smith: MoP SmartAI for this creature has no flee
(1936, 1), -- 1936 Farmer Solliden: MoP SmartAI for this creature has no flee
(2003, 11), -- 2003 Shadow Sprite: MoP SmartAI for this creature has no flee
(2012, 11), -- 2012 Gnarlpine Pathfinder: MoP SmartAI for this creature has no flee
(2018, 11), -- 2018 Bloodfeather Sorceress: MoP SmartAI for this creature has no flee
(2644, 1), -- 2644 Vilebranch Hideskinner: MoP SmartAI for this creature has no flee
(2646, 1), -- 2646 Vilebranch Blood Drinker: MoP SmartAI for this creature has no flee
(2647, 1), -- 2647 Vilebranch Soul Eater: MoP SmartAI for this creature has no flee
(2648, 1), -- 2648 Vilebranch Aman'zasi Guard: MoP SmartAI for this creature has no flee
(2949, 1), -- 2949 Palemane Tanner: MoP SmartAI for this creature has no flee
(2977, 0), -- 2977 Venture Co. Taskmaster: MoP SmartAI for this creature has no flee
(3101, 11), -- 3101 Vile Familiar: MoP SmartAI for this creature has no flee
(3277, 2), -- 3277 Witchwing Roguefeather: MoP SmartAI for this creature has no flee
(3378, 2), -- 3378 Bael'dun Officer: MoP SmartAI for this creature has no flee
(3379, 0), -- 3379 Burning Blade Bruiser: MoP SmartAI for this creature has no flee
(4056, 0), -- 4056 Mirkfallon Keeper: MoP SmartAI for this creature has no flee
(4280, 2), -- 4280 Scarlet Preserver: MoP SmartAI for this creature has no flee
(4281, 2), -- 4281 Scarlet Scout: MoP SmartAI for this creature has no flee
(4282, 1), -- 4282 Scarlet Magician: MoP SmartAI for this creature has no flee
(4284, 11), -- 4284 Scarlet Augur: MoP SmartAI for this creature has no flee
(4285, 11), -- 4285 Scarlet Disciple: MoP SmartAI for this creature has no flee
(4409, 0), -- 4409 Gatekeeper Kordurus: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(4461, 0), -- 4461 Murkgill Warrior: MoP SmartAI for this creature has no flee
(4465, 1), -- 4465 Vilebranch Warrior: MoP SmartAI for this creature has no flee
(5258, 5), -- 5258 Woodpaw Alpha: MoP SmartAI for this creature has no flee
(5328, 11), -- 5328 Coast Crawl Deepseer: MoP SmartAI for this creature has no flee
(5649, 1), -- 5649 Sandfury Blood Drinker: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(5860, 1), -- 5860 Twilight Dark Shaman: MoP SmartAI for this creature has no flee
(5862, 1), -- 5862 Twilight Geomancer: MoP SmartAI for this creature has no flee
(6370, 0), -- 6370 Makrinni Scrabbler: MoP SmartAI for this creature has no flee
(7372, 11), -- 7372 Deadwind Warlock: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(8075, 11), -- 8075 Edana Hatetalon: MoP has no SmartAI for it and no other core (Cata/AC) flees it
(8419, 1), -- 8419 Twilight Idolater: MoP SmartAI for this creature has no flee
(8546, 0), -- 8546 Dark Adept: MoP SmartAI for this creature has no flee
(8876, 11), -- 8876 Sandfury Acolyte: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(8917, 3), -- 8917 Quarry Slave: MoP SmartAI for this creature has no flee
(9098, 11), -- 9098 Scarshield Spellbinder: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(9201, 11), -- 9201 Spirestone Ogre Magus: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(9547, 11), -- 9547 Guzzling Patron: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(10316, 7), -- 10316 Blackhand Incarcerator: MoP (and Cataclysm) run it from C++ npc_blackhand_incarcerator without a flee; only the AzerothCore script flees it at 30%
(10356, 2), -- 10356 Bayne: MoP SmartAI for this creature has no flee
(11322, 1), -- 11322 Searing Blade Cultist: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(11323, 1), -- 11323 Searing Blade Enforcer: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(11793, 17), -- 11793 Celebrian Dryad: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(11882, 11), -- 11882 Twilight Stonecaller: MoP SmartAI for this creature has no flee
(12856, 17), -- 12856 Ashenvale Outrunner: MoP SmartAI for this creature has no flee
(14447, 2), -- 14447 Gilmorian: MoP SmartAI for this creature has no flee
(15641, 9), -- 15641 Amani Axe Thrower: MoP SmartAI for this creature has no flee
(15950, 13), -- 15950 Grimscale Seer: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(16353, 2), -- 16353 Mistbat: MoP SmartAI for this creature has no flee
(16700, 3), -- 16700 Shattered Hand Legionnaire: MoP SmartAI for this creature has no flee
(17325, 0), -- 17325 Blacksilt Forager: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(17327, 3), -- 17327 Blacksilt Tidecaller: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17328, 1), -- 17328 Blacksilt Shorestriker: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17329, 0), -- 17329 Blacksilt Warrior: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(17330, 11), -- 17330 Blacksilt Seer: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17336, 11), -- 17336 Wrathscale Sorceress: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17496, 0), -- 17496 Cruelfin: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(17606, 11), -- 17606 Sunhawk Reclaimer: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17607, 4), -- 17607 Sunhawk Defender: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17608, 11), -- 17608 Sunhawk Pyromancer: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17609, 17), -- 17609 Sunhawk Saboteur: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17610, 4), -- 17610 Sunhawk Agent: MoP runs it from C++ (npc_captured_sunhawk_agent) without a flee [inert: not SmartAI in Legion, cleanup only]
(17678, 5), -- 17678 Sironas: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17713, 11), -- 17713 Bloodcursed Naga: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17722, 11), -- 17722 Coilfang Sorceress: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17722, 25), -- 17722 Coilfang Sorceress: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17801, 11), -- 17801 Coilfang Siren: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(17801, 25), -- 17801 Coilfang Siren: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(23679, 0), -- 23679 Garn Mathers: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(23794, 11), -- 23794 North Fleet Medic: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(23946, 9), -- 23946 North Fleet Marksman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(23956, 9), -- 23956 Dragonflayer Strategist: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(23956, 22), -- 23956 Dragonflayer Strategist: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(23983, 9), -- 23983 North Fleet Marine: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24014, 11), -- 24014 Necrolord: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24071, 9), -- 24071 Dragonflayer Heartsplitter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24071, 23), -- 24071 Dragonflayer Heartsplitter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24082, 9), -- 24082 Proto-Drake Handler: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24082, 22), -- 24082 Proto-Drake Handler: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24254, 11), -- 24254 Dragonflayer Prisoner: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(24255, 11), -- 24255 Dragonflayer Prisoner: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(24398, 9), -- 24398 Steel Gate Excavator: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24400, 11), -- 24400 Steel Gate Archaeologist: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24460, 9), -- 24460 Chillmere Tidehunter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24461, 11), -- 24461 Chillmere Oracle: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24540, 11), -- 24540 Necrotech: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24849, 9), -- 24849 Proto-Drake Rider: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(24849, 23), -- 24849 Proto-Drake Rider: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(25470, 11), -- 25470 Bloodspore Firestarter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(25949, 11), -- 25949 Ice Caller Briatha: MoP SmartAI for this creature has no flee
(26198, 9), -- 26198 Snowfall Glade Wolvar: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26319, 11), -- 26319 Anub'ar Cultist: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26356, 9), -- 26356 Redfang Hunter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26428, 11), -- 26428 Frostpaw Shaman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26434, 9), -- 26434 Frostpaw Trapper: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26447, 11), -- 26447 Drakkari Shaman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26554, 11), -- 26554 Dragonflayer Seer: MoP SmartAI for this creature has no flee
(26639, 11), -- 26639 Drakkari Shaman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26679, 9), -- 26679 Silverbrook Trapper: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26681, 11), -- 26681 Grumbald One-Eye: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26762, 11), -- 26762 Captain Emmy Malin: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26779, 9), -- 26779 7th Legion Wyrm Hunter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26795, 11), -- 26795 Drakkari Oracle: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26815, 11), -- 26815 Lieutenant Ta'zinni: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26825, 11), -- 26825 Howling Wolvar Shaman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(26827, 9), -- 26827 Howling Wolvar Lookout: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27072, 9), -- 27072 Amberpine Footman: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(27117, 9), -- 27117 Amberpine Scout: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(27160, 9), -- 27160 7th Legion Infantryman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27162, 9), -- 27162 7th Legion Sentinel: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27178, 9), -- 27178 Moa'ki Warrior: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27202, 11), -- 27202 Onslaught Raven Priest: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(27246, 11), -- 27246 Bishop Street: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27259, 11), -- 27259 Dragonflayer Flamebinder: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27278, 0), -- 27278 Snowplain Zealot: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(27351, 9), -- 27351 Argent Crusade Rifleman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27357, 11), -- 27357 Onslaught Raven Archon: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27539, 11), -- 27539 Frigid Necromancer: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27540, 9), -- 27540 Fordragon Marksman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27546, 9), -- 27546 Silverbrook Hunter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27560, 9), -- 27560 Darkspear Spear Thrower: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27564, 9), -- 27564 Alliance Conscript: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27576, 9), -- 27576 Fordragon Sentinel: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27588, 9), -- 27588 7th Legion Elite: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27677, 11), -- 27677 Fordragon High Priest: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27687, 11), -- 27687 Frigid Necromancer Attacker: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27713, 9), -- 27713 7th Legion Elite: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(27749, 9), -- 27749 Horde Conscript: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(28034, 9), -- 28034 Drakkari Snake Handler: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(28079, 9), -- 28079 Frenzyheart Hunter: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(28303, 11), -- 28303 Drakkari Water Binder: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(28388, 9), -- 28388 Jin'Alai Warrior: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(28410, 11), -- 28410 Dragonflayer Spiritualist: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(28602, 0), -- 28602 Death's Hand Acolyte: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(28733, 11), -- 28733 Anub'ar Shadowcaster: MoP runs it from C++ (npc_anub_ar_shadowcaster) without a flee [inert: not SmartAI in Legion, cleanup only]
(28733, 26), -- 28733 Anub'ar Shadowcaster: MoP runs it from C++ (npc_anub_ar_shadowcaster) without a flee [inert: not SmartAI in Legion, cleanup only]
(28939, 11), -- 28939 Scarlet Preacher: MoP runs it from C++ (npc_crusade_persuaded) without a flee [inert: not SmartAI in Legion, cleanup only]
(29028, 11), -- 29028 Prophet of Akali: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(29217, 11), -- 29217 Anub'ar Venomancer: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(29217, 26), -- 29217 Anub'ar Venomancer: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(29330, 9), -- 29330 Onslaught Harbor Guard: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(29333, 9), -- 29333 Onslaught Gryphon Rider: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(29338, 11), -- 29338 Onslaught Raven Bishop: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(29404, 9), -- 29404 Savage Hill Scavenger: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(29476, 9), -- 29476 Dagna Flintlock: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(29490, 11), -- 29490 Captain Hartford: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(29699, 9), -- 29699 Drakuru Raptor Rider: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(29820, 17), -- 29820 Drakkari God Hunter: MoP SmartAI for this creature has no flee
(30111, 6), -- 30111 Twilight Worshipper: MoP SmartAI for this creature has no flee
(30179, 2), -- 30179 Twilight Apostle: MoP SmartAI for this creature has no flee
(30233, 17), -- 30233 Sunreaver Scout: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(30238, 17), -- 30238 Silver Covenant Scout: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(30243, 9), -- 30243 Njorndar Spear-Sister: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(30263, 17), -- 30263 Silver Covenant Horseman: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(30265, 17), -- 30265 Sunreaver Hawkrider: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(30632, 11), -- 30632 Mjordin Water Magus: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(30755, 9), -- 30755 Kor'kron Reaver: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(30860, 17), -- 30860 Unbound Dryad: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(31145, 11), -- 31145 Shadow Adept: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(31267, 11), -- 31267 Ymirjar Element Shaper: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(31731, 11), -- 31731 Wyrm Reanimator: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(31832, 9), -- 31832 Kor'kron Infantry: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(32238, 11), -- 32238 Bitter Initiate: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(32711, 9), -- 32711 Warp-Huntress Kula: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(38032, 17), -- 38032 Crown Sprayer: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
(38575, 3), -- 38575 Oomlot Tribesman: MoP SmartAI for this creature has no flee
(39142, 4), -- 39142 Darkblade Cyn: MoP SmartAI for this creature has no flee
(40069, 17), -- 40069 Horde Poacher: MoP runs it from C++ (npc_feralas_horde_poacher), which scripts its own 30% run, not a flee-for-help [inert: not SmartAI in Legion, cleanup only]
(41302, 2), -- 41302 Galak Mauler: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(41305, 11), -- 41305 Galak Stormer: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(41306, 17), -- 41306 Galak Wrangler: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(41500, 11), -- 41500 Twilight Scorchlord: MoP SmartAI for this creature has no flee (Legion flee text is generated "combat Flee", not sniffed)
(45264, 9), -- 45264 Twilight Crossfire: MoP runs it from C++ (npc_twilight_crossfire) without a flee
(46952, 11), -- 46952 Chosen Seer: MoP runs it from C++ (npc_chosen_seer) without a flee
(46952, 26), -- 46952 Chosen Seer: MoP runs it from C++ (npc_chosen_seer) without a flee
(47152, 11), -- 47152 Twilight Elementalist: MoP runs it from C++ (npc_twilight_elementalist) without a flee
(47152, 26), -- 47152 Twilight Elementalist: MoP runs it from C++ (npc_twilight_elementalist) without a flee
(48440, 9), -- 48440 Mining Monkey: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(48440, 21), -- 48440 Mining Monkey: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(48441, 9), -- 48441 Mining Monkey: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(48441, 21), -- 48441 Mining Monkey: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(48442, 9), -- 48442 Mining Monkey: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(48442, 21), -- 48442 Mining Monkey: MoP SmartAI for this creature has no flee [inert: not SmartAI in Legion, cleanup only]
(49854, 11) -- 49854 Defias Blood Wizard: MoP has no SmartAI for it and no other core (Cata/AC) flees it [inert: not SmartAI in Legion, cleanup only]
);

-- Darkblade Cyn (39142): the Sprint (66060) at 10-30% that started its flee goes with it; MoP has neither
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39142 AND `source_type` = 0 AND `id` = 3 AND `action_type` = 11 AND `action_param1` = 66060;

-- the cast that linked to a deleted flee keeps running on its own
UPDATE `smart_scripts` SET `link` = 0 WHERE `source_type` = 0 AND (`entryorguid`, `id`) IN (
(1512, 1), -- 1512 Duskbat: keep the 30%/15% cast, it no longer links to the deleted flee
(10356, 1), -- 10356 Bayne: keep the 30%/15% cast, it no longer links to the deleted flee
(16353, 1) -- 16353 Mistbat: keep the 30%/15% cast, it no longer links to the deleted flee
);

-- separate 15% Talk of the flee text (group with BroadcastTextID 1150)
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `action_type` = 1 AND (`entryorguid`, `id`) IN (
(599, 13), -- 599 Marisa du'Paige: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(3926, 20), -- 3926 Thistlefur Pathfinder: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(4404, 13), -- 4404 Muckshell Scrabbler: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(5269, 13), -- 5269 Atal'ai Priest: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(5649, 2), -- 5649 Sandfury Blood Drinker: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(7372, 13), -- 7372 Deadwind Warlock: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(7379, 13), -- 7379 Deadwind Ogre Mage: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(9098, 13), -- 9098 Scarshield Spellbinder: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(9817, 13), -- 9817 Blackhand Dreadweaver: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(11319, 13), -- 11319 Ragefire Shaman: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(11322, 2), -- 11322 Searing Blade Cultist: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(11323, 2), -- 11323 Searing Blade Enforcer: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(11324, 13), -- 11324 Searing Blade Warlock: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(27117, 11), -- 27117 Amberpine Scout: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(27202, 13), -- 27202 Onslaught Raven Priest: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(27791, 11), -- 27791 7th Legion Rifleman: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(31145, 13), -- 31145 Shadow Adept: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(31832, 11), -- 31832 Kor'kron Infantry: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(35177, 20), -- 35177 Talrendis Raider: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(38926, 13), -- 38926 Twilight Flamecaller: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(39437, 20), -- 39437 Twilight Hunter: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(39637, 20), -- 39637 Goldrinn Defender: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(39643, 13), -- 39643 Hovel Shadowcaster: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(39756, 13), -- 39756 The Manipulator: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(39843, 13), -- 39843 Twilight Stormcaller: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(39974, 13), -- 39974 Twilight Inferno Lord: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(40562, 13), -- 40562 Twilight Initiate: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(40882, 13), -- 40882 Twilight Infiltrator: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(41027, 13), -- 41027 Wormwing Screecher: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(41500, 13), -- 41500 Twilight Scorchlord: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(45205, 20), -- 45205 Sultan Oogah: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(45264, 11), -- 45264 Twilight Crossfire: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(45772, 20), -- 45772 General Ammantep: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(46134, 20), -- 46134 High Commander Kamses: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(46402, 20), -- 46402 Ramkahen Citizen: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(46590, 1), -- 46590 Crazed Digger: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(46952, 13), -- 46952 Chosen Seer: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(46952, 28), -- 46952 Chosen Seer: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(46979, 20), -- 46979 Schnottz Air Trooper: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(46993, 20), -- 46993 Schnottz Air Officer: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(47067, 20), -- 47067 Schnottz Rifleman: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(47152, 13), -- 47152 Twilight Elementalist: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(47152, 28), -- 47152 Twilight Elementalist: its flee is deleted, so the 15% "attempts to run away in fear!" line goes too
(47699, 20), -- 47699 Ramkahen Field Worker: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(47730, 13), -- 47730 High Priest Sekhemet: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(47762, 13), -- 47762 Neferset Ritualist: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(48012, 20), -- 48012 Sergeant Mehat: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(48514, 20), -- 48514 Ramkahen Marksman: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(48625, 13), -- 48625 Neferset Scryer: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(48631, 20), -- 48631 Schnottz Elite Infantryman: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(48668, 20), -- 48668 Schnottz Elite Trooper: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(48874, 20), -- 48874 Mar'at Guardian: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
(48883, 20) -- 48883 Ramkahen Guardian: flee kept; the flee itself sends this creature_text, so the separate 15% Talk doubled it
);

-- flee kept, its own creature_text already shows the emote
UPDATE `smart_scripts` SET `action_param1` = 0 WHERE `source_type` = 0 AND `action_type` = 25 AND (`entryorguid`, `id`) IN (
(599, 11), -- 599 Marisa du'Paige: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(1538, 5), -- 1538 Scarlet Friar: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(2740, 1), -- 2740 Shadowforge Darkweaver: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(3926, 17), -- 3926 Thistlefur Pathfinder: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(4404, 11), -- 4404 Muckshell Scrabbler: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(5269, 11), -- 5269 Atal'ai Priest: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(7379, 11), -- 7379 Deadwind Ogre Mage: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(9817, 11), -- 9817 Blackhand Dreadweaver: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(11319, 11), -- 11319 Ragefire Shaman: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(11324, 11), -- 11324 Searing Blade Warlock: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(27791, 9), -- 27791 7th Legion Rifleman: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(28403, 13), -- 28403 Har'koan Subduer: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(33785, 3), -- 33785 The Black Knight: not a wounded flee: the mounted Black Knight runs off every 10 s in phase 1 to get room for Charge (Cata and AC have the same row with withEmote 0); the earlier pass gave it the fear emote, which then repeats every 10 s
(35177, 17), -- 35177 Talrendis Raider: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(38926, 11), -- 38926 Twilight Flamecaller: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(39437, 17), -- 39437 Twilight Hunter: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(39637, 17), -- 39637 Goldrinn Defender: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(39643, 11), -- 39643 Hovel Shadowcaster: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(39756, 11), -- 39756 The Manipulator: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(39843, 11), -- 39843 Twilight Stormcaller: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(39974, 11), -- 39974 Twilight Inferno Lord: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(40562, 11), -- 40562 Twilight Initiate: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(40882, 11), -- 40882 Twilight Infiltrator: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(41027, 11), -- 41027 Wormwing Screecher: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(45205, 17), -- 45205 Sultan Oogah: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(45772, 17), -- 45772 General Ammantep: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(46134, 17), -- 46134 High Commander Kamses: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(46402, 17), -- 46402 Ramkahen Citizen: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(46979, 17), -- 46979 Schnottz Air Trooper: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(46993, 17), -- 46993 Schnottz Air Officer: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(47067, 17), -- 47067 Schnottz Rifleman: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(47699, 17), -- 47699 Ramkahen Field Worker: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(47730, 11), -- 47730 High Priest Sekhemet: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(47762, 11), -- 47762 Neferset Ritualist: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(48012, 17), -- 48012 Sergeant Mehat: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(48514, 17), -- 48514 Ramkahen Marksman: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(48625, 11), -- 48625 Neferset Scryer: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(48631, 17), -- 48631 Schnottz Elite Infantryman: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(48668, 17), -- 48668 Schnottz Elite Trooper: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(48874, 17), -- 48874 Mar'at Guardian: MoP flees; double emote (withEmote 1 + own creature_text 1150)
(48883, 17) -- 48883 Ramkahen Guardian: MoP flees; double emote (withEmote 1 + own creature_text 1150)
);

-- flee kept, it ran silently
UPDATE `smart_scripts` SET `action_param1` = 1 WHERE `source_type` = 0 AND `action_type` = 25 AND (`entryorguid`, `id`) IN (
(2009, 0), -- 2009 Gnarlpine Shaman: MoP flees with the emote; Legion fled silently (no line of its own)
(2976, 0), -- 2976 Venture Co. Laborer: MoP flees with the emote; Legion fled silently (no line of its own)
(2978, 0), -- 2978 Venture Co. Worker: MoP flees with the emote; Legion fled silently (no line of its own)
(3115, 0), -- 3115 Dustwind Harpy: MoP flees with the emote; Legion fled silently (no line of its own)
(3116, 0), -- 3116 Dustwind Pillager: MoP flees with the emote; Legion fled silently (no line of its own)
(3750, 0), -- 3750 Foulweald Totemic: MoP flees (its row has withEmote 0, AC has 1); every kept flee gets the emote, a silent flee is the reported bug
(4653, 0), -- 4653 Gelkis Marauder: MoP flees with the emote; Legion fled silently (no line of its own)
(4659, 0), -- 4659 Maraudine Marauder: MoP flees with the emote; Legion fled silently (no line of its own)
(5645, 0), -- 5645 Sandfury Hideskinner: MoP flees with the emote; Legion fled silently (no line of its own)
(6020, 0), -- 6020 Slimeshell Makrura: MoP has no SmartAI for it; Cataclysm flees it with the emote, kept with the emote
(10676, 0), -- 10676 Raider Jhash: MoP flees with the emote; Legion fled silently (no line of its own)
(34635, 0), -- 34635 Kurak: MoP flees with the emote; Legion fled silently (no line of its own)
(36816, 0) -- 36816 Talrendis Defender: MoP flees with the emote; Legion fled silently (no line of its own)
);

-- Riverpaw Runt (97): its aggro line pointed at group 0, which is the flee emote, so it said "attempts to run away in fear!" on
-- pull; group 1 is its aggro line ("Whose bones will swallow ..."), as MoP's aggro say
UPDATE `smart_scripts` SET `action_param1` = 1 WHERE `entryorguid` = 97 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 1 AND `action_param1` = 0;

-- Scourge Deathspeaker (27615): two id 14 flee rows at 15% (one with the emote, one silent linking to a Talk 0 the creature has
-- no text for), so it fled twice; MoP has only the flee with the emote, so the silent row and its empty Talk go
DELETE FROM `smart_scripts` WHERE `entryorguid` = 27615 AND `source_type` = 0 AND ((`id` = 14 AND `link` = 15 AND `action_type` = 25) OR (`id` = 15 AND `event_type` = 61 AND `action_type` = 1));

-- Generated "combat Flee" texts (not sniffed) of SmartAI creatures whose flee is deleted above: dead data while they stay
-- SmartAI, but the core AggressorAI would flee them again through them if they ever lost their AIName.
DELETE FROM `creature_text` WHERE `BroadcastTextID` = 1150 AND `comment` = 'combat Flee' AND `CreatureID` IN
(5649, 7372, 9098, 11322, 11323, 27117, 27202, 31145, 31832, 41500, 45264, 46952, 47152);
