-- spell_area: rows with a quest_end follow the core's allowed-status rule again
-- Since e0e296e0 SpellArea::IsFitToRequirements reads quest_end_status as the statuses quest_end must be IN
-- (as TrinityCore and AzerothCore). UWOW wrote these rows for its old reading, the statuses quest_end must NOT be in,
-- so most of them never applied (an empty set when quest_start = quest_end) or applied in the opposite window.
-- Each row is converted to the same meaning: new = 0x6B & ~old (status bits: not taken 0, complete 1, in progress 3,
-- failed 5, rewarded 6). 227 rows. Every UPDATE matches the full row and its old status, so a re-run changes nothing.
-- Not touched: rows with quest_end = 0; rows written for the new meaning (e0e296e0 80695 area 44, f1957fcc 65051
-- area 5692); rows already in the TC convention (52597 area 4298, 58530/58551, 80653 area 5495); 91938 area 154
-- (Tirisfal, replaced separately); 119701 area 6069 (no evidence which reading was meant); the 45 rows on map 1265,
-- the WoD Dark Portal intro (areas 7025, 7040-7043, 7129): 10c71c9e rewrote that intro in C++ while these rows could not
-- apply, and converted they would double its scenes and credits (159260 on top of gob_stasis_rune's 163807, 161637 On
-- Altar zone-wide on accepting 34423, 161523 on accepting 34445); they are left to a pass of their own.

-- 49416 Generic Quest Invisibility Detection 1 (MOD_INVISIBILITY_DETECT(7)), 5955 Greenstone Quarry, 6720 Frostfire Ridge
--   once quest 29927 Mann's Man is complete/in progress/rewarded, while quest 29929 Trapped! is not taken/complete/in progress/failed
--   while quest 34375 Back to Work is complete/in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=49416 AND `area`=5955 AND `quest_start`=29927 AND `quest_end`=29929 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=49416 AND `area`=6720 AND `quest_start`=34375 AND `quest_end`=34375 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=10 AND `quest_end_status`=64;

-- 49417 Generic Quest Invisibility Detection 2 (MOD_INVISIBILITY_DETECT(8)), 108 Sentinel Hill, 7601 Grove of Cenarius, 7813 Skyhold
--   once quest 26322 Rise of the Brotherhood is complete/in progress/rewarded, while quest 26370 Return to Sentinel Hill is not taken/complete/in progress/failed
--   once quest 40122 is complete/rewarded, while quest 38377 is not taken/in progress/failed
--   once quest 38904 is complete/in progress/rewarded, while quest 39654 is not taken/failed
--   once quest 42815 is complete/in progress/rewarded, while quest 39654 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=49417 AND `area`=108 AND `quest_start`=26322 AND `quest_end`=26370 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=49417 AND `area`=7601 AND `quest_start`=40122 AND `quest_end`=38377 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=49417 AND `area`=7813 AND `quest_start`=38904 AND `quest_end`=39654 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=49417 AND `area`=7813 AND `quest_start`=42815 AND `quest_end`=39654 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 53081 Scarlet Crusade Disguise (TRANSFORM;FORCE_REACTION;PERIODIC_TRIGGER_SPELL), 4359 King's Harbor, 4360 Scarlet Overlook
--   once quest 12755 A Meeting With Fate is complete/in progress/rewarded, while quest 12756 The Scarlet Onslaught Emerges is not taken/complete/in progress/rewarded
UPDATE `spell_area` SET `quest_end_status`=75 WHERE `spell`=53081 AND `area`=4359 AND `quest_start`=12755 AND `quest_end`=12756 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=32;
UPDATE `spell_area` SET `quest_end_status`=75 WHERE `spell`=53081 AND `area`=4360 AND `quest_start`=12755 AND `quest_end`=12756 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=32;

-- 53107 Chapter III (PHASE(64);SCREEN_EFFECT), 4298 Plaguelands: The Scarlet Enclave
--   once quest 12757 Scarlet Armies Approach... is complete/in progress/rewarded, while quest 12779 An End To All Things... is not taken/complete/in progress/rewarded
UPDATE `spell_area` SET `quest_end_status`=75 WHERE `spell`=53107 AND `area`=4298 AND `quest_start`=12757 AND `quest_end`=12779 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=32;

-- 56173 Begin Armor Test (SEND_EVENT), 8178 Summoning Platform
--   while quest 41795 is in progress
UPDATE `spell_area` SET `quest_end_status`=40 WHERE `spell`=56173 AND `area`=8178 AND `quest_start`=41795 AND `quest_end`=41795 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=256 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=67;

-- 56267 AV Quest Invis Type A (MOD_INVISIBILITY_DETECT(7)), 5834 Shang Xi Training Grounds
--   once quest 30039 Much to Learn is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
--   once quest 30040 Much to Learn is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
--   once quest 30041 Much to Learn is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
--   once quest 30042 Much to Learn is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
--   once quest 30043 Much to Learn is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
--   once quest 30044 Much to Learn is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
--   once quest 30045 Much to Learn is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=56267 AND `area`=5834 AND `quest_start`=30039 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=56267 AND `area`=5834 AND `quest_start`=30040 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=56267 AND `area`=5834 AND `quest_start`=30041 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=56267 AND `area`=5834 AND `quest_start`=30042 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=56267 AND `area`=5834 AND `quest_start`=30043 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=56267 AND `area`=5834 AND `quest_start`=30044 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=56267 AND `area`=5834 AND `quest_start`=30045 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;

-- 58354 Chapter V (PHASE(256)), 4281 Acherus: The Ebon Hold
--   once quest 13165 Taking Back Acherus is complete/in progress/rewarded, while quest 13188 Where Kings Walk is not taken/complete/in progress/rewarded
--   once quest 13165 Taking Back Acherus is complete/in progress/rewarded, while quest 13189 Warchief's Blessing is not taken/complete/in progress/rewarded
UPDATE `spell_area` SET `quest_end_status`=75 WHERE `spell`=58354 AND `area`=4281 AND `quest_start`=13165 AND `quest_end`=13188 AND `aura_spell`=0 AND `racemask`=2098253 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=32;
UPDATE `spell_area` SET `quest_end_status`=75 WHERE `spell`=58354 AND `area`=4281 AND `quest_start`=13165 AND `quest_end`=13189 AND `aura_spell`=0 AND `racemask`=946 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=32;

