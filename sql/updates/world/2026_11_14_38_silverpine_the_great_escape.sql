-- The Great Escape (27438): its only credit is Quest Credit: The Great Escape (85091), which nothing cast, so it could not be
-- completed. 7.3.5 has the event's spells: The Great Escape Initialize (89225) -> Flight of the Val'kyr (85073: Arthura 45555,
-- SummonProperties 827, a vehicle summon, whose ride aura 85074 gives the client phase 275; it triggers Summon Belmont 85079,
-- 45557, who stays behind) at Tempest's Reach. Accepting the quest (from Belmont 45312, or the escort Belmont 45474 who follows
-- the player since A Man Named Godfrey, as Wowhead and both world databases have it) now casts 89225: Arthura takes the player
-- and Lord Godfrey's corpse (45556), Belmont sees them off (broadcast_text 45701-45707) and she flies them over the Greymane Wall
-- to the Forsaken Front, where the player is credited and set down beside Sylvanas. Ported from MoP 986_37/986_51 and its C++.
-- Kept from Legion: the escort Belmont 45474 (Legion's SmartAI on 45312 casts Summon Belmont 84944 on accepting A Man Named
-- Godfrey) ends A Man Named Godfrey and Resistance is Futile and gives this quest, as on Wowhead, so MoP's "45312 ends them"
-- rows are not ported. Summon Belmont 85079 is let through (MoP blocked it because its static Belmont knelt on that spot; Legion
-- has none there): its Belmont 45557 speaks the farewell and the escort leaves.
-- Away from Tempest's Reach (the escort can take the quest's hand-in anywhere) the start script summons Arthura beside the
-- player itself instead of casting 85073: Legion's SpellScript has no destination hook to move the spell's DB destination.
-- Legion lacked: Arthura's VehicleId (1119, MoP and both world databases), the destinations of 85073 and 85079 (no
-- spell_target_position: they would land on the player), any script or text. Belmont 45312 keeps Legion's SmartAI (id 0);
-- two rows are added: talking to him brings the escort back to a player who lost it (relog, death) and restarts an escape that
-- was cut short (both ours). The escort is dismissed as Arthura takes off. Sylvanas 45525 at the Forsaken Front also completes
-- the escape for a player whose flight was cut short: her script is in 2026_11_14_39.
UPDATE `quest_template_addon` SET `SourceSpellID`=89225 WHERE `ID`=27438;

DELETE FROM `spell_target_position` WHERE `id` IN (85073, 85079);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(85073, 0, -2121.2, 931.754, 3.18012, 0),
(85079, 0, -2122.48, 930.821, 1.1664, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (89225, 84944) AND `ScriptName` LIKE 'spell\_silverpine\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(89225, 'spell_silverpine_the_great_escape_initialize'),
(84944, 'spell_silverpine_summon_belmont_escort');

-- The farewell Belmont 45557 (personal, SummonProperties 3031) stands, speaks and leaves. The escort 45474 keeps Legion's template
-- (no AI script: it is a following guardian and speaks through creature_text alone).
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_silverpine_belmont_great_escape' WHERE `entry`=45557;
UPDATE `creature_template` SET `VehicleId`=1119, `AIName`='', `ScriptName`='npc_silverpine_arthura_great_escape' WHERE `entry`=45555;

-- Lord Godfrey's corpse is dead, as his body at the Forsaken Front (Arthura flies with Legion's own movement row, Flight 2)
DELETE FROM `creature_template_addon` WHERE `entry`=45556;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(45556, 0, 0, 0, 1, 0, '29266');

-- Belmont 45312: Legion's id 0 (accepting A Man Named Godfrey -> Summon Belmont 84944) stays; ids 1-2 are new.
DELETE FROM `smart_scripts` WHERE `entryorguid`=45312 AND `source_type`=0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45312, 0, 1, 0, '', 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 84944, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Commander Belmont - On Gossip Hello - Invoker Cast Summon Belmont (escort lost)'),
(45312, 0, 2, 0, '', 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 89225, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Commander Belmont - On Gossip Hello - Invoker Cast The Great Escape Initialize (escape cut short)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (2, 3) AND `SourceEntry`=45312 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 45312, 0, 0, 9, 0, 27406, 0, 0, 0, 0, '', 'Belmont - escort again while A Man Named Godfrey is in progress'),
(22, 2, 45312, 0, 1, 28, 0, 27406, 0, 0, 0, 0, '', 'Belmont - escort again while A Man Named Godfrey is complete'),
(22, 2, 45312, 0, 2, 9, 0, 27423, 0, 0, 0, 0, '', 'Belmont - escort again while Resistance is Futile is in progress'),
(22, 2, 45312, 0, 3, 28, 0, 27423, 0, 0, 0, 0, '', 'Belmont - escort again while Resistance is Futile is complete'),
(22, 3, 45312, 0, 0, 9, 0, 27438, 0, 0, 0, 0, '', 'Belmont - restart the escape while The Great Escape is in progress');

-- The farewell (broadcast_text 45701-45707; 45705 belongs to someone else). The escort 45474 and the farewell Belmont 45557
-- speak Belmont's part.
DELETE FROM `creature_text` WHERE `CreatureID` IN (45555, 45557, 45474);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(45555, 0, 0, 'What about you, Belmont? How will you get back?', 12, 0, 100, 0, 0, 0, 45701, 0, 0, 0, 'Arthura - The Great Escape'),
(45555, 1, 0, 'So be it. Farewell, Belmont.', 12, 0, 100, 0, 0, 0, 45706, 0, 0, 0, 'Arthura - The Great Escape'),
(45555, 2, 0, 'Oh my... hang on tight!', 12, 0, 100, 0, 0, 0, 45707, 0, 0, 0, 'Arthura - The Great Escape'),
(45557, 0, 0, 'I''ll be fine, Arthura. The worgen lost our scent. It''s doubtful that they even know we''re here.', 12, 0, 100, 0, 0, 0, 45702, 0, 0, 0, 'Deathstalker Commander Belmont - The Great Escape'),
(45557, 1, 0, 'I''ll probably make it back to the Forsaken Front before you two, er, three.', 12, 0, 100, 0, 0, 0, 45703, 0, 0, 0, 'Deathstalker Commander Belmont - The Great Escape'),
(45557, 2, 0, 'Now move out! You must not keep the Banshee Queen waiting.', 12, 0, 100, 0, 0, 0, 45704, 0, 0, 0, 'Deathstalker Commander Belmont - The Great Escape'),
(45474, 0, 0, 'I''ll be fine, Arthura. The worgen lost our scent. It''s doubtful that they even know we''re here.', 12, 0, 100, 0, 0, 0, 45702, 0, 0, 0, 'Deathstalker Commander Belmont - The Great Escape'),
(45474, 1, 0, 'I''ll probably make it back to the Forsaken Front before you two, er, three.', 12, 0, 100, 0, 0, 0, 45703, 0, 0, 0, 'Deathstalker Commander Belmont - The Great Escape'),
(45474, 2, 0, 'Now move out! You must not keep the Banshee Queen waiting.', 12, 0, 100, 0, 0, 0, 45704, 0, 0, 0, 'Deathstalker Commander Belmont - The Great Escape');

