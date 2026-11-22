-- Burning Steppes: each faction sees one Keeshan / Troteman / Ariok / Eitrigg, at the hub of its own stage of the story, and
-- never the other faction's. Legion showed every copy to both factions in every quest state (masks 1 / 65535, no PhaseId, no
-- definitions): Eitrigg 48568 (level 85 elite, Orgrimmar, unit_flags 0) stood 10-34 yd from the Alliance's Chiselgrip golems and
-- Troteman 48110 (Stormwind) 6-15 yd from the Horde's, hostile to the other faction (Creature::canStartAttack only refuses
-- IMMUNE_TO_NPC; Unit::_IsValidAttackTarget lets an EnemyGroup faction attack); two Keeshans stood at Morgan's Vigil; Ariok 48561
-- was missing at Chiselgrip and the Horde's Ariok at Flame Crest (48565), the only giver of Assault on Dreadmaul Rock 28454, had no
-- spawn, so the Horde chain stopped there.
-- Windows (sourced: wiki 28184/28426, 28310/28442, 28314/28446, comment on 48568 2011-03-08, MoP dossier S4-staging): Flamestar
-- copy until Chiselgrip is taken; Chiselgrip copies from Chiselgrip rewarded until Morgan's Vigil / Flame Crest is taken; camp
-- copies from Morgan's Vigil / Flame Crest rewarded; Keeshan / Ariok at camp hidden while his follower copy is out.
-- Ours: the encoding; "or while a quest he ends is held" (every hand-in stays reachable); the Chiselgrip pair also stays for a
-- player who has not yet taken Into the Black Tooth Hovel / A Needle in a Hellhole (28239, 28254; Horde 28432, 28427): only the
-- Chiselgrip Keeshan / Eitrigg give them, and nothing before Morgan's Vigil / Flame Crest requires them, so a player who skipped
-- them would have lost their giver for good.
-- Mechanism (Legion, gate ruling R8): zone 46 phase_definitions entries 40-47 add a server phasemask bit (with 0x1) under source-23
-- conditions; the copies' spawns carry that bit alone (they neither see nor are seen by the unphased world). No phase ids (summons
-- would inherit them), flags 0 (the client's phase flags stay as entries 1 / 2 set them). Recalculated on every status change of a
-- named quest (PhaseMgr) and on zone entry. Every quest named in an ElseGroup without a TEAM row is faction-only (AllowableRaces
-- checked), so those groups cannot open a window for the other faction.
-- Mouton Flamestar 47779 (94741) gets the two Flamestar bits as well (1 | 0x10000 | 0x100000): his SmartAI makes the Flamestar
-- Keeshan / Ariok yell at the Done Nothing Wrong hand-in (scope A), and a creature searcher only finds creatures sharing a mask bit
-- with the searcher (CreatureLastSearcher: InSamePhase(i_phaseMask)). He stays visible to everyone (bit 1).
-- Legion rows overwritten: creature.phaseMask of the 8 copies below (1 or 65535 -> the stage bit) and of Mouton 94741 (1 -> 1 |
-- the Flamestar bits); creature_template 48561 minlevel/maxlevel 1 -> 53. Nothing deleted. New: spawns 146969500 (Ariok 48565),
-- 146969501 (Ariok 48561).
SET @F_A_FLAMESTAR := 65536; -- 0x10000
SET @F_A_CHISELGRIP := 131072; -- 0x20000
SET @F_A_VIGIL_KEESHAN := 262144; -- 0x40000
SET @F_A_VIGIL_TROTEMAN := 524288; -- 0x80000
SET @F_H_FLAMESTAR := 1048576; -- 0x100000
SET @F_H_CHISELGRIP := 2097152; -- 0x200000
SET @F_H_CREST_ARIOK := 4194304; -- 0x400000
SET @F_H_CREST_EITRIGG := 8388608; -- 0x800000

DELETE FROM `phase_definitions` WHERE `zoneId` = 46 AND `entry` BETWEEN 40 AND 47;
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(46, 40, @F_A_FLAMESTAR | 1, '', 0, 0, 0, 0, 'Burning Steppes - Flamestar Post - John J. Keeshan 47811 (A): until Chiselgrip 28184 is taken, or while a quest he ends is held'),
(46, 41, @F_A_CHISELGRIP | 1, '', 0, 0, 0, 0, 'Burning Steppes - Chiselgrip - John J. Keeshan 48109, Colonel Troteman 48110 (A): from 28184 rewarded until Morgan''s Vigil 28310 is taken, or while a quest they end is held'),
(46, 42, @F_A_VIGIL_KEESHAN | 1, '', 0, 0, 0, 0, 'Burning Steppes - Morgan''s Vigil - John J. Keeshan 48306 (A): from 28310 rewarded, not while his follower 48346 is out (28314-28316, 28321 held)'),
(46, 43, @F_A_VIGIL_TROTEMAN | 1, '', 0, 0, 0, 0, 'Burning Steppes - Morgan''s Vigil - Colonel Troteman 48307 (A): from 28310 rewarded'),
(46, 44, @F_H_FLAMESTAR | 1, '', 0, 0, 0, 0, 'Burning Steppes - Flamestar Post - Ariok 48559 (H): until Chiselgrip 28426 is taken, or while a quest he ends is held'),
(46, 45, @F_H_CHISELGRIP | 1, '', 0, 0, 0, 0, 'Burning Steppes - Chiselgrip - Eitrigg 48568 (H): from 28426 rewarded until Flame Crest 28442 is taken, or while a quest he ends is held'),
(46, 46, @F_H_CREST_ARIOK | 1, '', 0, 0, 0, 0, 'Burning Steppes - Flame Crest - Ariok 48565 (H): from 28442 rewarded, not while his follower 48567 is out (28446-28448, 28455 held)'),
(46, 47, @F_H_CREST_EITRIGG | 1, '', 0, 0, 0, 0, 'Burning Steppes - Flame Crest - Eitrigg 48569 (H): from 28442 rewarded');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 46 AND `SourceEntry` BETWEEN 40 AND 47;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 46, 40, 0, 0, 6, 0, 469, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - Alliance'),
(23, 46, 40, 0, 0, 14, 0, 28184, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - 28184 not taken'),
(23, 46, 40, 0, 1, 9, 0, 28174, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28174 taken (incomplete)'),
(23, 46, 40, 0, 2, 28, 0, 28174, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28174 complete'),
(23, 46, 40, 0, 3, 9, 0, 28177, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28177 taken (incomplete)'),
(23, 46, 40, 0, 4, 28, 0, 28177, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28177 complete'),
(23, 46, 40, 0, 5, 9, 0, 28178, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28178 taken (incomplete)'),
(23, 46, 40, 0, 6, 28, 0, 28178, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28178 complete'),
(23, 46, 40, 0, 7, 9, 0, 28179, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28179 taken (incomplete)'),
(23, 46, 40, 0, 8, 28, 0, 28179, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28179 complete'),
(23, 46, 40, 0, 9, 9, 0, 28183, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28183 taken (incomplete)'),
(23, 46, 40, 0, 10, 28, 0, 28183, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28183 complete'),
(23, 46, 40, 0, 11, 9, 0, 28416, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28416 taken (incomplete)'),
(23, 46, 40, 0, 12, 28, 0, 28416, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28416 complete'),
(23, 46, 40, 0, 13, 9, 0, 28666, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28666 taken (incomplete)'),
(23, 46, 40, 0, 14, 28, 0, 28666, 0, 0, 0, 0, '', 'Burning Steppes staging 40 - or 28666 complete'),
(23, 46, 41, 0, 0, 6, 0, 469, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - Alliance'),
(23, 46, 41, 0, 0, 8, 0, 28184, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - 28184 rewarded'),
(23, 46, 41, 0, 0, 14, 0, 28310, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - 28310 not taken'),
(23, 46, 41, 0, 1, 9, 0, 28202, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28202 taken (incomplete)'),
(23, 46, 41, 0, 2, 28, 0, 28202, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28202 complete'),
(23, 46, 41, 0, 3, 9, 0, 28203, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28203 taken (incomplete)'),
(23, 46, 41, 0, 4, 28, 0, 28203, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28203 complete'),
(23, 46, 41, 0, 5, 9, 0, 28204, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28204 taken (incomplete)'),
(23, 46, 41, 0, 6, 28, 0, 28204, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28204 complete'),
(23, 46, 41, 0, 7, 9, 0, 28205, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28205 taken (incomplete)'),
(23, 46, 41, 0, 8, 28, 0, 28205, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28205 complete'),
(23, 46, 41, 0, 9, 9, 0, 28246, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28246 taken (incomplete)'),
(23, 46, 41, 0, 10, 28, 0, 28246, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28246 complete'),
(23, 46, 41, 0, 11, 9, 0, 28253, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28253 taken (incomplete)'),
(23, 46, 41, 0, 12, 28, 0, 28253, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28253 complete'),
(23, 46, 41, 0, 13, 9, 0, 28279, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28279 taken (incomplete)'),
(23, 46, 41, 0, 14, 28, 0, 28279, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28279 complete'),
(23, 46, 41, 0, 15, 9, 0, 28286, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28286 taken (incomplete)'),
(23, 46, 41, 0, 16, 28, 0, 28286, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or 28286 complete'),
(23, 46, 41, 0, 17, 6, 0, 469, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or Alliance'),
(23, 46, 41, 0, 17, 8, 0, 28184, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - and 28184 rewarded'),
(23, 46, 41, 0, 17, 14, 0, 28239, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - and Into the Black Tooth Hovel 28239 not taken (Keeshan its only giver)'),
(23, 46, 41, 0, 18, 6, 0, 469, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - or Alliance'),
(23, 46, 41, 0, 18, 8, 0, 28184, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - and 28184 rewarded'),
(23, 46, 41, 0, 18, 14, 0, 28254, 0, 0, 0, 0, '', 'Burning Steppes staging 41 - and A Needle in a Hellhole 28254 not taken (Keeshan its only giver)'),
(23, 46, 42, 0, 0, 6, 0, 469, 0, 0, 0, 0, '', 'Burning Steppes staging 42 - Alliance'),
(23, 46, 42, 0, 0, 8, 0, 28310, 0, 0, 0, 0, '', 'Burning Steppes staging 42 - 28310 rewarded'),
(23, 46, 42, 0, 0, 9, 0, 28314, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28314 NOT taken (incomplete)'),
(23, 46, 42, 0, 0, 28, 0, 28314, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28314 NOT complete'),
(23, 46, 42, 0, 0, 9, 0, 28315, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28315 NOT taken (incomplete)'),
(23, 46, 42, 0, 0, 28, 0, 28315, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28315 NOT complete'),
(23, 46, 42, 0, 0, 9, 0, 28316, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28316 NOT taken (incomplete)'),
(23, 46, 42, 0, 0, 28, 0, 28316, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28316 NOT complete'),
(23, 46, 42, 0, 0, 9, 0, 28321, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28321 NOT taken (incomplete)'),
(23, 46, 42, 0, 0, 28, 0, 28321, 0, 0, 1, 0, '', 'Burning Steppes staging 42 - 28321 NOT complete'),
(23, 46, 43, 0, 0, 6, 0, 469, 0, 0, 0, 0, '', 'Burning Steppes staging 43 - Alliance'),
(23, 46, 43, 0, 0, 8, 0, 28310, 0, 0, 0, 0, '', 'Burning Steppes staging 43 - 28310 rewarded'),
(23, 46, 44, 0, 0, 6, 0, 67, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - Horde'),
(23, 46, 44, 0, 0, 14, 0, 28426, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - 28426 not taken'),
(23, 46, 44, 0, 1, 9, 0, 28418, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28418 taken (incomplete)'),
(23, 46, 44, 0, 2, 28, 0, 28418, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28418 complete'),
(23, 46, 44, 0, 3, 9, 0, 28419, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28419 taken (incomplete)'),
(23, 46, 44, 0, 4, 28, 0, 28419, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28419 complete'),
(23, 46, 44, 0, 5, 9, 0, 28420, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28420 taken (incomplete)'),
(23, 46, 44, 0, 6, 28, 0, 28420, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28420 complete'),
(23, 46, 44, 0, 7, 9, 0, 28421, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28421 taken (incomplete)'),
(23, 46, 44, 0, 8, 28, 0, 28421, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28421 complete'),
(23, 46, 44, 0, 9, 9, 0, 28425, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28425 taken (incomplete)'),
(23, 46, 44, 0, 10, 28, 0, 28425, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28425 complete'),
(23, 46, 44, 0, 11, 9, 0, 28667, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28667 taken (incomplete)'),
(23, 46, 44, 0, 12, 28, 0, 28667, 0, 0, 0, 0, '', 'Burning Steppes staging 44 - or 28667 complete'),
(23, 46, 45, 0, 0, 6, 0, 67, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - Horde'),
(23, 46, 45, 0, 0, 8, 0, 28426, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - 28426 rewarded'),
(23, 46, 45, 0, 0, 14, 0, 28442, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - 28442 not taken'),
(23, 46, 45, 0, 1, 9, 0, 28428, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28428 taken (incomplete)'),
(23, 46, 45, 0, 2, 28, 0, 28428, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28428 complete'),
(23, 46, 45, 0, 3, 9, 0, 28429, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28429 taken (incomplete)'),
(23, 46, 45, 0, 4, 28, 0, 28429, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28429 complete'),
(23, 46, 45, 0, 5, 9, 0, 28430, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28430 taken (incomplete)'),
(23, 46, 45, 0, 6, 28, 0, 28430, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28430 complete'),
(23, 46, 45, 0, 7, 9, 0, 28431, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28431 taken (incomplete)'),
(23, 46, 45, 0, 8, 28, 0, 28431, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28431 complete'),
(23, 46, 45, 0, 9, 9, 0, 28434, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28434 taken (incomplete)'),
(23, 46, 45, 0, 10, 28, 0, 28434, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28434 complete'),
(23, 46, 45, 0, 11, 9, 0, 28436, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28436 taken (incomplete)'),
(23, 46, 45, 0, 12, 28, 0, 28436, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28436 complete'),
(23, 46, 45, 0, 13, 9, 0, 28440, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28440 taken (incomplete)'),
(23, 46, 45, 0, 14, 28, 0, 28440, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28440 complete'),
(23, 46, 45, 0, 15, 9, 0, 28441, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28441 taken (incomplete)'),
(23, 46, 45, 0, 16, 28, 0, 28441, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or 28441 complete'),
(23, 46, 45, 0, 17, 6, 0, 67, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or Horde'),
(23, 46, 45, 0, 17, 8, 0, 28426, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - and 28426 rewarded'),
(23, 46, 45, 0, 17, 14, 0, 28432, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - and Into the Black Tooth Hovel 28432 not taken (Eitrigg its only giver)'),
(23, 46, 45, 0, 18, 6, 0, 67, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - or Horde'),
(23, 46, 45, 0, 18, 8, 0, 28426, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - and 28426 rewarded'),
(23, 46, 45, 0, 18, 14, 0, 28427, 0, 0, 0, 0, '', 'Burning Steppes staging 45 - and A Needle in a Hellhole 28427 not taken (Eitrigg its only giver)'),
(23, 46, 46, 0, 0, 6, 0, 67, 0, 0, 0, 0, '', 'Burning Steppes staging 46 - Horde'),
(23, 46, 46, 0, 0, 8, 0, 28442, 0, 0, 0, 0, '', 'Burning Steppes staging 46 - 28442 rewarded'),
(23, 46, 46, 0, 0, 9, 0, 28446, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28446 NOT taken (incomplete)'),
(23, 46, 46, 0, 0, 28, 0, 28446, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28446 NOT complete'),
(23, 46, 46, 0, 0, 9, 0, 28447, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28447 NOT taken (incomplete)'),
(23, 46, 46, 0, 0, 28, 0, 28447, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28447 NOT complete'),
(23, 46, 46, 0, 0, 9, 0, 28448, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28448 NOT taken (incomplete)'),
(23, 46, 46, 0, 0, 28, 0, 28448, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28448 NOT complete'),
(23, 46, 46, 0, 0, 9, 0, 28455, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28455 NOT taken (incomplete)'),
(23, 46, 46, 0, 0, 28, 0, 28455, 0, 0, 1, 0, '', 'Burning Steppes staging 46 - 28455 NOT complete'),
(23, 46, 47, 0, 0, 6, 0, 67, 0, 0, 0, 0, '', 'Burning Steppes staging 47 - Horde'),
(23, 46, 47, 0, 0, 8, 0, 28442, 0, 0, 0, 0, '', 'Burning Steppes staging 47 - 28442 rewarded');

UPDATE `creature` SET `phaseMask` = @F_A_FLAMESTAR WHERE `guid` = 250310 AND `id` = 47811; -- John J. Keeshan, Flamestar Post (was 65535)
UPDATE `creature` SET `phaseMask` = @F_A_CHISELGRIP WHERE `guid` = 388148 AND `id` = 48109; -- John J. Keeshan, Chiselgrip (was 1)
UPDATE `creature` SET `phaseMask` = @F_A_CHISELGRIP WHERE `guid` = 257014 AND `id` = 48110; -- Colonel Troteman, Chiselgrip (was 1)
UPDATE `creature` SET `phaseMask` = @F_A_VIGIL_KEESHAN WHERE `guid` = 95630 AND `id` = 48306; -- John J. Keeshan, Morgan's Vigil (was 1)
UPDATE `creature` SET `phaseMask` = @F_A_VIGIL_TROTEMAN WHERE `guid` = 95629 AND `id` = 48307; -- Colonel Troteman, Morgan's Vigil (was 1)
UPDATE `creature` SET `phaseMask` = @F_H_FLAMESTAR WHERE `guid` = 250340 AND `id` = 48559; -- Ariok, Flamestar Post (was 65535)
UPDATE `creature` SET `phaseMask` = @F_H_CHISELGRIP WHERE `guid` = 250341 AND `id` = 48568; -- Eitrigg, Chiselgrip (was 65535)
UPDATE `creature` SET `phaseMask` = @F_H_CREST_EITRIGG WHERE `guid` = 257114 AND `id` = 48569; -- Eitrigg, Flame Crest (was 1)
UPDATE `creature` SET `phaseMask` = 1 | @F_A_FLAMESTAR | @F_H_FLAMESTAR WHERE `guid` = 94741 AND `id` = 47779; -- Mouton Flamestar, Flamestar Post (was 1): his searches must find the Flamestar Keeshan / Ariok

-- Ariok 48565 (camp copy at Flame Crest; starts 28446-28448 and 28454): Legion's spot of the static Ariok 03 (234655), which
-- the followers' commit (_67) removes; 300 s as the zone's other copies. Not sniffed (no Horde sniff in either TDB); MoP stands him 1.8 yd away.
-- Ariok 48561 at Chiselgrip, speaking with Eitrigg (wiki 28426 notes: "After turning in, Ariok can be found west of
-- Oreknuckle's position, speaking with Eitrigg!"): Legion has no spawn. Placed 2.5 yd in front of Legion's Eitrigg 250341,
-- facing him (ours; MoP's LoA spawn stood 2.8 yd from its Eitrigg). No quests, no menu. Template level 1 -> 53 (TDB 4.4.2;
-- Legion's own 48559 / 48565 Arioks are 53).
UPDATE `creature_template` SET `minlevel` = 53, `maxlevel` = 53 WHERE `entry` = 48561;
DELETE FROM `creature` WHERE `guid` IN (146969500, 146969501);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, `AiID`, `MovementID`, `MeleeID`, `isActive`, `skipClone`, `personal_size`, `isTeemingSpawn`, `unit_flags3`) VALUES
(146969500, 48565, 0, 46, 251, 1, @F_H_CREST_ARIOK, '', 0, 0, -7503.44, -2191.18, 165.276, 1.71975, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(146969501, 48561, 0, 46, 5654, 1, @F_H_CHISELGRIP, '', 0, 0, -7920.47, -1870.30, 132.581, 0.848, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