-- 60922 Generic Quest Invisibility Detection 3 (MOD_INVISIBILITY_DETECT(9)), 101 Kurzen's Compound, 105 Mosh'Ogg Ogre Mound, 19 Zul'Gurub, 33 Northern Stranglethorn, 5834 Shang Xi Training Grounds
--   once quest 29118 Follow That Cat is complete/in progress/rewarded, while quest 29121 Bury Me With Me Boots... is not taken/complete/in progress/failed
--   once quest 29229 Follow That Cat is complete/in progress/rewarded, while quest 29232 Bury Me With Me Boots... is not taken/complete/in progress/failed
--   once quest 29524 The Lesson of Stifled Pride is complete/in progress/rewarded, while quest 29409 The Disciple's Challenge is not taken/complete/failed/rewarded
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=19 AND `quest_start`=29118 AND `quest_end`=29121 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=19 AND `quest_start`=29229 AND `quest_end`=29232 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=33 AND `quest_start`=29118 AND `quest_end`=29121 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=33 AND `quest_start`=29229 AND `quest_end`=29232 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=101 AND `quest_start`=29118 AND `quest_end`=29121 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=101 AND `quest_start`=29229 AND `quest_end`=29232 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=105 AND `quest_start`=29118 AND `quest_end`=29121 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=60922 AND `area`=105 AND `quest_start`=29229 AND `quest_end`=29232 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=60922 AND `area`=5834 AND `quest_start`=29524 AND `quest_end`=29409 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;

-- 65455 Nature's Fury (MOD_STUN), 258 Fel Rock
--   while quest 13946 Nature's Reprisal is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=65455 AND `area`=258 AND `quest_start`=13946 AND `quest_end`=13946 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 65602 Vengeance of Elune (OVERRIDE_SPELLS;MOD_DAMAGE_PERCENT_TAKEN;LINKED), 0 any
--   while quest 14005 The Vengeance of Elune is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=65602 AND `area`=0 AND `quest_start`=14005 AND `quest_end`=14005 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 66987 Pygmy Helmet (FORCE_REACTION;QUEST_COMPLETE;PERIODIC_TRIGGER_SPELL), 4720 The Lost Isles
--   once quest 24897 Get Back to Town is complete/in progress/rewarded, while quest 24925 Free the Captives is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=66987 AND `area`=4720 AND `quest_start`=24897 AND `quest_end`=24925 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 67851 Quest Phase 01 (PHASE(2)), 4720 The Lost Isles
--   once quest 14014 Get Our Stuff Back! is complete/in progress/rewarded, while quest 14237 Forward Movement is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=67851 AND `area`=4720 AND `quest_start`=14014 AND `quest_end`=14237 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 67852 Quest Phase 02 (PHASE(4);FORCE_CAST), 4720 The Lost Isles
--   once quest 14237 Forward Movement is complete/in progress/rewarded, while quest 14326 Meet Me Up Top is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=67852 AND `area`=4720 AND `quest_start`=14237 AND `quest_end`=14326 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 67853 Quest Phase 03 (PHASE(8)), 4720 The Lost Isles
--   once quest 14241 Get to the Gyrochoppa! is complete/in progress/rewarded, while quest 14326 Meet Me Up Top is not taken/failed
--   once quest 14243 Warchief's Revenge is complete/rewarded, while quest 14245 It's a Town-In-A-Box is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=67853 AND `area`=4720 AND `quest_start`=14241 AND `quest_end`=14326 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=67853 AND `area`=4720 AND `quest_start`=14243 AND `quest_end`=14245 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;

-- 68421 Meet Me Up Top: Quest Phase Controller Aura (DUMMY), 4720 The Lost Isles
--   once quest 14326 Meet Me Up Top is complete/in progress/rewarded, while quest 14245 It's a Town-In-A-Box is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=68421 AND `area`=4720 AND `quest_start`=14326 AND `quest_end`=14245 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 68750 Quest Phase 05 (PHASE(2048)), 4720 The Lost Isles
--   once quest 14245 It's a Town-In-A-Box is complete/rewarded, while quest 24868 Surrender or Else! is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=68750 AND `area`=4720 AND `quest_start`=14245 AND `quest_end`=24868 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=64;

-- 69010 Near Death! (MOD_STUN;MOD_INVISIBILITY(7)), 4720 The Lost Isles
--   once quest 14126 Life Savings is rewarded, while quest 14239 Don't Go Into the Light! is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=69010 AND `area`=4720 AND `quest_start`=14126 AND `quest_end`=14239 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 69744 Stealth Field Generator (MOD_STEALTH;DUMMY;MOD_INCREASE_SPEED), 0 any
--   while quest 24452 Profitability Scouting is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=69744 AND `area`=0 AND `quest_start`=24452 AND `quest_end`=24452 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 71388 Rapier of the Gilnean Patriots (OBS_MOD_HEALTH;MOD_ATTACKSPEED), 4842 Livery Outpost
--   while quest 24904 The Battle for Gilneas City is rewarded
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=71388 AND `area`=4842 AND `quest_start`=24904 AND `quest_end`=24904 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=64 AND `quest_end_status`=11;

-- 72157 Quest Phase 06 (PHASE(4096)), 4720 The Lost Isles
--   once quest 24868 Surrender or Else! is rewarded, while quest 24929 Send a Message is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=72157 AND `area`=4720 AND `quest_start`=24868 AND `quest_end`=24929 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 72676 Quest Phase 07 (PHASE(8192)), 4720 The Lost Isles
--   once quest 24929 Send a Message is rewarded, while quest 24958 Volcanoth! is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=72676 AND `area`=4720 AND `quest_start`=24929 AND `quest_end`=24958 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=66;

-- 73065 Quest Phase 08 (PHASE(16384);SCREEN_EFFECT), 4720 The Lost Isles
--   once quest 24958 Volcanoth! is complete/rewarded, while quest 25184 Wild Mine Cart Ride is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=73065 AND `area`=4720 AND `quest_start`=24958 AND `quest_end`=25184 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;

-- 73568 Kaja'Cola Gives You IDEAS! (TM): See Quest Dungeon Set 2.0 Invisibility (MOD_INVISIBILITY_DETECT(5)), 4720 The Lost Isles
--   once quest 25110 Kaja'Cola Gives You IDEAS! (TM) is rewarded, while quest 25184 Wild Mine Cart Ride is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=73568 AND `area`=4720 AND `quest_start`=25110 AND `quest_end`=25184 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=66;

-- 73607 Kaja'Cola Gives You IDEAS! (TM): On First Summons Of Assistant Greely (PERIODIC_TRIGGER_SPELL), 4720 The Lost Isles
--   once quest 25110 Kaja'Cola Gives You IDEAS! (TM) is rewarded, while quest 25184 Wild Mine Cart Ride is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=73607 AND `area`=4720 AND `quest_start`=25110 AND `quest_end`=25184 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=66;

-- 73756 Quest Phase 09 (PHASE(32768);SCREEN_EFFECT), 4720 The Lost Isles
--   once quest 25184 Wild Mine Cart Ride is complete/rewarded, while quest 25265 Victory! is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=73756 AND `area`=4720 AND `quest_start`=25184 AND `quest_end`=25265 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;

