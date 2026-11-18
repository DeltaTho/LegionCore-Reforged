-- Northern Stranglethorn, Grom'gol: Thysta's wyvern to Hardwrench Hideaway for To Hardwrench Hideaway (29236) is a free ride, as
-- quest flights are on retail. Before, SmartAI ACTIVATE_TAXI took path 2246's 36 copper (Grom'gol -> Hardwrench Hideaway) and refused
-- a player without it. Retail sends this path with the spell 98026 "[DND] 4.1 - ZG Event - Flight" (7.3.5 DB2: SEND_TAXI, path 2246);
-- since b0c02e1d the core makes such a flight free when SmartAI action 52 has action_param2 = 1, which keeps Legion's row and its
-- link chain (3 quest credit 52762 -> 4 close gossip -> 5 fly) as they are. Only action_param2 and the comment change.
UPDATE `smart_scripts` SET `action_param2` = 1, `comment` = 'Thysta - On Gossip Option 2 Selected - Fly to Hardwrench Hideaway (path 2246), free'
WHERE `entryorguid` = 1387 AND `source_type` = 0 AND `id` = 5 AND `action_type` = 52;
