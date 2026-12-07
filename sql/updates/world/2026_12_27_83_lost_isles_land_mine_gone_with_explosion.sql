-- The Lost Isles, 25058 "Mine Disposal, the Goblin Way": a Land Mine 202472 hit by the Satchel of Grenades stood for
-- another 5-6 s after the explosion and the quest credit before it went away (all 60 mines alike).
-- Retail (7.3.5 DB2 + sniffed template, TDB 4.4.2): 73417 throws a missile that triggers 73425, whose effect
-- ACTIVATE_OBJECT "Open" uses every mine within 5 yd of the impact; the mine's linkedTrap (Data12) 202463 then casts
-- Detonate 42807: fire damage within 5 yd, spell visual 15420 and ACTIVATE_OBJECT "Despawn" (misc 15) on the objects
-- around it. So on retail the mine is removed by the explosion itself, not by its autoClose time.
-- This core: a goober's linked trap is only looked for among spawned objects (GameObject::TriggeringLinkedGameObject),
-- 202463 has no spawn, and GameObjectActions::Despawn does nothing (Spell::EffectActivateObject). What is left is the
-- goober's own cycle: GO_ACTIVATED for autoClose (Data3 5000 ms, strict "<" on whole seconds: 5-6 s), then
-- GO_JUST_DEACTIVATED, where the consumable (Data5 1) mine despawns for its spawntimesecs (GameObject::Update).
-- Fix, our own means for the sourced result: SmartAI on the mine, on loot state GO_ACTIVATED (2) set loot state
-- GO_JUST_DEACTIVATED (3). GameObject::Use has given the credit (KillCreditGO) before it sets GO_ACTIVATED, and the next
-- object update (about 0.2 s) runs the same despawn branch as before: despawn anim, flags back to the template's (in-use
-- cleared), respawn after 120 s. A despawned or in-use mine is refused by Use, so no second credit. The sniffed Data3
-- 5000 stays as it is. Not done here: the linked trap's Detonate (its damage and visual 15420) is still never cast.
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI'
WHERE `entry` = 202472 AND `type` = 10 AND `ScriptName` = '' AND `AIName` IN ('', 'SmartGameObjectAI');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 202472 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`,
    `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
    `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
    `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
    `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(202472, 1, 0, 0, '', 70, 0, 100, 0, 2, 0, 0, 0, 0, 99, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
 'Land Mine - On loot state activated (set off) - Set loot state just deactivated (despawn with the explosion)');
