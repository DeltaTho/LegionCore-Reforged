-- Arathi Highlands, Myzrael's Tale (Horde 26911, Alliance 26346): the Stone of Inner Binding offers it only after Breaking the
-- Keystone (26042) has been handed in at the Keystone beside it.
-- Legion before: PrevQuestID 0 and no quest points at it through NextQuestID, so the quest had no prerequisite and any character
-- walking into the circle could take it and skip the chain straight to The Princess Unleashed.
-- Sourced: the order (the quest text "tell Zaruk of what you've done so far", warcraft.wiki.gg: Breaking the Keystone, then
-- Myzrael's Tale; Wowhead comments: the stone offers it after the Keystone turn-in). Ours: the gate itself (no data source has a
-- prerequisite here: MoP, TDB 4.4.2, TDB 12.1 and Legion all 0; prerequisites are not in sniffs). 26042 is for both factions.
-- Legion's team conditions (source 19: Horde 67 on 26911, Alliance 469 on 26346) stay. Characters who already hold the quest keep it
-- and hand it in to Zaruk / Skuerto as before.
UPDATE `quest_template_addon` SET `PrevQuestID` = 26042 WHERE `ID` IN (26911,26346);
