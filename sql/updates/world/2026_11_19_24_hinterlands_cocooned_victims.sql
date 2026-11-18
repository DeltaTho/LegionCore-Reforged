-- Starvation Diet (26387): the Cocooned Victims of the Creeping Ruin stay wrapped up and no longer come after players.
-- Legion before: faction 14 with neither AIName nor ScriptName, so the AI selector gave them AggressorAI: every cocoon aggroed
-- on a player who came near and chased him (MoP saw the same, a55b7b12). Their template addon had no aura.
-- Now: Civilian (flags_extra 0x2): ReactorAI, no proximity aggro (Creature::canStartAttack, AggressorAI::Permissible); they still
-- fight back when hit, and die to the hit as before (kill credit unchanged). Freeze Anim 16245 holds the wrapped pose.
-- Sourced: TDB 4.4.2 creature_template Civilian 1 for 42907; TDB 4.4.2 and 1210 creature_template_addon auras '16245'.
-- Not taken from MoP: rooting them (MoP's first attempt, reverted there; Legion applies creature_template_movement.Rooted only at
-- create, and no source marks 42907 sessile).
-- Overwrites Legion's creature_template 42907 flags_extra (0 -> 2) and creature_template_addon 42907 auras ('' -> '16245').
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|0x2 WHERE `entry`=42907;
UPDATE `creature_template_addon` SET `auras`='16245' WHERE `entry`=42907;
