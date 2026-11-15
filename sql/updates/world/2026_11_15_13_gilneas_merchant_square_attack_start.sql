-- Gilneas City: Merchant Square shows the worgen attack from the moment Lockdown! is handed in
-- Between Lockdown! (14078) rewarded and Something's Amiss (14091) taken the player had no phase aura, so he saw the opening
-- crowd. Sniff row (TDB 4.4.2 = 12.1.0): 59073 in Merchant Square (4756) from 14078 rewarded until 14159 rewarded.
DELETE FROM `spell_area` WHERE `spell`=59073 AND `area`=4756 AND `quest_start`=14078 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(59073,4756,14078,14159,0,0,0,0,2,1,64,43);
