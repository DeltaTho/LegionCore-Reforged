-- Gilneas, Keel Harbor: the Headlands layer (Phase - Quest Zone-Specific 14, 70695, mask 0x100000) ended nowhere, so after
-- They Have Allies, But So Do We (24681) the Orc Raiders, war wolves and Towering Ancients of that battle stayed. It now
-- ends when 24681 is rewarded; 74093 (0x400000, 24681 rewarded) takes over. Keel Harbor's own NPCs (Crowley 38149,
-- Lorna 43727, Tobias 43749, the hippogryphs, the throwers) are in 0x500000 and stay visible through 0x400000.
-- quest_end_status = statuses 24681 must be IN (TC convention, port-traps 3b): 43 = none|complete|incomplete|failed.
UPDATE `spell_area` SET `quest_end` = 24681, `quest_end_status` = 43
WHERE `spell` = 70695 AND `area` = 4714 AND `quest_start` = 24679;
