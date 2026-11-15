-- Gilneas: after the Battle for Gilneas City the Forsaken army leaves the city, and the Hunt for Sylvanas stage
-- (Tobias' triggers, the cathedral Forsaken 38616/38618, the plague-cloud bunnies) shows until Vengeance or Survival is taken.
-- Decision R\phasing.md section 7 (scope A), with one change: 70696 ends when 24903 is taken, not when 24902 is rewarded,
-- so Lorna 38611 (0x2C0000), the giver of 24903, stays visible between the two (69486 = 0x80000 starts at 24903 taken).
-- quest_end_status = statuses the end quest must be in for the aura to stay (SpellMgr.cpp:1188): 11 = none|complete|
-- incomplete ("not rewarded"; phasing.md's 43 also lists failed, which 24904 can't be), 1 = none ("not taken").
-- 1. 69485 (0x40000, battle stage) ends when 24904 is rewarded (Legion: never ended).
UPDATE `spell_area` SET `quest_end` = 24904, `quest_end_status` = 11 WHERE `spell` = 69485 AND `area` IN (4714, 4755) AND `quest_start` = 24676;
-- 2. 70696 (0x200000) from 24904 rewarded until 24903 is taken. Legion's -654 non-autocast row stays.
DELETE FROM `spell_area` WHERE `spell` = 70696 AND `area` IN (4714, 4755);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(70696, 4714, 24904, 24903, 0, 0, 0, 0, 2, 1, 64, 1),
(70696, 4755, 24904, 24903, 0, 0, 0, 0, 2, 1, 64, 1);
-- 3. Knee-Deep (24678, inside the 69486 window): the tunnel beneath the city is full of creatures the torch keeps away
--    (Wowhead quest=24678). TDB 4.4.2 puts them in phase 188 = 0x80000; Legion had 0x200000, which is off by then.
UPDATE `creature` SET `phaseMask` = 524288 WHERE `map` = 654 AND `phaseMask` = 2097152 AND `id` IN (37889, 37891, 37892) AND `areaId` IN (4727, 4758, 4790);
-- 4. Gameobject 47126 (195578, Merchant Square) held the phase id 190 typed into phaseMask (0x2|0x4|0x8|0x10|0x20|0x80:
--    the intro stages); TDB 4.4.2 (guid 236684) puts it in phase 187 = 0x40000, the battle stage.
UPDATE `gameobject` SET `phaseMask` = 262144 WHERE `guid` = 47126 AND `id` = 195578;
-- 5. The plague (34+2 Plague Cloud Bunnies 38344, Slime Spigot 38365, bunnies 38389, incl. Knee-Deep's three clouds in 4790)
--    belongs to the Slowing the Inevitable stage: TDB 4.4.2 phase 188 = 0x80000 for all of them. In Legion's 0x200000 they
--    showed during the Hunt for Sylvanas, before she gives the order, and vanished when 24903 was taken.
UPDATE `creature` SET `phaseMask` = 524288 WHERE `map` = 654 AND `phaseMask` = 2097152 AND `id` IN (38344, 38365, 38389);
-- 6. King Genn 38539 and the dying Liam 38614 at Greymane Court: TDB 4.4.2 phase 190 (0x200000) = the Hunt window; Legion had
--    0x80000 only, so the court was empty between the battle and 24903. Both bits now (Genn ends 24903 and gives 24678/24920
--    in 0x80000).
UPDATE `creature` SET `phaseMask` = 2621440 WHERE `guid` IN (148016, 148017) AND `id` IN (38539, 38614);
