-- Searing Gorge, From Whence He Came 28062: Archduke Calcinder is back 120 s after a banish (or a failed one) instead of 5 minutes,
-- so the next player at the altar waits less. He is the quest's only target and vanishes after every banish.
-- Sourced: TDB 12.1.0 and TDB 4.4.2 (his spawn 359765, spawntimesecs 120 in both). MoP's 60 s is only LoA's base value.
-- Legion row overwritten: creature 178745 (47462) spawntimesecs 300 -> 120. Idempotent.

UPDATE `creature` SET `spawntimesecs`=120 WHERE `guid`=178745 AND `id`=47462;