-- 77736 Turtle-Power! (DUMMY), 5099 The Crucible
--   once quest 25915 The Strength of Tortolla is complete/in progress/rewarded, while quest 25923 Finish Nemesis is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=77736 AND `area`=5099 AND `quest_start`=25915 AND `quest_end`=25923 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 78676 Cliffwalker Post Phase Quest 07 (PHASE(0);SCREEN_EFFECT), 4936 Cliffwalker Post, 4944 Thal'darah Grove
--   once quest 26101 Might Makes Right is complete/in progress/rewarded, while quest 26115 To Be Horde... is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=78676 AND `area`=4936 AND `quest_start`=26101 AND `quest_end`=26115 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=78676 AND `area`=4944 AND `quest_start`=26101 AND `quest_end`=26115 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 79489 Detect Quest Invis 0 (MOD_INVISIBILITY_DETECT(4)), 916 The Jansen Stead
--   once quest 26378 Hero's Call: Westfall! is complete/in progress/rewarded, while quest 26228 Livin' the Life is not taken/complete/in progress/failed
--   once quest 28562 Hero's Call: Westfall! is complete/in progress/rewarded, while quest 26228 Livin' the Life is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=79489 AND `area`=916 AND `quest_start`=26378 AND `quest_end`=26228 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=79489 AND `area`=916 AND `quest_start`=28562 AND `quest_end`=26228 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 80893 Summon Messner (SUMMON(43300);DUMMY), 44 Redridge Mountains, 97 Alther's Mill, 996 Render's Camp, 998 Render's Rock
--   once quest 26587 Breaking Out is Hard to Do is rewarded, while quest 26561 Krakauer is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80893 AND `area`=44 AND `quest_start`=26587 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80893 AND `area`=97 AND `quest_start`=26587 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80893 AND `area`=996 AND `quest_start`=26587 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80893 AND `area`=998 AND `quest_start`=26587 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 80940 Summon Jorgensen (SUMMON(43305);DUMMY), 44 Redridge Mountains, 97 Alther's Mill, 996 Render's Camp, 998 Render's Rock
--   once quest 26560 Jorgensen is rewarded, while quest 26561 Krakauer is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80940 AND `area`=44 AND `quest_start`=26560 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80940 AND `area`=97 AND `quest_start`=26560 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80940 AND `area`=996 AND `quest_start`=26560 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=80940 AND `area`=998 AND `quest_start`=26560 AND `quest_end`=26561 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 82060 Detect: Quest Invis Zone 18 (MOD_INVISIBILITY_DETECT(26)), 4944 Thal'darah Grove
--   once quest 26101 Might Makes Right is complete/in progress/rewarded, while quest 26115 To Be Horde... is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=82060 AND `area`=4944 AND `quest_start`=26101 AND `quest_end`=26115 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 84657 Feralas Sentinel (SUMMON(45277);DUMMY), 2097 Darkcloud Pinnacle
--   once quest 27275 Together Again is complete/in progress/rewarded, while quest 27357 The Captive Bride is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=84657 AND `area`=2097 AND `quest_start`=27275 AND `quest_end`=27357 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 84658 Freewind Brave (SUMMON(45278);DUMMY), 2097 Darkcloud Pinnacle
--   once quest 27276 Together Again is complete/in progress/rewarded, while quest 27358 The Captive Bride is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=84658 AND `area`=2097 AND `quest_start`=27276 AND `quest_end`=27358 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 84772 Invisibility Detection Quest 5 PLAYER (MOD_INVISIBILITY_DETECT(13)), 5846 Fu's Pond
--   once quest 29410 Aysa of the Tushui is complete/in progress/rewarded, while quest 29414 The Way of the Tushui is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=84772 AND `area`=5846 AND `quest_start`=29410 AND `quest_end`=29414 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 85334 Summon Vex'tul (SUMMON(45741);DUMMY;UPDATE_ZONE_AURAS_AND_PHASES), 2273 Zul'Mashar
--   once quest 27481 Out of the Ziggurat is complete/in progress/rewarded, while quest 27482 Into the Flames is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=85334 AND `area`=2273 AND `quest_start`=27481 AND `quest_end`=27482 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 88981 Spirit Realm (PHASE(0);SCREEN_EFFECT;MOD_DISARM_OFFHAND), 5139 The Gullet
--   while quest 28170 Night Terrors is not taken/in progress/failed/rewarded
UPDATE `spell_area` SET `quest_end_status`=105 WHERE `spell`=88981 AND `area`=5139 AND `quest_start`=0 AND `quest_end`=28170 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=0 AND `quest_end_status`=2;

-- 89295 Summon Lydon (SUMMON(48020);DUMMY), 286 The Sludge Fields
--   once quest 28209 Freedom for Lydon is rewarded, while quest 28237 A Blight Upon the Land is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=89295 AND `area`=286 AND `quest_start`=28209 AND `quest_end`=28237 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 89296 Summon Johnny (SUMMON(48021);DUMMY), 286 The Sludge Fields
--   once quest 28209 Freedom for Lydon is rewarded, while quest 28237 A Blight Upon the Land is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=89296 AND `area`=286 AND `quest_start`=28209 AND `quest_end`=28237 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 89338 Summon Seedling Protector (SUMMON(48032)), 1767 Irontree Woods
--   once quest 28229 Nature and Nurture is complete/in progress/rewarded, while quest 28220 Seeking Soil is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=89338 AND `area`=1767 AND `quest_start`=28229 AND `quest_end`=28220 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 89356 Summon Sapling Protector (SUMMON(48042)), 1767 Irontree Woods
--   once quest 28220 Seeking Soil is rewarded, while quest 28224 The Last Protector is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=89356 AND `area`=1767 AND `quest_start`=28220 AND `quest_end`=28224 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 89357 Summon Fluorishing Protector (SUMMON(48044)), 1767 Irontree Woods
--   once quest 28224 The Last Protector is complete/in progress/rewarded, while quest 28228 Rejoining the Forest is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=89357 AND `area`=1767 AND `quest_start`=28224 AND `quest_end`=28228 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 93477 Play Movie (LEARN_SPELL;PLAY_MOVIE;UPDATE_ZONE_AURAS_AND_PHASES), 4761 Light's Dawn Cathedral
--   once quest 14222 Last Stand is complete/in progress/rewarded, while quest 14375 Last Chance at Humanity is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=93477 AND `area`=4761 AND `quest_start`=14222 AND `quest_end`=14375 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 94566 Generic Quest Invisibility Detection 5 (MOD_INVISIBILITY_DETECT(13)), 7359 Azurewing Whelplands, 7601 Grove of Cenarius, 7728 The Haglands
--   once quest 37855 is complete/rewarded, while quest 37857 is not taken/failed
--   once quest 40122 is complete/in progress/rewarded, while quest 38663 is not taken/complete/in progress/failed
--   once quest 39321 is complete/rewarded, while quest 39322 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=94566 AND `area`=7359 AND `quest_start`=37855 AND `quest_end`=37857 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=94566 AND `area`=7601 AND `quest_start`=40122 AND `quest_end`=38663 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=94566 AND `area`=7728 AND `quest_start`=39321 AND `quest_end`=39322 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;

