-- Gilneas: Two By Sea (14382) - the catapult's Launch 68659 throws only its own rider. Legion's spell_gen_launch (bound in
-- 2026_11_14_88) throws every player its effect 0 area hits at the aimed spot, a bystander included; the Gilneas copy
-- spell_gilneas_catapult_launch (gilneas_duskhaven.cpp) does the same throw for the seated player only.
DELETE FROM `spell_script_names` WHERE `spell_id` = 68659 AND `ScriptName` IN ('spell_gen_launch', 'spell_gilneas_catapult_launch');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (68659, 'spell_gilneas_catapult_launch');
