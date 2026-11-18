-- Hillsbrad Foothills: Crushridge Ogres and Brutes, Skhowl, Lo'Grosh, Mudsnout Gnolls and Torn Fin Oracles no longer stack a speed buff
-- on themselves every 5-10 s in a fight; as Legion's generic AI does with their spell lists, they cast Taste of Blood on their killer
-- when they die.
-- Legion: our own Hillsbrad commits (3e3550ad 2026_11_16_90, 5513b8ca 2026_11_16_85, 9bfee133 2026_11_16_29) gave these
-- six entries an in-combat self-cast of Taste of Blood 213738 every 5-10 s, read as "the generic AI's cadence". 213738 has
-- SPELL_ATTR0_CASTABLE_WHILE_DEAD (Attributes 0x00800000), which the generic AI files as AICOND_DIE (UnitAI.cpp FillAISpellInfo) and
-- casts only on the killer at death (AggressorAI::JustDied, CombatAI.cpp); it is a 30 s stacking movement-speed aura (aura 129,
-- target any unit, 10 stacks). The self-cast stacked +2% run speed per cast on the mob for the whole fight.
-- Ours: the use of the spell follows Legion's generic AI (no sniff of these casts). SMART_EVENT_DEATH passes the killer as invoker
-- (SmartAI::JustDied); the cast is triggered and skipped when the killer already has the aura (cast flags 2|32), as
-- AggressorAI::JustDied only casts through SpellInfo::CanAutoCast, which refuses a target already carrying it: no stacking.
-- Overwrites Legion rows (ours, listed by entry/id): smart_scripts 2252/1, 2253/1, 2372/1, 2376/2, 2452/3, 2453/3: event 0 (5-10 s
-- repeat) -> event 6 DEATH, cast flags 0 -> 34 TRIGGERED|AURA_NOT_PRESENT, target 1 SELF -> 7 INVOKER. Spell, ids and every other row kept.
UPDATE `smart_scripts` SET `event_type`=6,`event_flags`=0,`event_param1`=0,`event_param2`=0,`event_param3`=0,`event_param4`=0,`action_param2`=34,`target_type`=7,
  `comment`=CONCAT(SUBSTRING_INDEX(`comment`,' - ',1),' - On Death - Cast Taste of Blood on Killer (Aura Not Present)')
WHERE `source_type`=0 AND `action_type`=11 AND `action_param1`=213738 AND
  ((`entryorguid`=2252 AND `id`=1) OR (`entryorguid`=2253 AND `id`=1) OR (`entryorguid`=2372 AND `id`=1) OR (`entryorguid`=2376 AND `id`=2) OR
   (`entryorguid`=2452 AND `id`=3) OR (`entryorguid`=2453 AND `id`=3));
