-- Silverpine Forest, the Battlefront: Lord Godfrey, Lord Walden and Baron Ashbury go with the player from Taking the Battlefront until
-- On Her Majesty's Secret Service is turned in.
-- Sylvanas sends the player "into the field with him and his men" (Taking the Battlefront, 27542, reward text) and the three hand out
-- their Pyrewood quests at the Forsaken Front ("Pyrewood Village is located southwest of the Forsaken Front. Lead us there", 27550;
-- "Pyrewood is directly southwest of the Forsaken Front", 27547). In Legion they stood in Pyrewood instead (static spawns 254635,
-- 4587900, 458800), visible to everyone from the start, also before Rise, Godfrey raises them; accepting Pyrewood's Fall made the
-- player cast their three summon spells (Godfrey's SmartAI rows 0-2), giving a second trio that was summoned again at every accept
-- and never left; and Godfrey's row 3 despawned the static Godfrey 30 ms later for every player around, for his 80 s respawn.
-- Battlefront Summon Master Aura (85516, area group 130/4706 in 7.3.5) now comes in Silverpine Forest once Taking the Battlefront is
-- rewarded and goes when On Her Majesty's Secret Service is (Player::SetQuestUpdate re-checks spell_area at every quest status change,
-- so no periodic check is needed in Legion); its script (spell_silverpine_battlefront_summon_master_aura) summons the player's own trio
-- (85517-85519, guardians of SummonProperties 3045) whenever one is missing or far behind, and dismisses them with the aura.
-- Characters who reached On Her Majesty's Secret Service under Legion's old chain (it then needed only Sowing Discord) can still
-- hold Of No Consequence, Lessons in Fear or 7th Legion Battle Plans, ended only by Ashbury or Walden, whose static spawns go:
-- three more rows give those characters the trio while such a quest is in the log (ours; new characters cannot reach that state,
-- as the chain now has them handed in before On Her Majesty's Secret Service). The script keeps the trio when SetQuestUpdate drops
-- the aura although another row still gives it. I Never Forget a Face and From the Belly of the Beast need no companion: both are
-- AUTOCOMPLETE (handed in from the quest log).
-- Removed Legion rows: smart_scripts 45878 ids 0-3 (above; id 4, Fireball on aggro, stays) and the three static spawns (no addon,
-- formation, pool, event or guid SmartAI rows): with the aura they would double the companions and offer the same quests twice.
DELETE FROM `spell_area` WHERE `spell` = 85516 AND `area` = 130;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(85516, 130, 27542, 27594, 0, 0, 0, 0, 2, 1, 64, 11),
(85516, 130, 27547, 27594, 0, 0, 0, 0, 2, 1, 10, 64),
(85516, 130, 27548, 27594, 0, 0, 0, 0, 2, 1, 10, 64),
(85516, 130, 27577, 27594, 0, 0, 0, 0, 2, 1, 10, 64);

DELETE FROM `spell_script_names` WHERE `spell_id` = 85516;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(85516, 'spell_silverpine_battlefront_summon_master_aura');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 45878 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);

DELETE FROM `creature` WHERE (`guid`, `id`) IN ((254635, 45878), (4587900, 45879), (458800, 45880));
