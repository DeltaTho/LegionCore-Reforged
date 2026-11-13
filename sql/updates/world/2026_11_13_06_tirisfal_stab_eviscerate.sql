-- Deathknell: Stab! asks for the Eviscerate a level-3 rogue learns in 7.3.5
-- Stab! (24967) has a "learn spell" objective (type 5, Player::HasQuestObjectiveComplete -> HasSpell) on 2098, which 7.3.5 renamed
-- Run Through: an Outlaw spell of level 10 (SpecializationSpells spec 260, SpellLevels 10). A new rogue is Assassination (the class's
-- recommended spec, DB2Manager::GetDefaultChrSpecializationForClass) and learns Eviscerate 196819 at level 3 (Player::
-- LearnSpecializationSpells; Subtlety has it too), so the objective could not be met before level 10 and an Outlaw specialization.
-- The quest text ("Reach level 3 to learn Eviscerate") and the frFR objective text ("... apprendre Eviscération") already name it.
-- Overwrites Legion's quest_objectives 256064 ObjectID 2098 -> 196819 (CHANGED in 7.3.5 spell data). The Training Dummy credits both.
UPDATE `quest_objectives` SET `ObjectID` = 196819 WHERE `ID` = 256064 AND `QuestID` = 24967 AND `Type` = 5;
