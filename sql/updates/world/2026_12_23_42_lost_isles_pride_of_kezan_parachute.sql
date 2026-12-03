-- The Lost Isles (25066 The Pride of Kezan): leaving the plane (39074) in the air opens a parachute instead of a fall.
-- 73427 is the ride's control-vehicle aura (effect 1 on the player, effects 0/2 on the plane); when it goes, its caster
-- (the player) casts 73429 Parachute, whose effects target the caster, so it lands on the player either way.
-- 73429 ends on landing (7.3.5 AuraInterruptFlags 0x02000000, removed in Player::HandleFall).
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = -73427 AND `spell_effect` = 73429;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(-73427,73429,0,'Pride of Kezan - control aura removed - Parachute');
