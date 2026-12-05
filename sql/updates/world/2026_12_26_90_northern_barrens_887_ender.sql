-- Northern Barrens, Ratchet: Southsea Freebooters (887) is handed in to Wharfmaster Dizzywig only.
-- Gazlowe 3391 also ended it; the 7.3.5 quest's completion log says "Return to Wharfmaster Dizzywig in Ratchet" and both
-- TDBs (4.4.2, 12.1) list Dizzywig 3453 as the only ender. Gazlowe still offers the quest; Dizzywig's (3453,887) start
-- and end rows stay.
DELETE FROM `creature_questender` WHERE `id`=3391 AND `quest`=887;
