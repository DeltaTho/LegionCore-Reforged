-- Western Plaguelands, Zen'Kiki, the Druid (26953): a wildlife kill counts when the player kills it from spell range with Zen'Kiki
-- at his side or at the target, not only within 15 yd of Zen'Kiki.
--  * Legion (kept, L-D1): the four wildlife kinds (1817, 1822, 1824, 44482) credit "Zen'Kiki's Wildlife Kill" 44777 on death when the
--    killer is within 15 yd of a living Zen'Kiki 44269 (conditions 22/1, CONDITION_NEAR_CREATURE, target 0 = the invoker).
--  * Why wider: since 2026_11_20_65 Zen'Kiki joins his master's target within a second and fights it in melee, so a caster or a
--    hunter killing from range is usually more than 15 yd from him and the kill didn't count. Sources: the log ("with Zen'Kiki by
--    your side"); Wowhead 2011-03-25 says retail credited "whether you have Zen'kiki with you or not". 40 yd (the usual spell range)
--    keeps the gate's point, Zen'Kiki along, while a ranged player standing back from the target still gets the kill (ours).
--  * Legion rows overwritten: conditions 22/1 on 1817, 1822, 1824, 44482: ConditionValue2 (distance) 15 -> 40, nothing else.
UPDATE `conditions` SET `ConditionValue2` = 40, `Comment` = 'SAI only if near Zen''Kiki (40 yd: ranged kills count)'
  WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` IN (1817, 1822, 1824, 44482) AND `SourceId` = 0
    AND `ConditionTypeOrReference` = 29 AND `ConditionValue1` = 44269;
