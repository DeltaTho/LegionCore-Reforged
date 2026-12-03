-- Kezan: Life of the Party (14113/14153) - the party bar's Fireworks shoots a blue, green or red firework over the player.
--
-- Legion: 66912 "Fireworks" effect 1 is a SCRIPT_EFFECT on the caster with no spell script, so the action credits the guest but
-- shows no firework.
-- Sourced: 66917 / 66918 / 66919 (self-target dummies with the blue / green / red firework visual, 7.3.5 DB2); the ability text
-- (wiki). Ours: one of the three at random (as MoP's base script spell_kezan_fireworks, from AshamaneCore). Idempotent.
DELETE FROM `spell_script_names` WHERE `spell_id`=66912 AND `ScriptName`='spell_kezan_fireworks';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (66912,'spell_kezan_fireworks');
