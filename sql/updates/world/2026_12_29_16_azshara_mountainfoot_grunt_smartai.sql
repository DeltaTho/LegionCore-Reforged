-- Azshara, Mountainfoot Strip Mine: the Mountainfoot Grunt 36936 runs its SmartAI rows (dormant SmartAI, zone 16).
-- Dossier A2-mountainfoot-and-kalec-crossing, section 5 (dormant-smartai.md).
-- The template has two entry rows and an empty AIName, so they never ran: 36936/0 "at 30 % health cast 8599 Enrage"
-- linked to 36936/1 "say line 0" ("%s becomes enraged!", creature_text 36936/0/0, broadcast text 10677). Both TDBs
-- have the same two rows and AIName SmartAI. 8599 exists in 7.3.5 (damage and haste aura on self).
-- Idempotent: absolute UPDATE.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36936;
