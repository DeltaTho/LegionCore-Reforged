-- Western Plaguelands, Zen'Kiki, the Druid (26953), A Different Approach (26954), Zen'Kiki and the Cultists (26955): Zen'Kiki stays
-- with the player while the quest is in progress (also after a login, a death or a trip out of the zone), leaves when it is done
-- or abandoned, keeps up with a mounted player and no longer pulls every pack he walks past.
--  * Legion before: Adrine Towhide's SmartAI casts Escorting Zen'Kiki on accept (83456 = Zen'Kiki 44269 for 26953 and 26954, 83819
--    = Zen'Kiki 44904 for 26955; kept). Nothing else: the aura was saved at logout and its guardian was not, so after a login, a death
--    (Unit::setDeathState -> RemoveAllControlled) or a battleground the player had no Zen'Kiki and no way to get him back, and 26953's
--    credit (wildlife SmartAI condition: near 44269), 26954's hawk pull and 26955's cages all need him. Nothing dismissed him either:
--    after 26955 two or three Zen'Kikis followed the player until logout, a slot-6 summon never evicting the older one
--    (TempSummon::InitStats, TemporarySummon.cpp ~264-285).
--  * Now (ours, as MoP): spell_area keeps the quest's Escorting Zen'Kiki on the player in zone 28 while the quest is incomplete
--    (quest_start_status 8). An aura with spell_area rows is not saved (Aura::CanBeSaved) and is cast again at login
--    (UpdateZone) and after a death (a ghost at a zone graveyard gets the aura without Zen'Kiki), on zone entry and on every status change of the quest (SetQuestUpdate); it is removed on completion, abandon and
--    leaving the zone. spell_wpl_escorting_zenkiki dismisses the spell's Zen'Kiki with the aura (not on death) and brings a living one
--    left 60 yd behind to the player every 5 s, or, when he is dead or gone (left behind on a flight), casts the spell again for an
--    out-of-combat player on the ground; no Zen'Kiki is summoned for a ghost or a player on a taxi (the periodic brings him once
--    the player is alive and landed); spell_wpl_escorting_zenkiki_summon dismisses the player's older Zen'Kiki of that
--    entry before the summon, so the accept cast and the spell_area cast make one Zen'Kiki. npc_wpl_zenkiki_escort (C++, derives from
--    SmartAI so both templates' SmartAI rows keep running) makes him defensive: he joins his master's fights, starts none, and
--    follows a mounted master.
-- Ported-From: MoP 5.4.8 e4646886 (Scripts/WesternPlaguelands: Dismiss Zen'Kiki with his escort aura and let players ask him back)
-- Ported-From: MoP 5.4.8 45227c46 (Scripts/WesternPlaguelands: Keep Zen'Kiki with a mounted player)
DELETE FROM `spell_area` WHERE `spell` IN (83456, 83819) AND `area` = 28 AND `quest_start` IN (26953, 26954, 26955);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(83456, 28, 26953, 0, 0, 0, 0, 0, 2, 1, 8, 0),
(83456, 28, 26954, 0, 0, 0, 0, 0, 2, 1, 8, 0),
(83819, 28, 26955, 0, 0, 0, 0, 0, 2, 1, 8, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (83456, 83819) AND `ScriptName` IN ('spell_wpl_escorting_zenkiki', 'spell_wpl_escorting_zenkiki_summon');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(83456, 'spell_wpl_escorting_zenkiki'),
(83819, 'spell_wpl_escorting_zenkiki'),
(83456, 'spell_wpl_escorting_zenkiki_summon'),
(83819, 'spell_wpl_escorting_zenkiki_summon');

UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_zenkiki_escort' WHERE `entry` IN (44269, 44904);

-- Adrine Towhide's accept casts (Legion's rows 0, 3, 4) only when the player doesn't have the aura yet: on accept spell_area has
-- already cast it (Player::AddQuest -> SetQuestUpdate) and INVOKER_CAST runs 200 ms later, which made a second Zen'Kiki (two
-- greetings, two Mark of the Wild). Cast flag 0x20 SMARTCAST_AURA_NOT_PRESENT; row 0's link to row 1 (83485) is unchanged.
UPDATE `smart_scripts` SET `action_param2` = 32 WHERE `entryorguid` = 44456 AND `source_type` = 0 AND `id` IN (0, 3, 4) AND `action_type` = 85 AND `action_param1` IN (83456, 83819);
