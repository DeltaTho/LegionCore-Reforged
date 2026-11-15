-- Gilneas City: one Lord Darius Crowley at Greymane Court and one Tobias Mistmantle in the infected stage
-- Legion had a second Crowley 35566 (guid 149745, mask 8) 5 yards from Crowley 35552 at Greymane Court, who took the
-- Never Surrender, Sometimes Retreat (14221) turn-in meant for the cathedral, and a second Tobias 35618 (guid 154598)
-- near the cathedral. The sniff (TDB 4.4.2 = 12.1.0) has only the cathedral Crowley 35566 (Legion 148479, mask 1032) and
-- one Tobias at -1540,1573 (Legion 154597). Neither removed spawn has addon, formation, pool, event, linked-respawn or
-- per-guid SmartAI rows.
DELETE FROM `creature` WHERE `guid`=149745 AND `id`=35566;
DELETE FROM `creature` WHERE `guid`=154598 AND `id`=35618;
