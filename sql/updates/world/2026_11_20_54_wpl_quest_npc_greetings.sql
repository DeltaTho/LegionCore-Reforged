-- Western Plaguelands, the Bulwark and Chillwind Camp: six NPCs greet with their own words instead of the default text.
-- Before (Legion): High Executor Derrington 10837, Shadow Priestess Vandis 11055, Apothecary Dithers 11057 (the Bulwark), Argent
-- Quartermaster Lightspark 10857, Alexia Ironknife 11609 and Mother Matterly 46269 (Chillwind Camp) had gossip_menu_id 0 although
-- their sniffed menus 3041, 3183, 3223, 3441, 3602 and 12100 (gossip_menu + npc_text; 12100 with its inn and vendor options) are in
-- Legion. Menus 3183, 3223 and 3441 have two texts each and no condition, so the last loaded would be shown: for 3441 that is the
-- sniffed 4194 (TDB VerifiedBuild 45745, kept as is), for 3183/3223 the pre-Cataclysm cauldron texts 4040/3979 (TDB VerifiedBuild 0).
-- Sourced: TDB 12.1.0 / 4.4.2 creature_template gossip_menu_id.
-- Ours: the source-14 conditions of 3183/3223 (neither TDB nor MoP has them), which keep 4040/3979 behind Mission Accomplished!
-- (5237, a pre-Cataclysm quest), so 3939/3978 show. Watch: 46269 has npcflag 129 (no innkeeper bit), so 12100's "Make this inn
-- your home." option may be filtered.
-- Legion rows changed: creature_template gossip_menu_id 0 -> 3041 / 3183 / 3223 / 3441 / 3602 / 12100. No row removed (no source-14
-- condition existed for 3183/3223).
UPDATE `creature_template` SET `gossip_menu_id`=3041 WHERE `entry`=10837;
UPDATE `creature_template` SET `gossip_menu_id`=3183 WHERE `entry`=11055;
UPDATE `creature_template` SET `gossip_menu_id`=3223 WHERE `entry`=11057;
UPDATE `creature_template` SET `gossip_menu_id`=3441 WHERE `entry`=10857;
UPDATE `creature_template` SET `gossip_menu_id`=3602 WHERE `entry`=11609;
UPDATE `creature_template` SET `gossip_menu_id`=12100 WHERE `entry`=46269;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND ((`SourceGroup`=3183 AND `SourceEntry`=4040) OR (`SourceGroup`=3223 AND `SourceEntry`=3979));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,3183,4040,0,0,8,0,5237,0,0,0,0,'','Shadow Priestess Vandis - cauldron greeting once Mission Accomplished! is rewarded'),
(14,3223,3979,0,0,8,0,5237,0,0,0,0,'','Apothecary Dithers - cauldron greeting once Mission Accomplished! is rewarded');
