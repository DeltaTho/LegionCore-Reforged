-- Hillsbrad Foothills, Durnholde Keep: Infernus's Rush of Flame (Infernus, 28646) leaves a trail of fire patches along his charge.
-- Legion before this file: 75025's second effect (a script effect naming the fire patch 75024) had no handler, so he only charged.
-- spell_durnholde_rush_of_flame lays the patches for Infernus only; the other fire elementals casting 75025 (32999, 40767, 46991,
-- 48352 and others) keep their current behaviour. Insert-only.
DELETE FROM `spell_script_names` WHERE `spell_id`=75025 AND `ScriptName`='spell_durnholde_rush_of_flame';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (75025,'spell_durnholde_rush_of_flame');
