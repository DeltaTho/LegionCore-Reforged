-- Azshara, Hand-me-downs (14469): only a player who needs the supplies can take a Dead Soldier's pack, also on the
-- run and from the saddle; Sergeant Dynamo beside the SFG crate no longer shows a click that does nothing.
-- Port of MoP 72812135 (2026_12_17_81), adapted to Legion's rows.

-- 1. Dead Soldier 36756. Legion's click is npc_spellclick_spells (36756, 69262 Military Supplies Cover, clicker
--    casts) and SmartAI 36756/0 ON_SPELLCLICK -> INVOKER_CAST 69261 Forceitem Military Supplies -> 36756/1 despawn.
--    a) Only a player with Hand-me-downs incomplete can click (CONDITION_QUESTTAKEN is "incomplete" in Legion:
--       ConditionMgr.cpp:183). A refused click does not reach the SmartAI (Unit::HandleSpellClick), so the body stays;
--       the client hides the click cursor (canSeeSpellClickOn). Before, anybody's click took the body away for 120 s.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36756 AND `SourceEntry` = 69262;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 36756, 69262, 0, 0, 9, 0, 14469, 0, 0, 0, 0, '', 'Dead Soldier - Military Supplies click only while Hand-me-downs is incomplete');
--    b) Legion only: the invoker's cast of 69261 was not triggered (cast flags 16). 69261 has a 250 ms cast time that
--       movement interrupts and is not castable mounted, and the body despawns whether the cast succeeds or not: a
--       click on the run or from the saddle lost the pack. Sourced: Wowhead 14469 2010-11-26 [+8] (bodies can be
--       looted while mounted). Triggered (flags 2 + 16): instant, no mount or movement check.
UPDATE `smart_scripts` SET `action_param2` = 18 WHERE `entryorguid` = 36756 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 85 AND `action_param1` = 69261;

-- 2. Sergeant Dynamo 36987 (the body beside the SFG crate, Military Breakthrough 14470): Legion gives him the Dead
--    Soldiers' click 69262, which nothing answers (no AI, no script; mop_world has no click row for him, TDB 12.1 gives
--    him the Dead Soldiers' flags 0x20040300 but no click): a gear cursor that does nothing, beside the bodies that do
--    give Military Supplies. Legion row removed: npc_spellclick_spells (36987, 69262).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36987 AND `spell_id` = 69262;