-- 94569 Generic Quest Invisibility Detection 8 (MOD_INVISIBILITY_DETECT(16)), 5886 Chamber of Whispers
--   once quest 29785 Dafeng, the Spirit of Air is complete/in progress/rewarded, while quest 29786 Battle for the Skies is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=94569 AND `area`=5886 AND `quest_start`=29785 AND `quest_end`=29786 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 94570 Generic Quest Invisibility Detection 9 (MOD_INVISIBILITY_DETECT(17)), 33 Northern Stranglethorn
--   once quest 29121 Bury Me With Me Boots... is complete/in progress/rewarded, while quest 29267 Some Good Will Come is not taken/complete/in progress/failed
--   once quest 29232 Bury Me With Me Boots... is complete/in progress/rewarded, while quest 29268 Some Good Will Come is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=94570 AND `area`=33 AND `quest_start`=29121 AND `quest_end`=29267 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=94570 AND `area`=33 AND `quest_start`=29232 AND `quest_end`=29268 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 96591 4.1 - ZG Event Phase - Bwemba (SUMMON(52234);DUMMY), 100 Nesingwary's Expedition, 101 Kurzen's Compound, 117 Grom'gol Base Camp, 1739 Hardwrench Hideaway, 33 Northern Stranglethorn, 35 Booty Bay, 5317 Bambala, 5320 Fort Livingston, 5408 Explorers' League Digsite, 99 Rebel Camp
--   once quest 29103 Serpents and Poison is complete/in progress/rewarded, while quest 29100 Bwemba's Spirit is not taken/complete/in progress/failed
--   once quest 29221 Serpents and Poison is complete/in progress/rewarded, while quest 29219 Bwemba's Spirit is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=33 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=33 AND `quest_start`=29221 AND `quest_end`=29219 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=35 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=35 AND `quest_start`=29221 AND `quest_end`=29219 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=99 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=100 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=100 AND `quest_start`=29221 AND `quest_end`=29219 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=101 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=101 AND `quest_start`=29221 AND `quest_end`=29219 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=117 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=117 AND `quest_start`=29221 AND `quest_end`=29219 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=1739 AND `quest_start`=29221 AND `quest_end`=29219 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=5317 AND `quest_start`=29221 AND `quest_end`=29219 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=5320 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=96591 AND `area`=5408 AND `quest_start`=29103 AND `quest_end`=29100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 100044 Generic Quest Invisibility Detection 22 (MOD_INVISIBILITY_DETECT(30)), 3486 Ravenholdt Manor, 4756 Merchant Square, 702 Rut'theran Village, 7340 Azurewing Repose, 7344 Shipwreck Arena, 7357 Drowned Gardens, 7359 Azurewing Whelplands, 7571 Olivian Veil, 7601 Grove of Cenarius, 7709 Riverbend, 7728 The Haglands, 7736 Vault of Eyir, 7755 Darkfeather Valley, 7761 Ravencrest Mausoleum, 7786 Lifespring Cavern, 7829 Navarrogg's Refuge, 8040 Eye of Azshara
--   once quest 14434 Rut'theran Village is rewarded, while quest 28517 The Howling Oak is not taken/complete/in progress/failed
--   once quest 29847 To Catch a Thief is complete/rewarded, while quest 30118 Patricide is not taken/failed
--   once quest 14078 Lockdown! is not taken/complete/in progress/rewarded, while quest 14091 Something's Amiss is not taken/in progress/failed
--   once quest 38443 is complete/in progress/rewarded, while quest 42756 is not taken/failed/rewarded
--   once quest 37496 is complete/in progress/rewarded, while quest 37536 is not taken/in progress/failed
--   once quest 37690 is not taken/complete/in progress/rewarded, while quest 37733 is not taken/failed
--   once quest 37855 is rewarded, while quest 37957 is not taken/complete/failed/rewarded
--   once quest 42238 is complete/in progress/rewarded, while quest 38237 is not taken/complete/failed/rewarded
--   once quest 38377 is complete/rewarded, while quest 38663 is not taken/complete/in progress/failed
--   once quest 39025 is complete/in progress/rewarded, while quest 39043 is not taken/in progress/failed
--   once quest 38910 is complete/rewarded, while quest 39321 is not taken/in progress/failed
--   while quest 39092 is complete/in progress/rewarded
--   once quest 38691 is complete/in progress/rewarded, while quest 38718 is not taken/in progress/failed
--   once quest 39661 is complete/rewarded, while quest 39488 is not taken/failed
--   once quest 39381 is complete/rewarded, while quest 39426 is not taken/failed
--   once quest 38286 is complete/rewarded, while quest 42213 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=100044 AND `area`=702 AND `quest_start`=14434 AND `quest_end`=28517 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=100044 AND `area`=3486 AND `quest_start`=29847 AND `quest_end`=30118 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=100044 AND `area`=4756 AND `quest_start`=14078 AND `quest_end`=14091 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=75 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=97 WHERE `spell`=100044 AND `area`=7340 AND `quest_start`=38443 AND `quest_end`=42756 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=10;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=100044 AND `area`=7344 AND `quest_start`=37496 AND `quest_end`=37536 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=100044 AND `area`=7357 AND `quest_start`=37690 AND `quest_end`=37733 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=75 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=100044 AND `area`=7359 AND `quest_start`=37855 AND `quest_end`=37957 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=100044 AND `area`=7571 AND `quest_start`=42238 AND `quest_end`=38237 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=8;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=100044 AND `area`=7601 AND `quest_start`=38377 AND `quest_end`=38663 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=100044 AND `area`=7709 AND `quest_start`=39025 AND `quest_end`=39043 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=100044 AND `area`=7728 AND `quest_start`=38910 AND `quest_end`=39321 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=107 WHERE `spell`=100044 AND `area`=7736 AND `quest_start`=39092 AND `quest_end`=39092 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=0;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=100044 AND `area`=7755 AND `quest_start`=38910 AND `quest_end`=39321 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=100044 AND `area`=7761 AND `quest_start`=38691 AND `quest_end`=38718 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=100044 AND `area`=7786 AND `quest_start`=39661 AND `quest_end`=39488 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=100044 AND `area`=7829 AND `quest_start`=39381 AND `quest_end`=39426 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=100044 AND `area`=8040 AND `quest_start`=38286 AND `quest_end`=42213 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;

-- 100616 Quest Invisibility Detection 27 (MOD_INVISIBILITY_DETECT(35)), 1519 Stormwind City
--   while quest 40593 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=100616 AND `area`=1519 AND `quest_start`=40593 AND `quest_end`=40593 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 102395 See Quest Invis 6 (MOD_INVISIBILITY_DETECT(14)), 5736 The Wandering Isle
--   once quest 29419 The Missing Driver is complete/rewarded, while quest 29523 Fanning the Flames is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=102395 AND `area`=5736 AND `quest_start`=29419 AND `quest_end`=29523 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;

-- 102396 See Quest Invis 7 (MOD_INVISIBILITY_DETECT(15)), 5736 The Wandering Isle
--   once quest 29414 The Way of the Tushui is complete/rewarded, while quest 29523 Fanning the Flames is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=102396 AND `area`=5736 AND `quest_start`=29414 AND `quest_end`=29523 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;

