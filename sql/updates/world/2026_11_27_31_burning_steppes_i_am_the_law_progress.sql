-- Burning Steppes: the General's progress text for I Am the Law 28278 (Alliance): "Do I have to use the cudgel on you, soldier?
-- Get back out there!" - the window was empty. Ported from MoP 5.4.8 87235596 (TDB 4.4.2 quest_request_items); Legion already has
-- the rows of I Am the Lash 28439 and Trial by Magma 28438 (sniffed, VerifiedBuild 32750) and 28266, which stay as they are.
DELETE FROM `quest_request_items` WHERE `ID` = 28278;
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `EmoteOnCompleteDelay`, `EmoteOnIncompleteDelay`, `CompletionText`, `VerifiedBuild`) VALUES
(28278, 0, 0, 0, 0, 'Do I have to use the cudgel on you, soldier?  Get back out there!', 0);
