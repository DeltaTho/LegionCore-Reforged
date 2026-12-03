-- Kezan: on handing in 447 (14125) the Claims Adjuster yells his line as written in the game instead of a garbled translation.
--
-- Legion: creature_text 37602 group 0 "Still an unfortunate accident of fire-fireworks-lit flammable-gas - Lectriquea?"
-- (BroadcastTextID 0). Legion's own SmartAI (37602 id 1, on 14125 rewarded, say line 0) says it and stays as it is.
-- Sourced: BroadcastText 37203 "Another faulty electrical-gas-flammable bed-fireworks accident?!" (7.3.5 broadcast_text, frFR in
-- broadcast_text_locale, so the client localizes it; wiki 447; MoP). Ours: nothing. Idempotent (absolute values).
-- Foreman Dampwick's 14124 accept line (34872 group 4) is set by 2026_12_22_02, not here.
UPDATE `creature_text` SET `Text`='Another faulty electrical-gas-flammable bed-fireworks accident?!', `BroadcastTextID`=37203
WHERE `CreatureID`=37602 AND `GroupID`=0 AND `ID`=0;
