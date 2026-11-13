-- Death knight start: the Scarlet disguise and the Chapter III / Chapter V phases end when their end quest is rewarded
-- UWOW wrote these 5 rows with quest_end_status 32 ("never ends" in its old reading); 2026_11_13_20 kept that meaning (75).
-- mop_world (TrinityCore convention) ends them when quest_end is rewarded: 11 = not taken/complete/in progress.
-- Each UPDATE matches the full row and its status before (32 before 2026_11_13_20, 75 after), so a re-run changes nothing.

-- 53081 Scarlet Crusade Disguise in King's Harbor and Scarlet Overlook: from A Meeting With Fate 12755 until The Scarlet Onslaught Emerges 12756 is rewarded
UPDATE `spell_area` SET `quest_end_status`=11 WHERE `spell`=53081 AND `area`=4359 AND `quest_start`=12755 AND `quest_end`=12756 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status` IN (32,75);
UPDATE `spell_area` SET `quest_end_status`=11 WHERE `spell`=53081 AND `area`=4360 AND `quest_start`=12755 AND `quest_end`=12756 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status` IN (32,75);

-- 53107 Chapter III phase in the Scarlet Enclave: from Scarlet Armies Approach... 12757 until An End To All Things... 12779 is rewarded
UPDATE `spell_area` SET `quest_end_status`=11 WHERE `spell`=53107 AND `area`=4298 AND `quest_start`=12757 AND `quest_end`=12779 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status` IN (32,75);

-- 58354 Chapter V phase in Acherus: from Taking Back Acherus 13165 until Where Kings Walk 13188 (Alliance) / Warchief's Blessing 13189 (Horde) is rewarded
UPDATE `spell_area` SET `quest_end_status`=11 WHERE `spell`=58354 AND `area`=4281 AND `quest_start`=13165 AND `quest_end`=13188 AND `aura_spell`=0 AND `racemask`=2098253 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status` IN (32,75);
UPDATE `spell_area` SET `quest_end_status`=11 WHERE `spell`=58354 AND `area`=4281 AND `quest_start`=13165 AND `quest_end`=13189 AND `aura_spell`=0 AND `racemask`=946 AND `classmask`=0 AND `active_event`=0 AND `gender`=2 AND `autocast`=1 AND `quest_start_status`=74 AND `quest_end_status` IN (32,75);
