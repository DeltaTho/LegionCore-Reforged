-- Ranged-only shooters of the old 18-row SmartAI "ranged caster" template keep their bow or gun in hand in melee
--
-- Cause: the template's melee band (id 8, range 0-5 yd, every tick) links to id 9 SET_SHEATH 1 (melee). For a shooter with
-- no melee weapon that shows empty hands: a Northwatch Sharpshooter (39268) fighting a hunter's pet in melee, where Shoot
-- cannot fire (Monster Shoot range, min 5 yd), stood bare-handed (player report 2026-12-05). The core already keeps a
-- ranged-only creature's ranged weapon out for its melee swings (Unit::AttackerStateUpdate, 3efe98ff); this row undid it.
-- Scope: entries whose id 8 is that 0-5 yd band linked to id 9 SET_SHEATH 1, whose creature_equip_template has no
-- main-hand item and a bow or gun in the ranged slot (7.3.5 Item.db2 class 2, subclass 2/3), and whose spawns all use the
-- default equipment (equipment_id 0). 10 entries. Shooters with a melee weapon keep drawing it in melee; the evade row
-- (id 14, SET_SHEATH 1) is unchanged, so they go home as spawned (TDB 12.1 sniffs: SheathState 1).
-- Legion rows changed: smart_scripts source_type 0 id 9 action_param1 1 -> 2 for these entries; nothing removed.

UPDATE `smart_scripts` SET `action_param1` = 2
WHERE `source_type` = 0 AND `id` = 9 AND `event_type` = 61 AND `action_type` = 40 AND `action_param1` = 1
  AND `entryorguid` IN (2151,4673,11686,17622,30864,34946,36752,36976,39268,41864);
