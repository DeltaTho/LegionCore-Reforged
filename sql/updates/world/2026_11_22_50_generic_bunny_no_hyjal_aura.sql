-- World: the Generic Bunny - PRK (Large AOI) 44775 no longer spreads Mount Hyjal's "Protecting Thisalee" aura on everyone within
-- 27 yd outside Hyjal's Firelands-dailies content (Eastern Plaguelands: 127383 at the Mereldar cauldron, 127785 at Tyr's Hand).
-- Legion: creature_template_addon 44775 auras '98613'. 98613 (7.3.5 DB2, "Protecting Thisalee from marauding fire elementals") is
-- an area aura on friends, radius 27, two dummy effects. No spell_script_names, spell_linked_spell, spell_area, condition, SmartAI or
-- C++ names 98613. 22 of the 46 spawns of 44775 stand at Thisalee Crow 52907 in Mount Hyjal (zone 616: Nordune Ridge 5781 x21,
-- phases 430 / 433, and 1800078 beside her at 4617 -1967, phase 431; UWOW's Firelands-dailies layer), where the aura plausibly
-- belongs; the template aura stays for them.
-- Ours: the other spawns get a creature_addon row of their own with the template addon's other fields (bytes1 50331648, bytes2
-- 1; a guid addon replaces the template addon whole) and no aura. Judged per zone: Eastern Plaguelands 139 x2, 618 x4, 5785 x2,
-- 5805 x10, 5842 x1, 6138 x1, 6720 x3 (other zones' generic casters, no Thisalee there): aura off; the Molten Front 5733 x2
-- (Firelands dailies, Thisalee's content) is left as Legion has it.
-- Sourced: both TDBs (4.4.2, 12.1.0) give 44775 no template aura.
-- Legion rows: none removed or overwritten (none of these spawns has a creature_addon row today); new creature_addon rows for the
-- 23 spawns.
DELETE FROM `creature_addon` WHERE `guid` IN (127383,127785,105675,105699,105700,105701,229352,229418,204875,205132,205249,206551,206648,207192,207200,207291,207529,366231,209927,237535,348968,349012,349024);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(127383,0,0,50331648,1,0,''),
(127785,0,0,50331648,1,0,''),
(105675,0,0,50331648,1,0,''),
(105699,0,0,50331648,1,0,''),
(105700,0,0,50331648,1,0,''),
(105701,0,0,50331648,1,0,''),
(229352,0,0,50331648,1,0,''),
(229418,0,0,50331648,1,0,''),
(204875,0,0,50331648,1,0,''),
(205132,0,0,50331648,1,0,''),
(205249,0,0,50331648,1,0,''),
(206551,0,0,50331648,1,0,''),
(206648,0,0,50331648,1,0,''),
(207192,0,0,50331648,1,0,''),
(207200,0,0,50331648,1,0,''),
(207291,0,0,50331648,1,0,''),
(207529,0,0,50331648,1,0,''),
(366231,0,0,50331648,1,0,''),
(209927,0,0,50331648,1,0,''),
(237535,0,0,50331648,1,0,''),
(348968,0,0,50331648,1,0,''),
(349012,0,0,50331648,1,0,''),
(349024,0,0,50331648,1,0,'');
