-- The Hinterlands, Ongo'longo's Revenge (26367 / 26515): when Ongo'longo breaks free he stops fighting, turns immune and is gone
-- 2 s later.
-- 2026_11_19_26 gave row 42815 id 7 react state 4 (REACT_ATTACK_OFF), which SmartAIMgr rejects at load ("invalid React State 4,
-- skipped": the validator allows 0-2 only). The row was skipped, so its links (id 8 immune to players, id 9 despawn) never ran:
-- after the credit Ongo'longo kept fighting at 1 HP and never left. Passive with stop-attack (param2 1, already set) clears his
-- victim through AttackStop; a passive creature with no victim does not swing (CreatureAI::UpdateVictim), so the chain completes.
UPDATE `smart_scripts` SET `action_param1`=0, `comment`='Ongo''longo - Linked - Set React Passive, Stop Attacking'
WHERE `entryorguid`=42815 AND `source_type`=0 AND `id`=7;
