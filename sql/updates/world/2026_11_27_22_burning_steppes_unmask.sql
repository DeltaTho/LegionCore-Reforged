-- Burning Steppes, Unmask 89596 / Unmask Effect 89594 (I Am the Law / I Am the Lash 28278 / 28439, Abuse of Power 28279 / 28440).
-- Unmask is an 8 s channel a Blackrock troop puts on the disguised player; its periodic dummy did nothing in Legion (no script).
-- Now (C++ spell_burning_steppes_unmask / spell_burning_steppes_unmask_effect in zone_burning_steppes_hovel.cpp, event brief E4):
-- "You've been spotted! ..." (48432) at once; killing the troop, breaking its channel or right-clicking the buff within 8 s and
-- nothing happens; otherwise the disguise comes off whole (89594 + the race-aura links of 2026_11_27_14), "You've been unmasked!
-- ..." (48433), and the troop and the Blackrock within 10 yd attack. 89594's SCRIPT_EFFECT gets a no-op handler.
-- The casters (troop SmartAI casting 89596) come with 2026_11_27_30. Ships with the C++ commit.
-- Ported-From: MoP 5.4.8 c0bfc652, 4f5b17c0.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (89596,89594);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(89596,'spell_burning_steppes_unmask'),
(89594,'spell_burning_steppes_unmask_effect');
