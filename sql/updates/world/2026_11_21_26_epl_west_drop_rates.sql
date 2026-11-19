-- Eastern Plaguelands: quest-item drop rates for A Gift For Fiona (27372), To Kill With Purpose (27451) and Dark Garb (27452).
-- Rule for this project: the correct rate when a source makes it certain, otherwise the less grindy candidate.
--
--  * Plaguehound Blood 60986 (27372, "from Runts and Frenzied ... a bit higher than 50 %", comments 2010-11-28 [+8],
--    2011-02-14): Plaguehound Runts 8596 drop it at 55 %, Frenzied Plaguehounds 8598 at 0.71 %, a low-sample figure (they live
--    in the east of the zone and are seldom killed for the quest). Not certain -> 58 %, the Runts' rate (MoP's choice).
--  * Living Rot 15447 (27451): 46-61 % on the six Corin's Crossing undead, 1.7 % on the Overstuffed Golem 45851. Both TDBs 100 %
--    (90 % on 45851); a 2011 comment [+8] "not 1:1". Not certain -> the TDBs' values. QuestRequired stays 0 as Legion has it:
--    Living Rot is neither an objective of 27451 (its objective is Coagulated Rot 15448, made from seven Living Rot by the Mortar
--    and Pestle) nor in its ItemDrop list, so Player::HasQuestForItem would refuse a quest-only drop.
--  * Death Cultist Headwear 61280 / Robes 61281 (27452) from Vile Tutors 8548 and Dark Summoners 8551: 24-28 %, Wowhead's average
--    of a progressive rate this core cannot reproduce. Ours (MoP's choice): 50 %.

UPDATE `creature_loot_template` SET `Chance` = 58 WHERE `Entry` = 8598 AND `Item` = 60986;

UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Item` = 15447 AND `Entry` IN (8525, 8526, 8531, 8538, 8541, 8543);
UPDATE `creature_loot_template` SET `Chance` = 90 WHERE `Item` = 15447 AND `Entry` = 45851;

UPDATE `creature_loot_template` SET `Chance` = 50 WHERE `Entry` IN (8548, 8551) AND `Item` IN (61280, 61281);
