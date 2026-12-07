-- The Lost Isles, Gallywix Labor Mine (25109 / 25110): no camera marker bobs at the mine Assistant Greely's feet.
-- 2026_12_23_40 hid her per player with 68231 "Capturing The Unknown: Bunny 1 Invis & State Visual": invisibility type 5,
-- but the spell is the marker of the Capturing the Unknown photo bunnies (37872) and also carries SpellVisual 14943 (kit
-- 13796, model attach 5785, effect name 7371: the camera model, FileDataID 399561), so she showed that marker.
-- 27614 "Dungeon Set 2.0 Ghosts" is the same aura (APPLY_AURA MOD_INVISIBILITY, misc 5, on self, infinite) with no
-- SpellXSpellVisual row (7.3.5 DB2); 73568 "See Quest Dungeon Set 2.0 Invisibility" (spell_area 4923 / 4924, 25109 taken
-- until 25110 rewarded) detects type 5 as before. 73617 Intimidated (TDB 12.1) and the template addon's bytes1 65536 /
-- bytes2 1 stay (a guid row replaces the template addon whole).
DELETE FROM `creature_addon` WHERE `guid` = 242591;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(242591,0,0,65536,1,0,'27614 73617');
