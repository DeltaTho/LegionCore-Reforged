-- Gathering nodes (GameObject type 50) cast their Data14 (gatheringNode.spell) on the looter (Player::SendLoot). 31 templates in
-- this database are old chests turned into gathering nodes with the chest's fields left in place: their Data14 holds the chest's
-- value there (24982, 19676, 25055, 37379, 42231, 23645), which as a spell would hit the player with Remove Trick or Treat, Tame
-- Snow Leopard, Arcane Bolt, Flameshadow, Hourglass Sand or a missing spell. Looting them never reached that code before, as a
-- quest node could not be clicked (GameObject::ActivateToQuest had no gathering-node case; it has now). The real 7.x node spells
-- (the Herbalism/Mining Trap spells, Hidden Wyrmtongue Cache Looted, Astral Glory) stay.
-- Among them the quest herbs Bathran's Hair 17282, Mana Berry Bush 186729, Frostberry Bush 188113, Ruby Lilac 188489, Stonebloom
-- 202702, Thorny Stankroot 205538, Frostblossom 228991, Witchbane 186423, Bloodspore Carpel 187902, Muddlecap Fungus 190399 and
-- Prickly Nopal 225596.
UPDATE `gameobject_template` SET `Data14` = 0 WHERE `type` = 50 AND `Data14` IN (24982, 19676, 25055, 37379, 42231, 23645);
