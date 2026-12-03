-- Keep Revive Pet on the action bar until the hunter learns Mend Pet.
DELETE FROM `spell_script_names`
WHERE (`spell_id`, `ScriptName`) IN ((136, 'spell_hun_mend_pet'), (157863, 'spell_hun_mend_pet_override'));

INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(136, 'spell_hun_mend_pet'),
(157863, 'spell_hun_mend_pet_override');
