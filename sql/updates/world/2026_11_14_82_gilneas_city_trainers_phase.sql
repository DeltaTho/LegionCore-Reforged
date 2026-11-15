-- Gilneas City: the rogue, warlock and hunter trainers no longer vanish as the player walks up to them
-- The south edge of the Military District yard is area 4714 (7.3.5 ADT chunk line y=1300): Loren the Fence, Vitus
-- Darkwalker, Huntsman Blake and Baron stand there. The worgen-attack aura (59073, mask 0x2) had only an area-4755 row, so it
-- dropped on that ground and the mask-2 trainers disappeared. Sniff row: 59073 area 4714 from 14099 complete/rewarded until
-- 14159 rewarded (TDB 4.4.2 = 12.1.0).
DELETE FROM `spell_area` WHERE `spell`=59073 AND `area`=4714 AND `quest_start`=14099 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(59073,4714,14099,14159,0,0,0,0,2,1,66,43);
