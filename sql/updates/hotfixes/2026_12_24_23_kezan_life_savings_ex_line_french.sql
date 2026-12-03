-- Kezan: Life Savings (14126) - the ex's parting line as Sassy drops you on the yacht, in French.
-- Legion: broadcast_text_locale has only enUS for 49306 (Candy Cane: "We're through, $n! I'm with Chip now.", female text) and
-- 49307 (Chip Endale: "We're through, $n! I'm with Candy now."), so TalkToPlayer falls back to English for a frFR client
-- (DB2Manager::GetBroadcastTextValue).
-- Sourced: the frFR strings of mop_world.broadcast_text_locale (VerifiedBuild 18019, the retail 5.4.8 sniff), same columns
-- (Text / Text1), same no-break space before '!'. INSERT IGNORE: nothing existing is overwritten. Re-runnable.

INSERT IGNORE INTO `broadcast_text_locale` (`ID`, `locale`, `Text_lang`, `Text1_lang`, `VerifiedBuild`) VALUES
(49306, 'frFR', '', 'C''est fini entre nous, $n ! Je suis avec Benji, maintenant.', 26124),
(49307, 'frFR', 'C''est fini entre nous, $n ! Je suis avec Peggy, maintenant.', '', 26124);
