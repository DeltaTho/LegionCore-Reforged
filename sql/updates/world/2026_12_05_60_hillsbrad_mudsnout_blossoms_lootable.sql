-- Hillsbrad Foothills, Nethander Stead, Kasha Will Fly Again (28354, 8 Mudsnout Blossoms 3502): the blossoms 1723 can be looted,
-- and they grow on MoP's eight spots in the field instead of Legion's seven at its western edge (user report, 2026-11-29).
--
-- Why nobody could loot them: Legion's template (VerifiedBuild 1, not a sniff) is type 50 GATHERING_NODE with GO_FLAG_INTERACT_COND
-- (flags 4). That flag shuts the object in the client until the server sends GO_DYNFLAG_LO_ACTIVATE, and
-- GameObject::BuildValuesUpdate sets that flag only for questgiver, chest, goober and capture point objects, never for type 50, so
-- the blossom could not be clicked even with the quest. Type 50 also reads Data14 as a spell cast at loot (Player::SendLoot), and
-- 19676 is Tame Snow Leopard (a stun plus quest credit 6084); for a chest, Data14 is openTextID.
-- TDB 4.4.2.26081 and retail 12.1.0.26091 both have 1723 as type 3 (chest), with lock 259 (Data0), consumable (Data3) and 19676 in
-- Data14. Legion's 7.x-sniffed quest herbs with the same lock are chests too, laid out the same way: Banshee's Bells 205423 (type 3,
-- flags 4, Data0 259, Data3 1, Data14 19676, VerifiedBuild 26124) and Rotberry Bush 205559 (26124). A chest gets
-- GO_DYNFLAG_LO_ACTIVATE while the player has quest loot from it (ActivateToQuest: LootTemplates_Gameobject.HaveQuestLootForPlayer;
-- gameobject_loot_template 1723 gives 3502 at 100 %, QuestRequired). Data1 keeps Legion's loot id 1723. No other column changes.
UPDATE `gameobject_template` SET `type`=3 WHERE `entry`=1723 AND `type`=50;

-- Where they grow: Legion's 7 rows are TDB 4.4.2/12.1.0's 7 (VerifiedBuild 0 there, never sniffed). MoP (LoA commit 60840a86,
-- 2026-11-05) put 8 on the Wowhead MoP Classic map pins at the Stead (WorldMapArea 24 conversion, every z within 0.3 yd of the
-- terrain). Four of Legion's rows sit on those pins (0.0 yd) and stay: 39002, 39004, 39008, 39010.
-- The other three have no pin within 13 yd and go (MoP removed its unpinned blossoms by the same test):
--   39003 (-954.894, -991.495) 23.6 yd, 39005 (-940.575, -952.318) 13.0 yd, 39009 (-942.694, -915.927) 17.2 yd.
-- Four blossoms come on the pinned spots Legion lacks (MoP guids 158370, 4100013-4100015; 1.9 yd from its pin for 158370), with
-- the 30 s respawn of 2026_11_16_26. 8 blossoms for 8 items. New guids 25949660-25949663, free.
DELETE FROM `gameobject` WHERE `guid` IN (39003, 39005, 39009) AND `id`=1723;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25949660 AND 25949663;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `AiID`, `state`, `isActive`, `personal_size`) VALUES
(25949660, 1723, 0, 267, 289, 1, 1, '', -869.346, -993.5,    30.3479, 0.0174525, 0, 0, 0.00872614, 0.999962, 30, 255, 0, 1, 0, 0),
(25949661, 1723, 0, 267, 289, 1, 1, '', -930.55,  -960.525,  30.356,  0.0174525, 0, 0, 0.00872614, 0.999962, 30, 255, 0, 1, 0, 0),
(25949662, 1723, 0, 267, 289, 1, 1, '', -914.342, -1023.737, 30.348,  0.0174525, 0, 0, 0.00872614, 0.999962, 30, 255, 0, 1, 0, 0),
(25949663, 1723, 0, 267, 289, 1, 1, '', -917.583, -1043.188, 30.348,  0.0174525, 0, 0, 0.00872614, 0.999962, 30, 255, 0, 1, 0, 0);
