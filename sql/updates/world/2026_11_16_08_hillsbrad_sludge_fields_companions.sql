-- Hillsbrad Foothills, the Sludge Fields: Master Apothecary Lydon 48020 and Johnny Awesome 48021 go with the player from Freedom
-- for Lydon (28209) until A Blight Upon the Land (28237) is turned in, Lydon only until Stillwater's head is taken, Johnny also
-- while Do it for Twinkles (28231) is in the log (warcraft.wiki.gg: "Upon completion, Lydon and Johnny accompany the player";
-- Wowhead comments on Protocol and A Blight Upon the Land). Legion summoned them by casting Summon Lydon/Summon Johnny
-- (89295/89296) straight from spell_area in the Sludge Fields, guarded by UWOW's conditions 17 (the cast fails while any living
-- Lydon/Johnny is within 35 yd of the caster): a re-entry added another pair whenever the old one was more than 35 yd away
-- (nothing removed the earlier guardians), a dead or lost companion never came back until the player left and re-entered, and
-- Stillwater's death (48080 ids 7-8) and the Blight turn-in (47900 ids 1-2) despawned both at once - so a player who killed
-- Stillwater before handing in Do it for Twinkles, whose only ender is the companion Johnny, could not hand it in.
-- Now Sludge Field Summon Controller 89292 (its own area group 2831 = the Sludge Fields 286 in 7.3.5) is the spell_area aura (MoP
-- 2026_11_03_50), and spell_hillsbrad_sludge_field_summon_controller (C++, after Silverpine's Battlefront Summon Master Aura)
-- summons the player's own pair through 89295/89296, replaces a dead or far one every 5 s, lets Lydon go once Stillwater's head is
-- taken (the lab Lydon 47900 of phase 5003 then takes it), keeps Johnny while 28231 is open and dismisses them when the aura goes.
-- Legion's SmartAI of 48020/48021 stays: Lydon's shields, Johnny's shots, Johnny at Twinkles' grave (event object 2602), their parts
-- in Burnside's and Stillwater's scenes. The quest bounds are MoP's (ours: no source has spell_area for these spells).
-- Johnny's "You're not leaving me to rot in this place! Take me with you!" is said by the controller to the player alone, once,
-- when Freedom for Lydon is turned in and Protocol not yet taken (MoP: at the 28209 turn-in), instead of to everyone around on
-- every new Johnny (48021 id 0, JUST_SUMMONED).
-- Removes Legion rows: spell_area 89295/89296 in area 286 (the controller casts them now); conditions 17/0/89295 and 17/0/89296
-- (CONDITION_NEAR_CREATURE 48020/48021 35 yd, negated: UWOW's guard against those re-entry doubles; the nearest-creature search
-- does not ask whose companion it is, so a player within 35 yd of another player's pair could get none, and the controller checks
-- the player's own summons itself); smart_scripts 48080 ids 7-8 and 47900 ids 1-2 (they despawned the companions behind the
-- controller's back; it dismisses them when the aura goes); smart_scripts 48021 id 0 (the public line on every summon, see
-- above; creature_text 48021 group 0 stays and is used). 48020/48021 id 8 (despawn on data 0 2) stay: nothing sends that data
-- any more.
DELETE FROM `spell_area` WHERE `spell` IN (89295,89296) AND `area`=286;
DELETE FROM `spell_area` WHERE `spell`=89292 AND `area`=286;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(89292,286,28209,28237,0,0,0,0,2,1,64,11),
(89292,286,28231,0,0,0,0,0,2,1,10,0);

DELETE FROM `spell_script_names` WHERE `spell_id`=89292 AND `ScriptName`='spell_hillsbrad_sludge_field_summon_controller';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(89292,'spell_hillsbrad_sludge_field_summon_controller');

DELETE FROM `smart_scripts` WHERE `entryorguid`=48080 AND `source_type`=0 AND `id` IN (7,8);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47900 AND `source_type`=0 AND `id` IN (1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48021 AND `source_type`=0 AND `id`=0 AND `event_type`=54;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry` IN (89295,89296) AND `ConditionTypeOrReference`=29;
