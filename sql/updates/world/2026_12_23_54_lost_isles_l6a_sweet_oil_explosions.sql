-- Lost Isles L6a (triage draft, lands only with the C++ of event brief E-2): Good-bye, Sweet Oil 25207 - pressing the Big Red
-- Button sets the KTC oil platform off. Port/adapt of MoP.
-- Sourced: DB2 73888 "Good-bye, Sweet Oil: Summon Explosion Controller Bunny" (SUMMON 39383 at the caster + KILL_CREDIT 39393),
-- 73904 / 73890 / 73891 "Explosions 01-03" (dummies at DEST_NEARBY_ENTRY, range 50000); comment 2011-01-20 [+2]. Legion: the
-- button (205061, type 22, spell 73892 -> 73900 credit) works; nothing casts 73888 or the explosions.
-- Trigger (adapted): a SpellScript on the button's own spell 73892 (cast by the player in GameObject::Use, SPELLCASTER branch)
-- instead of MoP's GOSSIP_HELLO SmartAI, which Legion's SmartGameObjectAI only gets from CMSG_GAMEOBJ_REPORT_USE.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (73892, 73904, 73890, 73891);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73892, 'spell_lost_isles_big_red_button'),
(73904, 'spell_lost_isles_sweet_oil_explosion'),
(73890, 'spell_lost_isles_sweet_oil_explosion'),
(73891, 'spell_lost_isles_sweet_oil_explosion');
UPDATE `creature_template` SET `ScriptName` = 'npc_lost_isles_sweet_oil_explosion_controller' WHERE `entry` = 39383 AND `ScriptName` = '';
-- The explosions' nearby search finds a gigantic bunny 39375 (14 on the platform, mask 32768); the spell script then picks
-- one at random (the search alone always returns the closest).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (73904, 73890, 73891);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,73904,0,0,31,0,3,39375,0,0,0,'','Good-bye, Sweet Oil: Explosions 01 - at a gigantic bunny on the KTC oil platform'),
(13,1,73890,0,0,31,0,3,39375,0,0,0,'','Good-bye, Sweet Oil: Explosions 02 - at a gigantic bunny on the KTC oil platform'),
(13,1,73891,0,0,31,0,3,39375,0,0,0,'','Good-bye, Sweet Oil: Explosions 03 - at a gigantic bunny on the KTC oil platform');
