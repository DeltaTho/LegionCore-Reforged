-- Kezan: Life Savings (14126) - the Last Chance Yacht Boarding Mortar on the dock is there in the Life Savings chapter only.
--
-- Legion: gameobject 101187 (207355) has phaseMask 8, seen from Pirate Party Crashers (14116) on. Since 2026_12_22_43 its
-- 92629 jumps the user onto the yacht's deck, so a player in the heist chapters landed on an empty yacht: Gallywix, Sassy,
-- Chip, Candy and the homies there are all mask 32 (walk WC M2).
-- Now: mask 32 (Kezan chapter 7, retail phase 384: the four heist quests rewarded or 447 taken, through Life Savings), like
-- the Rope Ladder 25951521 beside it. Source: TDB 4.4.2 and 12.1.0 guid 223085 at the same spot, PhaseId 384.
-- Overwrites Legion's gameobject 101187 phaseMask 8 -> 32 (nothing else on the row changes).
UPDATE `gameobject` SET `phaseMask` = 32 WHERE `guid` = 101187 AND `id` = 207355;
