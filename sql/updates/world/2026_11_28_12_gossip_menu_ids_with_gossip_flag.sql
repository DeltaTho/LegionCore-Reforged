-- Realm-wide: NPCs whose retail record has the gossip flag answer with their recorded menu (26 creatures).
--  * Same fault, source and tests as 2026_11_28_10 (TDB 12.1.0 and 4.4.2 name the same menu; rows and text exist in Legion),
--    and both TDBs carry UNIT_NPC_FLAG_GOSSIP on the creature while Legion does not, so the client never asks for the menu
--    (a vendor opens its window directly, a quest giver its quest list). Only NPCs that are already interactable.
--  * Overwrites creature_template.gossip_menu_id 0 -> menu and npcflag -> npcflag|1 (old -> new on each line); no spawn of
--    these creatures has its own creature.npcflag, so the template flag applies. Guarded on gossip_menu_id=0, replay-safe.
UPDATE `creature_template` SET `gossip_menu_id`=8723, `npcflag`=`npcflag`|1 WHERE `entry`=22264 AND `gossip_menu_id`=0; -- Ogri'la Steelshaper (npc_text 11008,11012,11014,11016,11017; npcflag 128 -> 129)
UPDATE `creature_template` SET `gossip_menu_id`=8717, `npcflag`=`npcflag`|1 WHERE `entry`=22266 AND `gossip_menu_id`=0; -- Ogri'la Grubgiver (npc_text 10972,10973,10974,10975,10976; npcflag 128 -> 129)
UPDATE `creature_template` SET `gossip_menu_id`=8716, `npcflag`=`npcflag`|1 WHERE `entry`=22270 AND `gossip_menu_id`=0; -- Ogri'la Merchant (npc_text 10965,10966,10967,10968,10969; npcflag 128 -> 129)
UPDATE `creature_template` SET `gossip_menu_id`=8722, `npcflag`=`npcflag`|1 WHERE `entry`=22271 AND `gossip_menu_id`=0; -- Ogri'la Trader (npc_text 10993,10996,10998,10999,11000; npcflag 128 -> 129)
UPDATE `creature_template` SET `gossip_menu_id`=8721, `npcflag`=`npcflag`|1 WHERE `entry`=23110 AND `gossip_menu_id`=0; -- Ogri'la Keg King (npc_text 10983,10984,10985,10986,10987; npcflag 128 -> 129)
UPDATE `creature_template` SET `gossip_menu_id`=8724, `npcflag`=`npcflag`|1 WHERE `entry`=23112 AND `gossip_menu_id`=0; -- Mingo (npc_text 11022,11023,11024,11025,11026; npcflag 128 -> 129)
UPDATE `creature_template` SET `gossip_menu_id`=8681, `npcflag`=`npcflag`|1 WHERE `entry`=23233 AND `gossip_menu_id`=0; -- Chu'a'lor (npc_text 10926,10927,11007,11009,11010,11011; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=8679, `npcflag`=`npcflag`|1 WHERE `entry`=23253 AND `gossip_menu_id`=0; -- Kronk (npc_text 10919,10920,11027,11028; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=8678, `npcflag`=`npcflag`|1 WHERE `entry`=23316 AND `gossip_menu_id`=0; -- Torkus (npc_text 10916,10917,10918,11013,11015,11018; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=9774, `npcflag`=`npcflag`|1 WHERE `entry`=29146 AND `gossip_menu_id`=0; -- Vekgar (npc_text 13451; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=11192, `npcflag`=`npcflag`|1 WHERE `entry`=39271 AND `gossip_menu_id`=0; -- High Tinker Mekkatorque (npc_text 15581; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=11341, `npcflag`=`npcflag`|1 WHERE `entry`=40184 AND `gossip_menu_id`=0; -- Vanira (npc_text 15796; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=11391, `npcflag`=`npcflag`|1 WHERE `entry`=40391 AND `gossip_menu_id`=0; -- Vol'jin (npc_text 15865; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=12370, `npcflag`=`npcflag`|1 WHERE `entry`=40851 AND `gossip_menu_id`=0; -- Swift Seahorse (npc_text 17374; npcflag 8192 -> 8193)
UPDATE `creature_template` SET `gossip_menu_id`=11779, `npcflag`=`npcflag`|1 WHERE `entry`=42497 AND `gossip_menu_id`=0; -- Mama Celeste (npc_text 16511; npcflag 130 -> 131)
UPDATE `creature_template` SET `gossip_menu_id`=12003, `npcflag`=`npcflag`|1 WHERE `entry`=45300 AND `gossip_menu_id`=0; -- Caretaker Nuunwa (npc_text 16825; npcflag 65536 -> 65537)
UPDATE `creature_template` SET `gossip_menu_id`=12591, `npcflag`=`npcflag`|1 WHERE `entry`=49410 AND `gossip_menu_id`=0; -- Aaron "Sandy Toes" Williamson (npc_text 17710; npcflag 2176 -> 2177)
UPDATE `creature_template` SET `gossip_menu_id`=12419, `npcflag`=`npcflag`|1 WHERE `entry`=52015 AND `gossip_menu_id`=0; -- Captain Jake Sones (npc_text 17461; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=13023, `npcflag`=`npcflag`|1 WHERE `entry`=54636 AND `gossip_menu_id`=0; -- Caza'rez (npc_text 18294; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=13027, `npcflag`=`npcflag`|1 WHERE `entry`=54674 AND `gossip_menu_id`=0; -- T'shu (npc_text 18299; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=13042, `npcflag`=`npcflag`|1 WHERE `entry`=54848 AND `gossip_menu_id`=0; -- Watcher Jhang (npc_text 18316; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=13043, `npcflag`=`npcflag`|1 WHERE `entry`=54849 AND `gossip_menu_id`=0; -- Naturalist Bite (npc_text 18318; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=9994, `npcflag`=`npcflag`|1 WHERE `entry`=55737 AND `gossip_menu_id`=0; -- Chronicler Bah'Kini (npc_text 13850; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=9993, `npcflag`=`npcflag`|1 WHERE `entry`=55738 AND `gossip_menu_id`=0; -- Tol'mar (npc_text 13848; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=13191, `npcflag`=`npcflag`|1 WHERE `entry`=55835 AND `gossip_menu_id`=0; -- Kaldir Ironbane (npc_text 18593; npcflag 2 -> 3)
UPDATE `creature_template` SET `gossip_menu_id`=13207, `npcflag`=`npcflag`|1 WHERE `entry`=56027 AND `gossip_menu_id`=0; -- Stormherald Eljrrin (npc_text 18613; npcflag 2 -> 3)
