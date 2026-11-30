-- Mulgore (215, 6452): the 2 SmartAI templates left dormant after 2026_12_20_90 (internal notes zone-215-6452.md;
-- report: internal notes ported-zones-kalimdor.md). AIName '' and no ScriptName, so their rows never run.
--
-- ENABLE:
--   34886 Kalimdor Eagle: one entry row = TDB 12.1 = MoP: victim within 0-5 yd, every 11-15 s, Swoop 55079 (7.3.5 as
--         named). Entry row, so it also runs on the eagle's 119 Stonetalon Mountains (406) spawns besides Mulgore's 2;
--         AggressorAI already cast Swoop there from creature_template_spell, now on TDB's timing.
-- LEAVE (not changed here):
--   23837 ELM General Purpose Bunny: a generic trigger with 603 spawns in 23 zones. Its 2 entry rows (Just Summoned: cast
--         Ritual Bunny Channel 52388, link Set Data 0 1 on Prophet of Quetz'lun 28671 in 30 yd) are Zul'Drak's, gated by
--         Legion's condition 22/1/23837 to area 4325 Quetz'lun's Altar; Mulgore's one spawn is a static Darkmoon Faire
--         bunny (event 75) where Just Summoned never fires. The decision belongs to the Zul'Drak port: no Legion source
--         summons a 23837 in area 4325 today (Har'koa 28401's five are in 4322/4323). Rows match TDB 12.1 / MoP.
-- Guarded (AIName '' AND ScriptName ''). Replay safe.

UPDATE `creature_template` SET `AIName` = 'SmartAI'
WHERE `entry` = 34886
  AND `AIName` = '' AND `ScriptName` = '';
