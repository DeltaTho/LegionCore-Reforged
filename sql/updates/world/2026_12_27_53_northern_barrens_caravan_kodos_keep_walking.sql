-- Northern Barrens: the lead caravan kodos keep walking while their rider fights (13949, 13975, 29109, 29111).
-- Legion before: SmartAI holds an escort's next waypoint while the creature is in combat and, on the evade, walks it back to
-- where the fight began. A ridden kodo entered combat whenever a raider struck it and whenever its rider attacked (combat is
-- passed on to the player's charmed vehicle), so it halted, turned back, and the pack kodo and carts fell out of line.
-- Now: npc_nb_caravan_kodo (zone_northern_barrens_s5.cpp), a SmartAI that drops the kodo's own combat, attack and evade while
-- a player rides it; the entries' smart_scripts rows are unchanged and keep running (AIName stays SmartAI).
-- Legion rows overwritten: creature_template.ScriptName of 34430, 34577, 52209, 52314 (all '' before).
UPDATE `creature_template` SET `ScriptName`='npc_nb_caravan_kodo' WHERE `entry` IN (34430,34577,52209,52314);
