-- Azshara: Ice Cold (14261). The Cryomatic 16 freezes a Sable Drake, which drops out of the sky and shatters when the
-- freeze runs out: a kill by the player, with loot, experience and the quest credit (three spell scripts, zone_azshara.cpp).
-- Legion today (UWOW's rows): the drake is frozen and stunned in the air the moment the 3 s beam starts (SPELLHIT 69230 ->
-- auras 69202 and 163091 Permanent Stun), kills itself 7 s later and the last invoker gets a bare kill credit: no fall,
-- no Frost Explosion, no loot or experience. The scripts replace rows 1-3 and the list; row 0 (Fireball) stays, and so do
-- Legion's conditions (17, 69230) and (17, 69202) "target must be a Sable Drake".
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 36640 AND `source_type` = 0 AND `id` IN (1, 2, 3)) OR (`entryorguid` = 3664000 AND `source_type` = 9);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (69230, 69202, 69252);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(69230, 'spell_azshara_cryomatic_freeze_lens'),
(69202, 'spell_azshara_cryomatic_frozen'),
(69252, 'spell_azshara_cryomatic_frost_explosion');
