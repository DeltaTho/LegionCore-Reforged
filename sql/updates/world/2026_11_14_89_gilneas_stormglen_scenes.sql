-- Gilneas, Stormglen and the marsh: the fork's smoke-tested scenes (#439, import 38c50133), adapted to Legion.
-- NEEDS the C++ of the same change: npc_crash_survivor, npc_koroth_the_hillbreaker, go_koroth_banner (ported from MoP
-- zone_gilneas.cpp).

-- 24468 Stranded at the Marsh (fork 2026_10_04_36 item 5): each Crash Survivor fights a summoned Swamp Crocolisk 37078;
-- killing it saves him (thanks line, runs back to the crash site). Legion's eight static Swamp Crocolisks 36882 stay:
-- the sniff (TDB 4.4.2 / 12.1.0) has them too, and their KillCredit1 37078 counts for the objective. Texts: the AI uses
-- Legion's existing group 3 (BT 36909 / 36910).
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_crash_survivor' WHERE `entry` = 37067;

-- 24472 Introductions Are in Order (fork 2026_10_04_34): looting Koroth's Banner makes Koroth yell and come after the
-- thief. Texts: Legion's groups 3 (BT 36914) and 4 (BT 36913); the AI is ported with those group numbers.
UPDATE `creature_template` SET `ScriptName` = 'npc_koroth_the_hillbreaker' WHERE `entry` = 36294;
UPDATE `gameobject_template` SET `ScriptName` = 'go_koroth_banner' WHERE `entry` = 201594;
