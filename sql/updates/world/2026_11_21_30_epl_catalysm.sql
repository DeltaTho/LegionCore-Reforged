-- Eastern Plaguelands, Catalysm (27453): the plague elementals of Lake Mereldar.
--
-- Before: Gather Liquid Sample 85144 (the flask 61284) has no condition and, in 7.3.5, no target restriction: a sample could be
-- taken from any unit, the player himself or Betina included, once a second, so the eight samples took eight seconds anywhere.
-- Blighted Surge 8519, Plague Ravager 8520, Blighted Horror 8521 and Plague Monstrosity 8522 have AIName SmartAI and no rows, so
-- they ignored a sample and never gave Flow of Gratitude (85873 sits in their creature_template_spell list, which SmartAI ignores).
--
-- What the player should see, sourced (comments 2010-11-25 [+199], 2010-12-04 [+4], 2011-10-31 [+11], 2014-05-24 [+4]; the
-- Wowhead abilities tab of 8519 / 8520; DB2): samples come from Blighted Surges and Plague Ravagers; a sampled elemental attacks,
-- shrinks and fights on, and "grows back to its normal size" after a reset, when it can be sampled again; killing one gives Flow
-- of Gratitude (85873: +70 % swim speed, castable while dead, units within 10 yd of its caster).
-- Ours (MoP's design): a sample makes the elemental attack the sampler and cast Shrink 85178 on itself; a shrunk elemental can't
-- be sampled (condition); the dying elemental casts Flow of Gratitude, players only (condition), for all four entries (both TDBs
-- cast it on aggro on the caster itself instead: their "Flow of Gratitude on Aggro" rows are not wanted when scope H ports the
-- abilities). Not ported: MoP's evade rows that removed Shrink: Legion's evade removes every aura of a non-summon creature
-- (CreatureAI::_EnterEvadeMode -> RemoveAllAurasExceptType), so the elemental is full size again after a reset by itself.
-- Ids 10-12 keep clear of the abilities rows (TDB 0-2, MoP 0-8) that scope H may port for these entries.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 85144;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 85144, 0, 0, 31, 1, 3, 8519, 0, 0, 0, '', 'Gather Liquid Sample - target Blighted Surge'),
(17, 0, 85144, 0, 0, 1, 1, 85178, 0, 0, 1, 0, '', 'Gather Liquid Sample - target not shrunk (sampled) yet'),
(17, 0, 85144, 0, 1, 31, 1, 3, 8520, 0, 0, 0, '', 'Gather Liquid Sample - target Plague Ravager'),
(17, 0, 85144, 0, 1, 1, 1, 85178, 0, 0, 1, 0, '', 'Gather Liquid Sample - target not shrunk (sampled) yet');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 85873;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 85873, 0, 0, 31, 0, 4, 0, 0, 0, 0, '', 'Flow of Gratitude - players only');

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (8519, 8520, 8521, 8522) AND `source_type` = 0 AND `id` IN (10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8519, 0, 10, 11, '', 8, 0, 100, 0, 85144, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Blighted Surge - On Spellhit Gather Liquid Sample - Attack Invoker'),
(8519, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 85178, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Blighted Surge - Linked - Cast Shrink'),
(8519, 0, 12, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 85873, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Blighted Surge - On Death - Cast Flow of Gratitude (10 yd, players only)'),
(8520, 0, 10, 11, '', 8, 0, 100, 0, 85144, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Plague Ravager - On Spellhit Gather Liquid Sample - Attack Invoker'),
(8520, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 85178, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Plague Ravager - Linked - Cast Shrink'),
(8520, 0, 12, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 85873, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Plague Ravager - On Death - Cast Flow of Gratitude (10 yd, players only)'),
(8521, 0, 12, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 85873, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Blighted Horror - On Death - Cast Flow of Gratitude (10 yd, players only)'),
(8522, 0, 12, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 85873, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Plague Monstrosity - On Death - Cast Flow of Gratitude (10 yd, players only)');
