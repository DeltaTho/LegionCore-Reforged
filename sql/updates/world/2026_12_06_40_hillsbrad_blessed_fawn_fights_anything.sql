-- Hillsbrad Foothills: a Hill Fawn blessed for A Fighting Chance 28495 fights any creature or player near it, and explodes when it
-- reaches its target instead of waiting for the 20 s mark.
-- Hill Fawn 48187 (faction template 1999, faction 974 "Monster, Prey"), wand 90679, Duskingdawn's Blessing 90685, Fawnplode 90686.
-- Reported in game: a blessed fawn that was fighting a Foothill Stalker 2385 left the stalker and ran to the player.
-- Cause: the wand's id 3 sets faction template 14 ("Monster": FactionGroup 8, EnemyGroup 1 = players, no enemy factions, flags 0).
-- CLOSEST_ENEMY (2026_12_05_97, Creature::SelectNearestTarget -> NearestHostileUnitCheck -> Unit::IsValidAttackTarget) only takes a
-- creature when one of the two is hostile to the other (Unit::_IsValidAttackTarget, "CvC case"). Template 14 is neutral to the
-- Foothill Stalker (2030, faction 973 "Monster, Predator", enemies 974 and 28), to the Hill Stag (2000) and to unblessed fawns (1999),
-- and they to it (FactionTemplateEntry::IsHostileTo, 7.3.5 FactionTemplate DB2): the stalker attacked the fawn only because the fawn
-- was prey (974). After the blessing the only valid target left was a player, so 2026_12_05_97's header ("every attackable unit")
-- was wrong.
-- Fix 1: the Blessing sets template 2191 (faction 1145 "Hates Everything": FactionGroup 8, EnemyGroup 15, flags 0x2000 HOSTILE_BY_
-- DEFAULT). It is hostile to players, stags, stalkers, unblessed fawns, Cave Yetis and Wild Horses (every creature spawned within
-- 40 yd of a fawn), so CLOSEST_ENEMY now returns the nearest of them. Two blessed fawns share the template and stay friendly.
-- Template 2191 is neither friendly to nor hostile-by-reputation for players; they see the fawn as hostile (player EnemyGroup 12).
-- Fix 2 (targets): the fawn keeps the target it picks (its threat list then decides, as for any creature). When it is out of combat
-- while still blessed (its target died or it is back from an evade), it picks the nearest enemy within 40 yd again, every second.
-- Fix 3 (early explosion): once its victim is within 3 yd (WorldObject::IsInRange adds both object sizes, so this is melee contact),
-- the fawn dies, and the on-death row id 5 casts Fawnplode once. The 20 s timed list 4818700 stays as the fallback; its DIE does
-- nothing on a dead fawn (SmartScript SMART_ACTION_DIE checks isDead), and the corpse is gone 0.5 s after death (id 6).
-- Both new rows run in event phase 1, which only the wand's blessing (id 8) or a return home still blessed (id 10) sets, so a fawn
-- that took the 40% Blessing (id 7) in a normal fight neither explodes early nor goes hunting.
-- Fix 4 (Fawnplode targets): Fawnplode is an area spell on TARGET_UNIT_SRC_AREA_ENTRY (7) for both effects (knockback 12 yd and
-- 195-253 physical; 7.3.5 SpellEffect), so the conditions alone pick its victims. 2026_11_16_43 limited it to players, to keep one
-- blast from killing the next fawn (every fawn death casts Fawnplode). Now it hits players and every creature except Hill Fawns:
-- a fawn that explodes on a Foothill Stalker hurts the stalker it ran to, as the quest ("A Fighting Chance": the fawn fights back)
-- and the Wowhead comment intend, and the chain stays impossible.
-- Sourced: "They will put a fight against anything near them, that being other fawns, stags, cougars or yourself. If there's no one
-- to fight, they'll blow up." (Wowhead comment on 28495, 2012). The faction template choice and the 3 yd / 1 s numbers are ours; no
-- TDB (4.4.2 / 12.1.0) has a wand script for 48187, and MoP (986_71) also sets faction 14, so it has the same fault.
-- Legion numbers (SmartScriptMgr.h): event 9 RANGE (min, max, repeatMin, repeatMax), 1 UPDATE_OOC (initMin, initMax, repeatMin,
-- repeatMax); action 2 SET_FACTION, 37 DIE, 49 ATTACK_START; target 1 SELF, 25 CLOSEST_ENEMY (maxDist); event flag 1 NOT_REPEATABLE.
-- Conditions (ConditionMgr.h): source 13 SPELL_IMPLICIT_TARGET (group = effect mask), type 31 OBJECT_ENTRY (TypeID 3 unit / 4 player,
-- entry).
UPDATE `smart_scripts` SET `action_param1`=2191,`comment`='Hill Fawn - On Blessed by the wand - Set Faction 2191 (Hates Everything)'
WHERE `entryorguid`=48187 AND `source_type`=0 AND `id`=3 AND `action_type`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48187 AND `source_type`=0 AND `id` IN (11,12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48187,0,11,0,'',9,1,100,1,0,3,1000,1000,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hill Fawn - Blessed, its victim within 3 yd - Die (Fawnplode)'),
(48187,0,12,0,'',1,1,100,0,1000,1000,1000,1000,0,49,0,0,0,0,0,0,25,40,0,0,0,0,0,0,0,'Hill Fawn - Blessed, out of combat - Attack the nearest enemy within 40 yd');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=90686;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,90686,0,0,31,0,4,0,0,0,0,'','Fawnplode - players'),
(13,3,90686,0,1,31,0,3,0,0,0,0,'','Fawnplode - or creatures'),
(13,3,90686,0,1,31,0,3,48187,0,1,0,'','Fawnplode - but no Hill Fawn (no chain explosions)');
