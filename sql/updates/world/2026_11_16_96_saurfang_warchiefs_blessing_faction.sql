-- High Overlord Saurfang 14720 takes Warchief's Blessing 13189 from Horde death knights under Return to Orgrimmar 58551.
-- 58551 (spell_area: from 13165 rewarded until 13189 rewarded) forces Orgrimmar 76 to Unfriendly, and a forced Unfriendly
-- faction refuses interaction (Player::GetNPCIfCanInteractWith). Saurfang was on faction template 125 (Faction Orgrimmar 76),
-- so he would refuse the one hand-in that ends the aura. TDB 12.1.0 and 4.4.2 (retail sniffs) both give him template 1735
-- (Faction 66, the Horde group without reputation), so the forced rank does not reach him, as on retail.
UPDATE `creature_template` SET `faction` = 1735 WHERE `entry` = 14720 AND `faction` = 125;
