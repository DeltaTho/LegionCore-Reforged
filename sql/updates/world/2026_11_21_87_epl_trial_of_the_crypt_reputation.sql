-- Eastern Plaguelands, Argent Call: The Trial of the Crypt 27464: its reward spell 81778 "Trial of the Crypt: Set Argent Dawn
-- Faction To Min Revered" (quest_template.RewardSpell, cast by the player on himself at the turn-in, Player::RewardQuest) was a
-- bare dummy with no script, so the Argent Dawn standing did not change.
--  * Sourced: comments 2010-11-24 and 2010-11-27 with their replies, 2012-03-08 and 2013-06-02 (Revered 0/21000, nothing if
--    already there, never lowered); 2011-03-18, 2011-05-13, 2012-03-10 (22880, 24960 with reputation bonuses).
--  * Ours: the difference up to 21000 is added as a quest reputation gain (Player::CalculateReputationGain with the quest), so the
--    reputation-gain auras apply as the comments show.
-- Goes with spell_epl_trial_of_the_crypt_reputation in zone_eastern_plaguelands_chapel.cpp.
-- Ported-from: MoP 5.4.8 725e25fb.
DELETE FROM `spell_script_names` WHERE `spell_id`=81778 AND `ScriptName`='spell_epl_trial_of_the_crypt_reputation';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (81778,'spell_epl_trial_of_the_crypt_reputation');
