-- Badlands, Tomb of the Watchers: the two slabs offer Ancient Protectors and The Titans' Trove again after an abandon.
--
-- Legion before: Ancient Protectors 27793 / 27887 and The Titans' Trove 27912 / 27913 come by themselves (RewardNextQuest +
--   auto-accept at the log hand-in of the previous quest). Ancient Protectors is also offered by Lead Prospector Durdin 46760 /
--   Bloodwatcher 46757, but The Titans' Trove by nobody: a player who abandons it can never take it again, so the Trove of the
--   Watchers stays shut to him (it opens only for a quest there) and Return to Blam and the whole Rhea arc are lost on that
--   character.
-- What the player sees now: the Stone Slab 206335 and the Marble Slab 206336 also list Ancient Protectors and The Titans' Trove,
--   each only when it can be taken: the quests' own prerequisites keep them from being offered early (27793 / 27887 need both
--   Games of the faction, negative ExclusiveGroup of this section's quest-gate commit; 27912 needs 27793 rewarded, 27913 needs
--   27887; AllowableRaces keeps each faction's copy to its faction), and a quest already in the log or rewarded is not offered.
--   So in practice the slabs offer them only after an abandon. No conditions rows are needed.
-- Source: MoP's world data (mop_world gameobject_queststarter 206335 / 206336 x 27793, 27887, 27912, 27913, from the MoP project's
--   initial import 068b9232, not a Badlands fix; neither TDB has them: ours as a fallback, as on MoP, where the test sheet lists
--   "also offered by ... the slabs").
-- Legion rows overwritten: none (Legion has no starter rows for these quests on these objects).

DELETE FROM `gameobject_queststarter` WHERE `id` IN (206335, 206336) AND `quest` IN (27793, 27887, 27912, 27913);
INSERT INTO `gameobject_queststarter` (`id`, `quest`) VALUES
(206335, 27793), (206335, 27887), (206335, 27912), (206335, 27913),
(206336, 27793), (206336, 27887), (206336, 27912), (206336, 27913);
