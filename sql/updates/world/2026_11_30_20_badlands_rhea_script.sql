-- Rhea's Camp: Rhea 46654 says her lines, and credits Rhea Revealed 27769 seven seconds after the accept, per player.
--
-- npc_badlands_rhea (zone_badlands_rhea.cpp) derives from SmartAI, so Legion's row 0 (Lifting the Veil 27770 accepted -> summon
-- the captive Nyxondra 46658 for 15 s, whose own rows put her prison bubble 87169 on and credit the players within 50 yd) keeps
-- running unchanged. The script adds:
-- - Lifting the Veil accepted: "I will now remove the fog from your eyes.  Behold, our captive." (group 0, BT 46757: in Legion's
--   creature_text since UWOW, never said).
-- - Rhea Revealed accepted: "Deathwing's madness overcomes him ..." (group 1, BT 46758: likewise never said), and 7 s later the
--   kill credit 46654 for that player (one timer per player). Before this nothing could credit 27769 (2026_11_30_19).
-- - Every 2 s, a player within 30 yd who sees her and holds 27769 or 27770 incomplete with no timer running gets the line and the
--   timer (27770: a bubble Nyxondra), so a quest taken by a party share or a credit lost to a relog completes at her.
-- Sourced: the lines (wiki 27769 / 27770 notes; BT 46757 / 46758 with emote 5), the reveal; MoP's 7 s.
-- Ours (as MoP 351563d3 / ce6bb1a8): the per-player timers, the 30 yd scan; lines sent to the player only (TalkToPlayer:
--   Rhea is quest-invisible to everyone outside her window).
-- Ported-From: MoP 5.4.8 351563d3 "Scripts/Badlands: Credit everyone who takes Rhea Revealed at once"
-- Ported-From: MoP 5.4.8 ce6bb1a8 "Scripts/Badlands: Let Lifting the Veil be witnessed instead of fought"

UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_badlands_rhea' WHERE `entry` = 46654;
