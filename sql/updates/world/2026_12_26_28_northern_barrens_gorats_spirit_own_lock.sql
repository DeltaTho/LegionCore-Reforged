-- Northern Barrens / Ashenvale border: Gorat's Vengeance (13621) - the Imbued Blood of Gorat is refused only while the
-- player's own spirit of Gorat is near, not another player's.
-- Legion before: condition 17/0/62772 (NEAR_CREATURE 33304 within 100 yd, negated) found every spirit, including the personal
-- spirit of another player (SummonProperties 719) that the second player can't see; his cast failed until it was gone
-- (walk W1, Minor).
-- Now: spell_nb_summon_gorats_spirit (zone_northern_barrens_s3.cpp) refuses 62772 while a 33304 summoned by the caster is
-- alive within 100 yd ("You already control a summoned creature").
-- Removed / overwritten Legion rows (reason):
--   conditions 17/0/62772/0 (CONDITION_NEAR_CREATURE 33304 100, negated): replaced by the per-summoner check of the script.
-- Kept: the focus 1598, the item, spell_target_position 62772 and the spirit's rows.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=62772 AND `SourceId`=0
AND `ElseGroup`=0 AND `ConditionTypeOrReference`=29 AND `ConditionTarget`=0 AND `ConditionValue1`=33304;

DELETE FROM `spell_script_names` WHERE `spell_id`=62772 AND `ScriptName`='spell_nb_summon_gorats_spirit';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(62772,'spell_nb_summon_gorats_spirit');
