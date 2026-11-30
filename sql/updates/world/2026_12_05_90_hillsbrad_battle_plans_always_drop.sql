-- Hillsbrad Foothills, Heroes of the Horde!: the Alliance Battle Plans (64307), the quest's only objective, are the quest drop of
-- the event's own Stormpike Battle Master (48515, summoned once per event by Kingslayer Orkus, npc_hillsbrad_orkus_heroes) at a
-- sniffed 99.89 %. One body in a thousand had no plans, and the player was left at an empty corpse until it decayed and the event
-- ended. The event needs them every time: always drop them to the player who has the quest.
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 48515 AND `Item` = 64307 AND `QuestRequired` = 1;