-- 102613 Quest Invisibility Detection 11 (MOD_INVISIBILITY_DETECT(19)), 5849 Shrine of Inner-Light
--   once quest 29422 Huo, the Spirit of Fire is rewarded, while quest 29423 The Passion of Shen-zin Su is not taken/complete/failed/rewarded
UPDATE `spell_area` SET `quest_end_status`=99 WHERE `spell`=102613 AND `area`=5849 AND `quest_start`=29422 AND `quest_end`=29423 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=8;

-- 102872 See Quest Invis 4 (MOD_INVISIBILITY_DETECT(12)), 5826 The Singing Pools
--   once quest 29521 The Singing Pools is complete/in progress/rewarded, while quest 29662 Stronger Than Reeds is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=102872 AND `area`=5826 AND `quest_start`=29521 AND `quest_end`=29662 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 105306 Summon Ji Firepaw (SUMMON(65558);REMOVE_AURA;PROC_TRIGGER_SPELL;MOD_DAMAGE_PERCENT_TAKEN), 5831 Fe-Feng Village
--   once quest 29780 Do No Evil is complete/in progress/rewarded, while quest 29784 Balanced Perspective is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=105306 AND `area`=5831 AND `quest_start`=29780 AND `quest_end`=29784 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 105333 Summon Master Shang Xi (SUMMON(56159);DUMMY;REMOVE_AURA), 5829 Ridge of Laughing Winds
--   while quest 29787 Worthy of Passing is in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=105333 AND `area`=5829 AND `quest_start`=29787 AND `quest_end`=29787 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=64;

-- 106623 Summon Master Shang Xi (SUMMON(56686);DUMMY), 5832 The Wood of Staves
--   while quest 29790 Passing Wisdom is in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=106623 AND `area`=5832 AND `quest_start`=29790 AND `quest_end`=29790 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=64;

-- 114735 See Quest Invis 10 (MOD_INVISIBILITY_DETECT(18)), 5736 The Wandering Isle
--   once quest 29419 The Missing Driver is complete/rewarded, while quest 29414 The Way of the Tushui is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=114735 AND `area`=5736 AND `quest_start`=29419 AND `quest_end`=29414 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;

-- 117783 The Healing of Shen-zin Su (ENABLE_ALT_POWER;PERIODIC_DUMMY), 5736 The Wandering Isle
--   while quest 29799 The Healing of Shen-zin Su is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=117783 AND `area`=5736 AND `quest_start`=29799 AND `quest_end`=29799 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 133508 Fel Infusion (ENABLE_ALT_POWER), 7814 Vault of the Wardens
--   while quest 38689 is complete/in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=133508 AND `area`=7814 AND `quest_start`=38689 AND `quest_end`=38689 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=10 AND `quest_end_status`=64;

-- 158228 Of Wolves and Warriors (ACTIVATE_SCENE;KILL_CREDIT;REMOVE_AURA), 6720 Frostfire Ridge
--   while quest 34402 Of Wolves and Warriors is complete/in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=158228 AND `area`=6720 AND `quest_start`=34402 AND `quest_end`=34402 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=10 AND `quest_end_status`=64;

-- 175536 First Time in Garrison (DUMMY), 6720 Frostfire Ridge
--   while quest 34378 Establish Your Garrison is complete
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=175536 AND `area`=6720 AND `quest_start`=34378 AND `quest_end`=34378 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=2 AND `quest_end_status`=64;

-- 178860 Faronaar: Summon Kor'vas Bloodthorn (SUMMON(90474)), 0 any
--   once quest 36920 is rewarded, while quest 37449 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=178860 AND `area`=0 AND `quest_start`=36920 AND `quest_end`=37449 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=66;

-- 179665 Disable ALL Mounts (MOD_FLYING_RESTRICTIONS), 7705 Mardum, the Shattered Abyss
--   while quest 40077 is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=179665 AND `area`=7705 AND `quest_start`=0 AND `quest_end`=40077 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=10 AND `quest_end_status`=64;

-- 186671 Fly to Felsoul Hold (SUMMON(94324);DUMMY;KILL_CREDIT;TRIGGER_SPELL), 7768 Felsoul Hold
--   while quest 39247 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=186671 AND `area`=7768 AND `quest_start`=39247 AND `quest_end`=39247 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 187864 Play Scene (ACTIVATE_SCENE), 7814 Vault of the Wardens
--   while quest 38723 is complete/in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=187864 AND `area`=7814 AND `quest_start`=38723 AND `quest_end`=38723 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=10 AND `quest_end_status`=64;

-- 189062 Burning Sky (SCREEN_EFFECT), 7768 Felsoul Hold
--   while quest 39247 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=189062 AND `area`=7768 AND `quest_start`=39247 AND `quest_end`=39247 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 189182 Totem of Winds (OVERRIDE_SPELLS), 7726 Skyhorn
--   while quest 39318 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=189182 AND `area`=7726 AND `quest_start`=0 AND `quest_end`=39318 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 190370 Summon Jale (SUMMON(96038)), 7786 Lifespring Cavern
--   once quest 39488 is complete/in progress/rewarded, while quest 39498 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=190370 AND `area`=7786 AND `quest_start`=39488 AND `quest_end`=39498 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 190886 Summon Lord Maxwell Tyrosus (SUMMON(92909)), 7502 Dalaran
--   while quest 38710 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=190886 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=38710 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=2 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 191109 Summon Navarrogg (SUMMON(96453)), 7725 Bloodhunt Highland, 7810 Torok's Bluff, 7829 Navarrogg's Refuge
--   once quest 39426 is complete/in progress/rewarded, while quest 40229 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=191109 AND `area`=7725 AND `quest_start`=39426 AND `quest_end`=40229 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=191109 AND `area`=7810 AND `quest_start`=39426 AND `quest_end`=40229 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=191109 AND `area`=7829 AND `quest_start`=39426 AND `quest_end`=40229 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 191649 Demon Hunter Start (SCREEN_EFFECT;DESTROY_ITEM;DESTROY_ITEM;TRIGGER_SPELL;QUEST_COMPLETE;SUMMON_CONVERSATION;MOD_STUN), 7873 Vault of Silence
--   while quest 38669 is not taken
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=191649 AND `area`=7873 AND `quest_start`=38669 AND `quest_end`=38669 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=1 AND `quest_end_status`=64;

-- 191677 The Invasion Begins: Banner Planted Client-Side Scene (ACTIVATE_SCENE), 7705 Mardum, the Shattered Abyss
--   while quest 40077 is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=191677 AND `area`=7705 AND `quest_start`=0 AND `quest_end`=40077 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=10 AND `quest_end_status`=64;

-- 192536 Summon Navarrogg (SUMMON(96286)), 7807 Cave of the Blood Trial
--   once quest 39860 is complete/rewarded, while quest 39381 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=192536 AND `area`=7807 AND `quest_start`=39860 AND `quest_end`=39381 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=66;

