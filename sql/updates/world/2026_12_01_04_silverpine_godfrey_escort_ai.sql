-- Ruins of Gilneas, A Man Named Godfrey (27406) / Resistance is Futile (27423): the player's escorts, Belmont 45474 (Summon
-- Belmont 84944) and Arthura 45473 (Summon Arthura 84941), get npc_silverpine_godfrey_escort: their Wowhead Cataclysm / MoP
-- Classic abilities (Belmont Shadowstep, Backstab, Fan of Knives; Arthura Doomhowl, Unholy Smite, Unholy Darkness) and a creature's
-- health and damage at their level (HpMulti 15 / 30, as TDB HealthModifier) instead of a guardian's 1x health. Needs the
-- worldserver build with that script.
UPDATE `creature_template` SET `ScriptName` = 'npc_silverpine_godfrey_escort' WHERE `entry` IN (45473, 45474);
