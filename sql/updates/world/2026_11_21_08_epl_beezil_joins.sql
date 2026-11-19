-- Eastern Plaguelands, Fiona's Caravan: Beezil Linkspanner joins the caravan when asked. DATA HALF of npc_epl_beezil
-- (zone_eastern_plaguelands_caravan.cpp): his option 12081/0 and greetings are 2026_11_21_02; the script sets his tracking
-- quest 27563 and his Full Caravan criterion. Beezil had no AIName or ScriptName in Legion (his template stays otherwise).
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_beezil' WHERE `entry`=46022;