-- 193284 Demon Hunter Start (DUMMY), 7873 Vault of Silence
--   while quest 38669 is not taken
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=193284 AND `area`=7873 AND `quest_start`=38669 AND `quest_end`=38669 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=1 AND `quest_end_status`=64;

-- 193525 Start: Demon Hunters - Play Scene (ACTIVATE_SCENE;TRIGGER_SPELL_4), 7705 Mardum, the Shattered Abyss
--   while quest 40077 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=193525 AND `area`=7705 AND `quest_start`=0 AND `quest_end`=40077 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=10 AND `quest_end_status`=74;

-- 193978 Summon Da-Nel (SUMMON(98519)), 7502 Dalaran
--   while quest 12103 DEPRECATED is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=193978 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=12103 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=512 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 195075 Free Kayn & Altruis (SUMMON_CONVERSATION;DUMMY;TRIGGER_SPELL), 7873 Vault of Silence
--   while quest 38672 is complete
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=195075 AND `area`=7873 AND `quest_start`=38672 AND `quest_end`=38672 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=2 AND `quest_end_status`=64;

-- 195286 Summon Kor'vas Bloodthorn (SUMMON(99343)), 7502 Dalaran
--   while quest 39047 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=195286 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=39047 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=2048 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 195356 Mage Order Formation (QUEST_START;DUMMY), 7502 Dalaran
--   while quest 41035 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=195356 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=41035 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=128 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 196338 Draught of Seawalking (WATER_BREATHING;MOD_INCREASE_SWIM_SPEED;UNDERWATER_WALKING;ANIM_REPLACEMENT_SET;MOD_INCREASE_SPEED), 7917 Azuregale Bay
--   while quest 40334 is failed/rewarded
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=196338 AND `area`=7917 AND `quest_start`=0 AND `quest_end`=40334 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=64 AND `quest_end_status`=11;

-- 196344 Draught of Seawalking (DUMMY), 7917 Azuregale Bay
--   while quest 40334 is failed/rewarded
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=196344 AND `area`=7917 AND `quest_start`=0 AND `quest_end`=40334 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;

-- 196908 Summon Snowfeather (SUMMON(100786)), 7502 Dalaran
--   while quest 40384 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=196908 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=40384 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=4 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 199277 Summon Arch Druid Hamuul Runetotem (SUMMON(101061);DUMMY), 7502 Dalaran
--   while quest 40643 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=199277 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=40643 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=1024 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 200023 An Audience With The King (QUEST_START), 7502 Dalaran
--   while quest 40714 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=200023 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=40714 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=32 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 200590 Title Intro: Ursoc's Lair (ACTIVATE_SCENE), 7974 Ursoc's Lair
--   while quest 40647 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=200590 AND `area`=7974 AND `quest_start`=40647 AND `quest_end`=40647 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 201208 Ravenholdt Courier (SUMMON(102018)), 7502 Dalaran
--   while quest 40832 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=201208 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=40832 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=8 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 201964 Start Conversation (SUMMON_CONVERSATION), 7838 Azshara
--   while quest 39983 is in progress
UPDATE `spell_area` SET `quest_end_status`=40 WHERE `spell`=201964 AND `area`=7838 AND `quest_start`=39983 AND `quest_end`=39983 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=67;

-- 202510 Summon Nomi (SUMMON(102546);DUMMY), 7355 Crumbled Palace
--   while quest 40988 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=202510 AND `area`=7355 AND `quest_start`=0 AND `quest_end`=40988 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 202775 Summon Nat Pagle (SUMMON(102639);DUMMY), 7502 Dalaran
--   once quest 40961 is rewarded, while quest 41010 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=202775 AND `area`=7502 AND `quest_start`=40961 AND `quest_end`=41010 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 204860 Summon Risstyn (SUMMON(103506);DUMMY), 7502 Dalaran
--   while quest 40716 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=204860 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=40716 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=256 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 205485 Summon Scout (SUMMON(91558)), 7608 Hrydshal
--   once quest 38342 is complete/in progress/rewarded, while quest 38412 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=205485 AND `area`=7608 AND `quest_start`=38342 AND `quest_end`=38412 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 205487 Summon Scout (SUMMON(92569)), 7608 Hrydshal
--   once quest 38617 is complete/in progress/rewarded, while quest 38618 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=205487 AND `area`=7608 AND `quest_start`=38617 AND `quest_end`=38618 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 207066 Unstable Holy Energy (ENABLE_ALT_POWER;PERIODIC_DUMMY;REMOVE_AURA_2;REMOVE_AURA_2;REMOVE_AURA_2), 4120 The Nexus
--   while quest 41629 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=207066 AND `area`=4120 AND `quest_start`=41629 AND `quest_end`=41629 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=16 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 207457 Riverbend Spirit Journey (SUMMON_CONTROLLER;SCREEN_EFFECT;KILL_CREDIT), 7709 Riverbend, 7714 Bitestone Enclave
--   while quest 41764 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=207457 AND `area`=7709 AND `quest_start`=41764 AND `quest_end`=41764 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=207457 AND `area`=7714 AND `quest_start`=41764 AND `quest_end`=41764 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 207507 Spirit Vision (SUMMON_CONTROLLER;SCREEN_EFFECT;KILL_CREDIT), 7800 Snowblind Mesa, 7828 Understone Breach
--   while quest 41800 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=207507 AND `area`=7800 AND `quest_start`=41800 AND `quest_end`=41800 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=207507 AND `area`=7828 AND `quest_start`=41800 AND `quest_end`=41800 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 207575 Summon Vehicle (SUMMON_CONTROLLER;SCREEN_EFFECT;KILL_CREDIT), 7817 Sepulcher of the Sky, 7818 Candle Rock
--   while quest 41799 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=207575 AND `area`=7817 AND `quest_start`=41799 AND `quest_end`=41799 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=207575 AND `area`=7818 AND `quest_start`=41799 AND `quest_end`=41799 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 207711 Bloodstone (ENABLE_ALT_POWER;PERIODIC_TRIGGER_SPELL), 7646 Felblaze Ingress
--   while quest 39389 is in progress
UPDATE `spell_area` SET `quest_end_status`=40 WHERE `spell`=207711 AND `area`=7646 AND `quest_start`=39389 AND `quest_end`=39389 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=256 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=67;

-- 207842 Play Scene (ACTIVATE_SCENE;QUEST_COMPLETE), 6397 The Clarion Bell
--   while quest 41732 is in progress
UPDATE `spell_area` SET `quest_end_status`=40 WHERE `spell`=207842 AND `area`=6397 AND `quest_start`=41732 AND `quest_end`=41732 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=67;

-- 209289 Farseer Nobundo (SUMMON_CONTROLLER), 8093 The Vortex Pinnacle
--   while quest 41771 is in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=209289 AND `area`=8093 AND `quest_start`=41771 AND `quest_end`=41771 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=64 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=64;

