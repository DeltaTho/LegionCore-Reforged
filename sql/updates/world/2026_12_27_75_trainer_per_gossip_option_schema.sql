-- B10 (bug-fix session 2026-12-06): trainer spell lists of their own, opened per gossip option.
-- Until now a creature had one flat npc_trainer list and every gossip trainer option opened all of it. These tables follow
-- TrinityCore: `trainer` and `trainer_spell` as in its 7.3.5 branch, the option mapping as its later `creature_trainer`
-- (creature, menu, option -> trainer) instead of 7.3.5's `gossip_menu_option_trainer` (menu, option -> trainer), because
-- gossip menus are shared between creatures (menu 12186 is Whittler Dewei's 57620) and the TDB data comes in that form.
-- `trainer_spell` has no ReqAbility1-3: the core derives the required spells from the spell chain, as for npc_trainer.
-- A creature without creature_trainer rows keeps its npc_trainer list unchanged. New tables only; nothing existing is altered.

CREATE TABLE IF NOT EXISTS `trainer` (
  `Id` int unsigned NOT NULL DEFAULT '0',
  `Type` tinyint unsigned NOT NULL DEFAULT '2' COMMENT '0 class, 1 mounts, 2 tradeskills, 3 pets (TrainerType)',
  `Greeting` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `VerifiedBuild` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `trainer_spell` (
  `TrainerId` int unsigned NOT NULL DEFAULT '0',
  `SpellId` int unsigned NOT NULL DEFAULT '0',
  `MoneyCost` int unsigned NOT NULL DEFAULT '0',
  `ReqSkillLine` smallint unsigned NOT NULL DEFAULT '0',
  `ReqSkillRank` smallint unsigned NOT NULL DEFAULT '0',
  `ReqLevel` tinyint unsigned NOT NULL DEFAULT '0',
  `VerifiedBuild` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`TrainerId`,`SpellId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `creature_trainer` (
  `CreatureID` int unsigned NOT NULL DEFAULT '0',
  `TrainerID` int unsigned NOT NULL DEFAULT '0',
  `MenuID` int unsigned NOT NULL DEFAULT '0',
  `OptionID` int unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`CreatureID`,`MenuID`,`OptionID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
