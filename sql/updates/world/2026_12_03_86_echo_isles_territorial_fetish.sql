-- Echo Isles, Territorial Fetish: a Spitescale flag that has taken a fetish is free again once it respawns, instead of staying
-- used until a restart; entering Spitescale Cavern no longer casts Place Territorial Fetish on the player.
-- Legion's own mechanism (kept): the item's 72070 (hotfixed: effect 1 summons VO Bunny 73436 in front of the player) and the
-- flag bunny's SmartAI 38560 id 0 (a 73436 within 5 yd -> kill credit 38560 to players within 10 yd, not repeatable) with its
-- linked id 1 (FORCE_DESPAWN: in Legion it despawns the flag bunny itself, whatever the target; it respawns after 120 s and the
-- respawn clears the not-repeatable flag, SmartAI::JustRespawned -> Reset -> SmartScript::OnReset).
-- The fault: the VO Bunny never went away. 72070 has no duration (SpellMisc DurationIndex 0) and 73436's own SmartAI row
-- (id 0: on just summoned, despawn after 3 s; UWOW's) never ran because its AIName was empty. So when the flag bunny came back,
-- the old VO Bunny was still beside it, the flag fired at once with nobody near and despawned again: every flag stayed used.
-- Fix: AIName SmartAI on 73436, so the VO Bunny leaves 3 s after it appears (plus SmartAI's 5 s invisible despawn), after the
-- flag (checking every update) has seen it. 73436 has no spawns; the only other user is 17102's SmartAI (same 5 yd check),
-- which gains the same cleanup. The flag row's not-repeatable flag is kept on purpose: with it cleared, event 75 with repeat 0
-- would fire on every update while the bunny is near (one fetish = dozens of credits).
-- spell_area 72070 / 4913 had autocast 1: every player entering Spitescale Cavern cast 72070 on himself (Player::
-- UpdateAreaDependentAuras casts autocast rows on area entry). autocast 0 keeps the row as the item's area gate.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 73436 AND `ScriptName` = '';
UPDATE `spell_area` SET `autocast` = 0 WHERE `spell` = 72070 AND `area` = 4913;
