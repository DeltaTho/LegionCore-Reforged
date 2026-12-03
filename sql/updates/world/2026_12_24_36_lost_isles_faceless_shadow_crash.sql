-- The Lost Isles, 24868 Surrender or Else!: the Faceless of the Deep's Shadow Crash impact (75902, triggered by its
-- 75903) hits for 17-23 (user ruling R15, 2026-12-03) instead of 133-161 x the level factor (about 49-60 at level 10).
-- Legion today: no spell_script_names row for 75902 or 75903. The C++ spell_li_soe_shadow_crash (lost_isles.cpp) sets
-- the hit only when the caster is entry 38448; other casters keep the spell's own value. Ours: the 17-23 band.
DELETE FROM `spell_script_names` WHERE `spell_id` = 75902 AND `ScriptName` = 'spell_li_soe_shadow_crash';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(75902, 'spell_li_soe_shadow_crash');
