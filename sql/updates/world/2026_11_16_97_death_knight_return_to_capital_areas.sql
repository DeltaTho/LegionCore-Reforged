-- Return to Stormwind 58530 and Return to Orgrimmar 58551 force Stormwind 72 / Orgrimmar 76 to Unfriendly on a new death
-- knight, and a forced Unfriendly faction refuses interaction (Player::GetNPCIfCanInteractWith). UWOW's rows applied them
-- everywhere from Taking Back Acherus 13165 rewarded until 13188 / 13189 rewarded, so a death knight was refused by every
-- Stormwind or Orgrimmar NPC in the world for that whole span, and for good after abandoning the last quest.
-- TDB 4.4.2 and 12.1.0 (retail): only in Elwynn Forest 12 and Stormwind City 1519 (58530) or Durotar 14 and Orgrimmar 1637
-- (58551), only while Where Kings Walk 13188 / Warchief's Blessing 13189 is complete in the log (start status 2 = COMPLETE;
-- end status 11 = NONE|COMPLETE|INCOMPLETE, the set the end quest must be in, port-traps 3b; TC semantics as here).
-- Legion's racemasks and its -58354 (Chapter V, Acherus phase) guard are kept. All four areas are zones in 7.3.5 AreaTable.
DELETE FROM `spell_area` WHERE `spell` = 58530 AND `area` = 0 AND `quest_start` = 13165 AND `aura_spell` = -58354 AND `racemask` = 2098253 AND `classmask` = 0 AND `gender` = 2 AND `active_event` = 0;
DELETE FROM `spell_area` WHERE `spell` = 58551 AND `area` = 0 AND `quest_start` = 13165 AND `aura_spell` = -58354 AND `racemask` = 946 AND `classmask` = 0 AND `gender` = 2 AND `active_event` = 0;
DELETE FROM `spell_area` WHERE `spell` IN (58530, 58551) AND `area` IN (12, 1519, 14, 1637) AND `quest_start` IN (13188, 13189);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(58530, 12,   13188, 13188, -58354, 2098253, 0, 0, 2, 1, 2, 11),
(58530, 1519, 13188, 13188, -58354, 2098253, 0, 0, 2, 1, 2, 11),
(58551, 14,   13189, 13189, -58354, 946,     0, 0, 2, 1, 2, 11),
(58551, 1637, 13189, 13189, -58354, 946,     0, 0, 2, 1, 2, 11);
