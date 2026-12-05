-- Kezan: Life of the Party (14113 / 14153) - taking off the party outfit gives the player his weapons back.
--
-- Legion (since 2026_12_22_21): spell_area puts the outfit 66928 (male) / 66927 (female) on the player in KTC Headquarters
-- while the quest is in progress. Both force-cast 66985 "Outfit - Secondary" (disarm main hand, off hand and ranged, no
-- duration, hidden on the client), which is an aura of its own: nothing removed it when the outfit went (10/10, abandon,
-- leaving HQ), so the player fought the pirates and the Lost Isles disarmed, with no buff icon, until he died (walk WB W1).
-- Now: 66985 goes with the outfit. Legion's SPELL_LINK_REMOVE (type 0 on a negative trigger, SpellAuras.cpp ~2140) removes
-- the negative effect from the outfit's target when the outfit aura is removed.
-- Source: MoP's spell_linked_spell rows (-66928,-66985,0) and (-66927,-66985,0) (mop_world, from its base data). Legion's
-- own rows for these spells (66927/66928 -> 66908, type 2) are kept.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (-66927,-66928) AND `spell_effect` = -66985 AND `type` = 0;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(-66928,-66985,0,'Life of the Party: Outfit - Male - remove Outfit - Secondary (disarm)'),
(-66927,-66985,0,'Life of the Party: Outfit - Female - remove Outfit - Secondary (disarm)');
