-- Hillsbrad Foothills, Glorious Harvest (28114) / Past Their Prime (28115): the Infested Bear 47204 and its Creeper Eggs 47203.
--
-- The bear fights back: with a vehicle (1251) and no AIName or ScriptName it got VehicleAI (CreatureAISelector.cpp), which never
-- attacks. npc_hillsbrad_infested_bear (zone_hillsbrad_azurelode.cpp) fights, casts Sundering Swipe as the retail sniff's SmartAI
-- does, and gives each egg its seat's facing from the retail sniff, so the eggs fan out upright instead of leaning toward the
-- bear's head (where the bear's model covered them and the cursor found the bear).
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_hillsbrad_infested_bear' WHERE `entry`=47204;

-- The eggs board with Creeper Egg 87978 (the eggs' own ride spell: retail sniff, Creeper Egg template addon) instead of Ride
-- Vehicle Hardcoded 46598. 87978 is SPELL_ATTR3_DEATH_PERSISTENT (7.3.5 SpellMisc), so the eggs stay on a dead bear and can
-- still be harvested from its corpse; with 46598 the death took the ride aura away and the eggs (vehicle accessories) died with
-- the bear (Unit::_ExitVehicle). They go with the corpse (accessories are unsummoned when the vehicle is removed).
-- Friendly clickers only, as before (2026_11_16_01): a player cannot ride the bear.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=47204;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`, `add_npc_flag`) VALUES
(47204, 87978, 1, 1, 1);
