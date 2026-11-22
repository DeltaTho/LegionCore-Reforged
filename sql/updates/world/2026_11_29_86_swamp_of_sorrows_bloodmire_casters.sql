-- Swamp of Sorrows, the Bloodmire: Stonard Warlocks and Marshtide Mages open their summoning portals once, out of combat, and fight
-- with bolts, curse and blizzard on timers, instead of summoning portals in the middle of a fight and chain-casting their bolts.
-- Legion (read 2026-11-22): 46770 / 46775 have no AIName or ScriptName and run the generic AI on their 7.x lists (46770 9613 Shadow
-- Bolt, 11939 Summon Imp, 11980 Curse of Weakness, 87116 Ritual of Summoning - Summon Portal; 46775 79858 Frostbolt, 79860 Blizzard,
-- 87116): every list spell from the pull at any health, the no-cooldown bolts with cooldown 0 (chain-cast), the portal (87116
-- summons 46771) only in combat. Their template addon aura 87114 (the ritual channel) is kept (scope C's _46 adds Frost Armor to
-- 46775's addon). Neither entry is in scope C's sparring list (_41).
-- Sourced: MoP's final rows for both entries (mop_world, the 007_044 wave-2 rows d9db430a merged into the PR's), the Legion list's
-- spells unchanged; 46775's Frost Armor 79865 recast is MoP's row 3 (out of combat 1 s, then every 30 min = the aura's 7.3.5 duration,
-- DurationIndex 30; cast flag 0x20 AURA_NOT_PRESENT, the same bit in Legion, SmartScript.cpp:671; no power cost): C's _46 puts
-- the aura in the addon, which is applied only at spawn and evade, so without the row it would lapse after 30 min.
-- Enums by name, same numbers in Legion: events UPDATE_IC 0, UPDATE_OOC 1; action CAST 11; targets SELF 1, VICTIM 2,
-- HOSTILE_LAST_AGGRO 4; cast flag COMBAT_MOVE 0x40; event flag NOT_REPEATABLE 0x01. Spells unchanged in 7.3.5 except damage values.
-- Mana: Legion's templates give both entries unit_class 1 (warrior), so they have no mana (creature_classlevelstats basemana 0;
-- Creature::UpdateLevelStats sets a mana bar only for paladins and mages) and every mana spell fails with NO_POWER: Shadow Bolt
-- 9613 (90), Frostbolt 79858 (15), Blizzard 79860 (35) (7.3.5 SpellPower). Today they cast only the free Summon Imp, Curse and
-- portal, and melee. TDB 4.4.2, TDB 12.1.0 and mop_world all give 46770 class 8 (mage) and 46775 class 2 (paladin): set here.
-- Their health and armour now come from that class's column (the warlock a little less health).
-- Ours: the two out-of-combat summons carry a source-22 condition 'no Imp Minion 12922 / Bloodmire Portal Bunny 46771 within 10 yd'
-- (CONDITION_NEAR_CREATURE, negated). SmartAI re-arms NOT_REPEATABLE rows after every evade (SmartScript::OnReset from
-- JustReachedHome) and both summons are permanent guardians (DurationIndex 21), so without it each evade added another imp and
-- portal. The casters stand 12 yd or more apart (no other caster's summon is in reach); on death the guardians go with them
-- (Unit::setDeathState -> RemoveAllControlled) and the respawn summons a new pair.
-- Legion rows overwritten: creature_template.AIName '' -> 'SmartAI' for 46770 / 46775 (no smart_scripts rows existed);
-- creature_template.unit_class 1 -> 8 (46770) and 1 -> 2 (46775). No source-22 condition of either entry existed.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46770,46775) AND `ScriptName`='';
UPDATE `creature_template` SET `unit_class`=8 WHERE `entry`=46770 AND `unit_class`=1;
UPDATE `creature_template` SET `unit_class`=2 WHERE `entry`=46775 AND `unit_class`=1;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (46770,46775);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46770,0,0,0,'',1,0,100,1,3000,5000,0,0,0,11,11939,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonard Warlock - Out of Combat - Cast Summon Imp (No Repeat)'),
(46770,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stonard Warlock - In Combat - Cast Shadow Bolt'),
(46770,0,2,0,'',0,0,100,0,9000,9000,20000,27000,0,11,11980,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stonard Warlock - In Combat - Cast Curse of Weakness'),
(46770,0,3,0,'',1,0,100,1,8000,15000,0,0,0,11,87116,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonard Warlock - Out of Combat - Cast Ritual of Summoning - Summon Portal (No Repeat)'),
(46775,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,79858,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marshtide Mage - In Combat - Cast Frostbolt'),
(46775,0,1,0,'',0,0,100,0,8000,8000,19000,25000,0,11,79860,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Marshtide Mage - In Combat - Cast Blizzard'),
(46775,0,2,0,'',1,0,100,1,8000,15000,0,0,0,11,87116,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marshtide Mage - Out of Combat - Cast Ritual of Summoning - Summon Portal (No Repeat)'),
(46775,0,3,0,'',1,0,100,0,1000,1000,1800000,1800000,0,11,79865,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marshtide Mage - Out of Combat - Cast Frost Armor (aura not present)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceId`=0 AND ((`SourceEntry`=46770 AND `SourceGroup` IN (1,4)) OR (`SourceEntry`=46775 AND `SourceGroup`=3));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,46770,0,0,29,0,12922,10,0,1,0,'','Stonard Warlock - Summon Imp only while no Imp is within 10 yd'),
(22,4,46770,0,0,29,0,46771,10,0,1,0,'','Stonard Warlock - Summon Portal only while no Bloodmire Portal Bunny is within 10 yd'),
(22,3,46775,0,0,29,0,46771,10,0,1,0,'','Marshtide Mage - Summon Portal only while no Bloodmire Portal Bunny is within 10 yd');
