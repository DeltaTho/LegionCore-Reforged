-- Durotar: five stacks of Felblood 80174 (from any Burning Blade) turn a player or his pet into a demon: the stacks go and Fel-Infused
-- 77647 takes them (Metamorphosis transform, 5 % health every 3 s, +25 % critical strike, 60 s); no new Felblood reaches a demon.
-- Needs the C++ spell scripts spell_durotar_felblood_aura and spell_durotar_felblood in zone_durotar_events.cpp (same commit).
-- Sourced: Wowhead 25232 2010-11-24 [+15], 2010-11-25 [+6], 2011-07-10 [+5] (and replies on pets); wiki Notes ("along with immunity
-- to Felblood"); DB2 77647 (7.3.5: same effects). No Legion row casts 77647 or scripts 80174. Ours (MoP): where the check runs (each
-- new stack and Felblood's 3 s periodic dummy), stacks summed over casters. Ported-from MoP b3c92da3.
DELETE FROM `spell_script_names` WHERE `spell_id` = 80174 AND `ScriptName` IN ('spell_durotar_felblood_aura', 'spell_durotar_felblood');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(80174, 'spell_durotar_felblood_aura'),
(80174, 'spell_durotar_felblood');
