-- Eastern Plaguelands (zone 139): dormant SmartAI templates (internal notes ported-zones-ek.md).
--   12636 Georgia (Light's Hope bat handler)  ENABLE      rows = MoP: on aggro two Enraged Felbats 9521 and "Guards!" (text 0,
--                                                         BT 4583, already in Legion). TDB 12.1 casts 14252, which is not in
--                                                         7.3.5: the direct summon is the 7.3.5 form. Faction 2070 is
--                                                         reputation-based (Argent Crusade), so a player can attack her.
--   16256 Jessica Chambers (innkeeper)      ENABLE      rows = TDB 12.1: menu 7173 option 0 "Trick or Treat!" -> close,
--                                                         player casts 24751. Legion's 62 other innkeepers with this pair
--                                                         already run it; the option is gated on Hallow's End (event 12).
--   110768 Image of Kalec                   FIX+ENABLE  accept of 43496 talked group 0, which does not exist; Legion's
--                                                         line for it ("I will meet you at the repose shortly...", BT
--                                                         118904) is group 3. 12 spawns (Broken Isles + one in EPL).
--   29480 Grimwing / 37888 Frax Bucketdrop  LEAVE       on-aggro mounts nobody can trigger (Frax faction 35 is friendly to
--                                                         both teams; Grimwing stands in Acherus); the second summon (a
--                                                         wyvern) is not in TDB.
--   28490 Disciple of Frost / 28488 Coldwraith  LEAVE   combat rows only; neither is hostile to players or to each other
--                                                         (2082 / 2050), so they never fight; TDB's frost demo is driven by
--                                                         Amal'thazad rows Legion lacks. Row 1 of 28490 casts Howling Blast
--                                                         at SELF (would hit the caster).
--   54638 Generic Bunny                     LEAVE       313 spawns world-wide with Draenor/Broken Isles rows; EPL's two are
--                                                         paladin class-hall triggers.
-- Guarded: the row by key (DELETE + INSERT), AIName only when '' and no ScriptName.

DELETE FROM `smart_scripts` WHERE `entryorguid` = 110768 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`,
  `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`,
  `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`,
  `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(110768, 0, 0, 0, '', 19, 0, 100, 0, 43496, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Image of Kalec - On Quest ''The Power Within'' Accepted - Say Line 3');

UPDATE `creature_template` SET `AIName` = 'SmartAI'
WHERE `entry` IN (12636, 16256, 110768) AND `AIName` = '' AND `ScriptName` = '';
