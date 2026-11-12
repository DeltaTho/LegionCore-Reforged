-- The client's login screen fetches its server alert from SERVER_ALERT_URL, and the legal screens load the EULA, terms
-- of service and agreements from the LATEST_*_URL global strings. All six point at launcher.worldofwarcraft.com (a
-- Blizzard host), so every client start contacted Blizzard (seen in a packet capture, 2026-11-12). They now point at
-- 127.0.0.1:1, which refuses at once. Clients apply the hotfix from their cache (Cache\ADB) on the next start.
-- Tags and flags are unchanged; only the text changes.
DELETE FROM `global_strings` WHERE `ID` IN (34344, 34345, 34346, 34347, 34348, 34580);
INSERT INTO `global_strings` (`ID`, `BaseTag`, `TagText`, `Flags`, `VerifiedBuild`) VALUES
(34344, 'LATEST_AGREEMENTS_BETA_URL', 'http://127.0.0.1:1/2.0/legal/en-us/agreements.mpq', 2, 26972),
(34345, 'LATEST_AGREEMENTS_URL', 'http://127.0.0.1:1/legal/agreements.mpq', 2, 26972),
(34346, 'LATEST_EULA_URL', 'http://127.0.0.1:1/legal/eula.htm', 2, 26972),
(34347, 'LATEST_TERMINATION_WITHOUT_NOTICE_URL', 'http://127.0.0.1:1/legal/notice.htm', 2, 26972),
(34348, 'LATEST_TOS_URL', 'http://127.0.0.1:1/legal/tos.htm', 2, 26972),
(34580, 'SERVER_ALERT_URL', 'http://127.0.0.1:1/alert', 2, 26972);

-- 3205218938 = GlobalStrings.db2
DELETE FROM `hotfix_data` WHERE `Id` BETWEEN 9100194 AND 9100199;
INSERT INTO `hotfix_data` (`Id`, `TableHash`, `RecordID`, `Timestamp`, `Deleted`) VALUES
(9100194, 3205218938, 34344, 0, 0),
(9100195, 3205218938, 34345, 0, 0),
(9100196, 3205218938, 34346, 0, 0),
(9100197, 3205218938, 34347, 0, 0),
(9100198, 3205218938, 34348, 0, 0),
(9100199, 3205218938, 34580, 0, 0);

UPDATE `world_legion`.`version` SET `hotfix_cache_id` = `hotfix_cache_id` + 1;