-- 210010 Maintain Boros (SUMMON_CONTROLLER), 8143 Darkstone Isle
--   while quest 41967 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=210010 AND `area`=8143 AND `quest_start`=41967 AND `quest_end`=41967 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=16 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 210443 Muln Earthfury (SUMMON_CONTROLLER), 8145 The Twilight Throne, 8146 Twilight Depths
--   once quest 42068 is rewarded, while quest 42065 is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=210443 AND `area`=8145 AND `quest_start`=42068 AND `quest_end`=42065 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=64 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=210443 AND `area`=8146 AND `quest_start`=42068 AND `quest_end`=42065 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=64 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 210531 Able to Raise Glass (OVERRIDE_SPELLS), 8012 Chamber of Shadows
--   while quest 40950 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=210531 AND `area`=8012 AND `quest_start`=40950 AND `quest_end`=40950 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=8 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 211135 Masquerade (OVERRIDE_SPELLS), 7963 The Grand Promenade, 7970 Evermoon Commons, 8021 Lunastre Estate, 8149 Twilight Vineyards, 8353 Concourse of Destiny, 8383 Artisan's Gallery, 8385 Evermoon Bazaar, 8386 Shimmershade Garden, 8395 Astravar Harbor, 8398 Terrace of Order, 8434 Starcaller Retreat
--   while quest 42079 is failed/rewarded
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=7963 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=7970 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8021 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8149 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8353 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8383 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8385 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8386 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8395 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8398 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;
UPDATE `spell_area` SET `quest_end_status`=96 WHERE `spell`=211135 AND `area`=8434 AND `quest_start`=0 AND `quest_end`=42079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=11;

-- 211691 Unstable Arcane Energy (ENABLE_ALT_POWER;PERIODIC_DUMMY;REMOVE_AURA_2;REMOVE_AURA_2;REMOVE_AURA_2), 4120 The Nexus
--   while quest 42009 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=211691 AND `area`=4120 AND `quest_start`=42009 AND `quest_end`=42009 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=128 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 211867 Tomb of Tyr Destroyed (REMOVE_AURA;TELEPORT_L;SEND_EVENT), 5838 Whispering Forest
--   while quest 42120 is in progress
UPDATE `spell_area` SET `quest_end_status`=105 WHERE `spell`=211867 AND `area`=5838 AND `quest_start`=42120 AND `quest_end`=42120 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=2;

-- 212665 Baron Scaldius (SUMMON_CONTROLLER), 8125 Firelands
--   while quest 41773 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=212665 AND `area`=8125 AND `quest_start`=41773 AND `quest_end`=41773 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=64 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 214758 Boss Reveal Scene: Frost Mage (ACTIVATE_SCENE), 8205 Realm of the Mage Hunter
--   while quest 42479 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=214758 AND `area`=8205 AND `quest_start`=0 AND `quest_end`=42479 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=66;

-- 216443 Summon Eitrigg (SUMMON(93775)), 7502 Dalaran
--   while quest 41052 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=216443 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=41052 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=1 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 217289 Thassarian (SUMMON_CONTROLLER), 8285 Scarlet Monastery
--   once quest 42818 is rewarded, while quest 42824 is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=217289 AND `area`=8285 AND `quest_start`=42818 AND `quest_end`=42824 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 218211 Finna Torbjornsdottir is near (SUMMON_CONTROLLER), 8161 Ulduar
--   while quest 43090 is in progress
UPDATE `spell_area` SET `quest_end_status`=40 WHERE `spell`=218211 AND `area`=8161 AND `quest_start`=43090 AND `quest_end`=43090 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=67;

-- 218216 Ragnvald Drakeborn is near (SUMMON_CONTROLLER), 8161 Ulduar
--   while quest 43090 is in progress
UPDATE `spell_area` SET `quest_end_status`=40 WHERE `spell`=218216 AND `area`=8161 AND `quest_start`=43090 AND `quest_end`=43090 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=67;

-- 218545 Guise of Jergosh (TRANSFORM), 8309 Tol Barad, 8553 Wrynnfall
--   while quest 43153 is in progress
--   while quest 43254 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=218545 AND `area`=8309 AND `quest_start`=43153 AND `quest_end`=43153 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=218545 AND `area`=8553 AND `quest_start`=43254 AND `quest_end`=43254 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 221331 Mariella is Near (SUMMON_CONTROLLER), 4180 New Hearthglen
--   once quest 43386 is rewarded, while quest 43389 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=221331 AND `area`=4180 AND `quest_start`=43386 AND `quest_end`=43389 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=16 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 221385 Wanted: Dead! (SCREEN_EFFECT;PERIODIC_DUMMY;DETECT_AMORE;TRIGGER_SPELL), 1519 Stormwind City
--   once quest 37448 is rewarded, while quest 37689 is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=221385 AND `area`=1519 AND `quest_start`=37448 AND `quest_end`=37689 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=8 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 224244 Return to the Fel Hammer: Asha Ravensong 02 - Summon (SUMMON(112666)), 7581 Dalaran City
--   once quest 41069 is rewarded, while quest 42666 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224244 AND `area`=7581 AND `quest_start`=41069 AND `quest_end`=42666 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=2048 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224250 Summon Danica the Reclaimer (SUMMON(112663)), 7581 Dalaran City
--   once quest 40585 is rewarded, while quest 42597 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224250 AND `area`=7581 AND `quest_start`=40585 AND `quest_end`=42597 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=1 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224263 Summon Snowfeather (SUMMON(113327);DUMMY), 7581 Dalaran City
--   once quest 40959 is rewarded, while quest 44090 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224263 AND `area`=7581 AND `quest_start`=40959 AND `quest_end`=44090 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=4 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224286 Return to the Chamber of Shadows: Valeera Sanguinar 02 - Summon (SUMMON(112679)), 7581 Dalaran City
--   once quest 40997 is rewarded, while quest 43007 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224286 AND `area`=7581 AND `quest_start`=40997 AND `quest_end`=43007 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=8 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224335 Summon Arch Druid Hamuul Runetotem (SUMMON(112689);DUMMY), 7581 Dalaran City
--   once quest 40653 is rewarded, while quest 42516 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224335 AND `area`=7581 AND `quest_start`=40653 AND `quest_end`=42516 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=1024 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224338 Summon Acolyte (SUMMON(112693);DUMMY), 7581 Dalaran City
--   once quest 40824 is rewarded, while quest 44099 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224338 AND `area`=7581 AND `quest_start`=40824 AND `quest_end`=44099 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=256 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224339 Summon Hooded Priest (SUMMON(112695);DUMMY), 7581 Dalaran City
--   once quest 41019 is rewarded, while quest 44100 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224339 AND `area`=7581 AND `quest_start`=41019 AND `quest_end`=44100 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=16 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224344 Summon Da-Nel (SUMMON(112696);DUMMY), 7581 Dalaran City
--   once quest 40795 is rewarded, while quest 42186 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224344 AND `area`=7581 AND `quest_start`=40795 AND `quest_end`=42186 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=512 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 224350 Summon Julia Celeste (SUMMON(112701);DUMMY), 7581 Dalaran City
--   once quest 39756 is rewarded, while quest 42844 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=224350 AND `area`=7581 AND `quest_start`=39756 AND `quest_end`=42844 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=2 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 226201 Summon Khadgar's Head (SUMMON(113686);DUMMY), 7846 The Dreamgrove
--   while quest 44337 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=226201 AND `area`=7846 AND `quest_start`=0 AND `quest_end`=44337 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;

