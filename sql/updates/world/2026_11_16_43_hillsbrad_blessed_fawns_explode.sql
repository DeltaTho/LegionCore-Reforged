-- Hillsbrad Foothills: a Hill Fawn blessed for A Fighting Chance explodes 20 seconds later or when it dies, once.
-- A Fighting Chance 28495, Hill Fawn 48187. Legion's own rows stay (bless -> credit, faction 14, attack the nearest Hill Stag; the
-- wand cannot hit a fawn that already has the Blessing). Fixed: id 1 called timed list 4845400, which does not exist; the fawn's
-- list is 4818700 (Fawnplode 20 s after the blessing). The explosion is now the fawn's death, and every death explodes.
-- Sourced: Fawnplode on death and the 40% Blessing (TDB 4.4.2 / 12.1.0 SmartAI for 48187, as MoP's 986_71 id 12/13); that blessed
-- fawns explode (Wowhead comments on 28495). Ours: dying at the 20 s mark (4818700 id 0 changed from "cast Fawnplode" to "die", so
-- the on-death row casts it once), and removing the corpse 0.5 s later.
-- An evade strips every aura (CreatureAI::_EnterEvadeMode), the Blessing too, and the wand's condition would then let the same fawn
-- be blessed and credited again: a blessed fawn that leaves its fight takes the Blessing back at once and still dies at the 20 s mark
-- (the timed list runs on through an evade) (ours; MoP exploded it on evade). The
-- phase marks the wand's blessing (not the 40% one); Legion's SmartAI resets the phase only on respawn (SmartScript::OnReset).
UPDATE `smart_scripts` SET `action_param1`=4818700 WHERE `entryorguid`=48187 AND `source_type`=0 AND `id`=1 AND `action_type`=80;
UPDATE `smart_scripts` SET `action_type`=37,`action_param1`=0,`comment`='Hill Fawn - 20 s after the blessing - Die (Fawnplode)' WHERE `entryorguid`=4818700 AND `source_type`=9 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48187 AND `source_type`=0 AND `id` IN (5,6,7,8,9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48187,0,5,6,'',6,0,100,0,0,0,0,0,0,11,90686,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hill Fawn - On Death - Cast Fawnplode'),
(48187,0,6,0,'',61,0,100,0,0,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hill Fawn - Linked - Despawn the corpse after 0.5 s'),
(48187,0,7,0,'',2,0,100,1,0,40,0,0,0,11,90685,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hill Fawn - At 40% HP - Cast Duskingdawn''s Blessing'),
(48187,0,8,0,'',8,0,100,1,90679,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hill Fawn - On Blessed by the wand - Set Event Phase 1'),
(48187,0,9,0,'',7,1,100,0,0,0,0,0,0,11,90685,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hill Fawn - On Evade while blessed - Cast Duskingdawn''s Blessing again');
-- Fawnplode (area entry, 12 yd, no condition in any source) would hit the fawn field around it, and with every death exploding one
-- blast could set off the next. Players only (ours, as MoP 6d7f0b67; "It killed my horde ironman toon" is the one victim on record).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=90686;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,90686,0,0,31,0,4,0,0,0,0,'','Fawnplode - players only');