-- 226409 Summon Priest Messenger (SUMMON(101344)), 7502 Dalaran
--   while quest 40705 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=226409 AND `area`=7502 AND `quest_start`=0 AND `quest_end`=40705 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=16 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=0 AND `quest_end_status`=74;

-- 227324 Summon Mackay Firebeard (SUMMON(114274);DUMMY), 7581 Dalaran City
--   once quest 41510 is rewarded, while quest 44544 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=227324 AND `area`=7581 AND `quest_start`=41510 AND `quest_end`=44544 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=64 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 227342 Summon Thalanor (SUMMON(114282);DUMMY), 7581 Dalaran City
--   once quest 39799 is rewarded, while quest 44550 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=227342 AND `area`=7581 AND `quest_start`=39799 AND `quest_end`=44550 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=32 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 231790 Highlord's Judgment (OVERRIDE_SPELLS), 139 Eastern Plaguelands
--   while quest 45143 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=231790 AND `area`=139 AND `quest_start`=45143 AND `quest_end`=45143 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=2 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 232001 Holy Destruction (OVERRIDE_SPELLS), 8519 Crescent Ruins
--   while quest 45149 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=232001 AND `area`=8519 AND `quest_start`=45149 AND `quest_end`=45149 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=2 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 232460 Minerva is Near (SUMMON_CONTROLLER), 7612 Thorim's Peak
--   once quest 44775 is rewarded, while quest 44787 is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=232460 AND `area`=7612 AND `quest_start`=44775 AND `quest_end`=44787 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 233828 Forage (OVERRIDE_SPELLS), 8087 Crimson Thicket
--   while quest 45552 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=233828 AND `area`=8087 AND `quest_start`=45552 AND `quest_end`=45552 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 233853 Eitrigg (SUMMON_CONTROLLER), 8548 Felrage Strand
--   once quest 45632 is complete/rewarded, while quest 46267 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=233853 AND `area`=8548 AND `quest_start`=45632 AND `quest_end`=46267 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;

-- 233854 Lord Darius Crowley (SUMMON_CONTROLLER), 8548 Felrage Strand
--   once quest 45648 is complete/rewarded, while quest 46267 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=233854 AND `area`=8548 AND `quest_start`=45648 AND `quest_end`=46267 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;

-- 236219 Aethas Sunreaver (SUMMON_CONTROLLER), 8543 The Weeping Terrace
--   once quest 45251 is rewarded, while quest 46000 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=236219 AND `area`=8543 AND `quest_start`=45251 AND `quest_end`=46000 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 238702 Thisalee is Near (SUMMON_CONTROLLER), 4990 Shrine of Aviana
--   once quest 44869 is rewarded, while quest 44921 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=238702 AND `area`=4990 AND `quest_start`=44869 AND `quest_end`=44921 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 239119 Thisalee is Near (SUMMON_CONTROLLER), 2363 Stormrage Barrow Dens
--   once quest 44921 is rewarded, while quest 45426 is not taken/complete/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=239119 AND `area`=2363 AND `quest_start`=44921 AND `quest_end`=45426 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=64;

-- 239202 Thisalee is Near (SUMMON_CONTROLLER), 7543 Broken Shore
--   once quest 46674 is rewarded, while quest 45425 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=239202 AND `area`=7543 AND `quest_start`=46674 AND `quest_end`=45425 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=74;

-- 240142 The Doomstone (OVERRIDE_SPELLS), 8577 Cinder Run
--   while quest 45769 is in progress
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=240142 AND `area`=8577 AND `quest_start`=45769 AND `quest_end`=45769 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=8 AND `quest_end_status`=66;

-- 240183 Black Out (SCREEN_EFFECT;MOD_ROOT), 8577 Cinder Run
--   while quest 45769 is complete
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=240183 AND `area`=8577 AND `quest_start`=45769 AND `quest_end`=45769 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=2 AND `quest_end_status`=64;

-- 248273 Summon Lightforged Warframe (SUMMON_CONTROLLER), 9038 Nath'raxas Hold, 9040 Destiny Point, 9044 Court of the Avenger
--   while quest 47992 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=248273 AND `area`=9038 AND `quest_start`=0 AND `quest_end`=47992 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=64 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=248273 AND `area`=9040 AND `quest_start`=0 AND `quest_end`=47992 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=64 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=248273 AND `area`=9044 AND `quest_start`=0 AND `quest_end`=47992 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=64 AND `quest_end_status`=66;

-- 258764 Summon Baine (SUMMON_CONTROLLER), 5345 Thunder Bluff
--   once quest 48067 is complete/in progress/rewarded, while quest 48079 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=258764 AND `area`=5345 AND `quest_start`=48067 AND `quest_end`=48079 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=74;

-- 258930 Summon Alleria (SUMMON_CONTROLLER;FORCE_REACTION), 3433 Ghostlands
--   once quest 49787 is complete/in progress/rewarded, while quest 48962 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=258930 AND `area`=3433 AND `quest_start`=49787 AND `quest_end`=48962 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status`=66;

-- 305013 server-side spell (hotfix), 7705 Mardum, the Shattered Abyss, 8023 The Fel Hammer
--   while quest 60003 is not taken/in progress/failed
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=305013 AND `area`=7705 AND `quest_start`=0 AND `quest_end`=60003 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=66;
UPDATE `spell_area` SET `quest_end_status`=41 WHERE `spell`=305013 AND `area`=8023 AND `quest_start`=0 AND `quest_end`=60003 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=64 AND `quest_end_status`=66;

-- 305081 server-side spell (hotfix), 7928 Shal'Aran, 8025 The Nighthold
--   while quest 45372 is complete/in progress
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=305081 AND `area`=7928 AND `quest_start`=45372 AND `quest_end`=45372 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=74 AND `quest_end_status`=64;
UPDATE `spell_area` SET `quest_end_status`=43 WHERE `spell`=305081 AND `area`=8025 AND `quest_start`=45372 AND `quest_end`=45372 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=0 AND `quest_start_status`=74 AND `quest_end_status`=64;

-- 305283 server-side spell (hotfix), 8548 Felrage Strand
--   once quest 45648 is complete/rewarded, while quest 46267 is not taken/failed
UPDATE `spell_area` SET `quest_end_status`=33 WHERE `spell`=305283 AND `area`=8548 AND `quest_start`=45648 AND `quest_end`=46267 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=66 AND `quest_end_status`=74;
