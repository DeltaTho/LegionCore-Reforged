/*
* Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
* Copyright (C) 2005-2009 MaNGOS <http://getmangos.com/>
*
* This program is free software; you can redistribute it and/or modify it
* under the terms of the GNU General Public License as published by the
* Free Software Foundation; either version 2 of the License, or (at your
* option) any later version.
*
* This program is distributed in the hope that it will be useful, but WITHOUT
* ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
* FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
* more details.
*
* You should have received a copy of the GNU General Public License along
* with this program. If not, see <http://www.gnu.org/licenses/>.
*/

#include "ChallengeModePackets.h"
#include "ChallengeMgr.h"
#include "Challenge.h"
#include "Chat.h"
#include "Group.h"
#include "InstancePackets.h"
#include "ScenarioMgr.h"

void WorldSession::HandleRequestLeaders(WorldPackets::ChallengeMode::RequestLeaders& packet)
{
    WorldPackets::ChallengeMode::RequestLeadersResult result;
    result.MapID = packet.MapId;
    result.ChallengeID = packet.ChallengeID;

    result.LastGuildUpdate = GameTime::GetGameTime();
    result.LastRealmUpdate = GameTime::GetGameTime();

    if (std::optional<ChallengeData> bestGuild = sChallengeMgr->BestGuildChallenge(_player->GetGuildId(), packet.ChallengeID))
    {
        WorldPackets::ChallengeMode::ModeAttempt guildLeaders;
        guildLeaders.InstanceRealmAddress = GetVirtualRealmAddress();
        guildLeaders.AttemptID = bestGuild->ID;
        guildLeaders.CompletionTime = bestGuild->RecordTime;
        guildLeaders.CompletionDate = bestGuild->Date;
        guildLeaders.MedalEarned = bestGuild->ChallengeLevel;

        for (auto const& v : bestGuild->member)
        {
            WorldPackets::ChallengeMode::ModeAttempt::Member memberData;
            memberData.VirtualRealmAddress = GetVirtualRealmAddress();
            memberData.NativeRealmAddress = GetVirtualRealmAddress();
            memberData.Guid = v.guid;
            memberData.SpecializationID = v.specId;
            guildLeaders.Members.emplace_back(memberData);
        }

        result.GuildLeaders.emplace_back(guildLeaders);
    }

    if (std::optional<ChallengeData> bestServer = sChallengeMgr->BestServerChallenge(packet.ChallengeID))
    {
        WorldPackets::ChallengeMode::ModeAttempt realmLeaders;
        realmLeaders.InstanceRealmAddress = GetVirtualRealmAddress();
        realmLeaders.AttemptID = bestServer->ID;
        realmLeaders.CompletionTime = bestServer->RecordTime;
        realmLeaders.CompletionDate = bestServer->Date;
        realmLeaders.MedalEarned = bestServer->ChallengeLevel;

        for (auto const& v : bestServer->member)
        {
            WorldPackets::ChallengeMode::ModeAttempt::Member memberData;
            memberData.VirtualRealmAddress = GetVirtualRealmAddress();
            memberData.NativeRealmAddress = GetVirtualRealmAddress();
            memberData.Guid = v.guid;
            memberData.SpecializationID = v.specId;
            realmLeaders.Members.emplace_back(memberData);
        }
        result.RealmLeaders.push_back(realmLeaders);
    }

    SendPacket(result.Write());
}

void WorldSession::HandleGetChallengeModeRewards(WorldPackets::ChallengeMode::Misc& /*packet*/)
{
    //WorldPackets::ChallengeMode::Rewards rewards;
    //SendPacket(rewards.Write());
}

void WorldSession::HandleChallengeModeRequestMapStats(WorldPackets::ChallengeMode::Misc& /*packet*/)
{
    WorldPackets::ChallengeMode::AllMapStats stats;
    for (MemberMapStat const& stat : sChallengeMgr->GetMapStatsForMember(_player->GetGUID()))
    {
        ChallengeData const& last = stat.last;

        WorldPackets::ChallengeMode::ChallengeModeMap modeMap;
        modeMap.ChallengeID = last.ChallengeID;
        modeMap.BestMedalDate = last.Date;
        modeMap.MapId = last.MapID;
        modeMap.CompletedChallengeLevel = last.ChallengeLevel;

        modeMap.LastCompletionMilliseconds = last.RecordTime;
        modeMap.BestCompletionMilliseconds = stat.bestRecordTime;

        modeMap.Affixes = last.Affixes;

        for (auto const& z : last.member)
            modeMap.BestSpecID.push_back(z.specId);

        stats.ChallengeModeMaps.push_back(modeMap);
    }

    SendPacket(stats.Write());
}

void WorldSession::HandleStartChallengeMode(WorldPackets::ChallengeMode::StartChallengeMode& packet)
{
    if (packet.GameObjectGUID.GetEntry() != ChallengeModeOrb || !sWorld->getBoolConfig(CONFIG_CHALLENGE_ENABLED))
        return;

    if (!_player->GetGameObjectIfCanInteractWith(packet.GameObjectGUID, GAMEOBJECT_TYPE_KEYSTONE_RECEPTACLE))
        return;

    if (Item* item = _player->GetItemByEntry(138019))
    {
        InstanceMap* inst = _player->GetMap()->ToInstanceMap();
        if (!inst)
        {
            ChatHandler(_player).PSendSysMessage("Error: Is not a Instance Map.");
            return;
        }

        if (inst->GetSpawnMode() == DIFFICULTY_MYTHIC_KEYSTONE)
        {
            ChatHandler(_player).PSendSysMessage("Error: For run Mythic please rerun instance.");
            return;
        }

        if (_player->m_challengeKeyInfo.InstanceID)
        {
            ChatHandler(_player).PSendSysMessage("Error: Key allready run in other instance.");
            return;
        }

        if (_player->m_challengeKeyInfo.Level < 2)
        {
            _player->ChallengeKeyCharded(nullptr, _player->m_challengeKeyInfo.Level, false); // Deleted bugged key
            ChatHandler(_player).PSendSysMessage("Error: Key is bugged.");
            return;
        }

        float x = 0.0f; float y = 0.0f; float z = 0.0f; float o = 0.0f;
        if(!sChallengeMgr->GetStartPosition(_player->GetMapId(), x, y, z, o, _player->GetGUID()))
        {
            ChatHandler(_player).PSendSysMessage("Error: Start position not found.");
            return;
        }

        if (!_player->IsAlive())
        {
            ChatHandler(_player).PSendSysMessage("Error: Player not found or die.");
            return;
        }

        if (_player->isInCombat())
        {
            ChatHandler(_player).PSendSysMessage("Error: Player in combat.");
            return;
        }

        // a member on another map belongs to another thread: only the ones standing here are read, the others stop the start
        Group* group = _player->GetGroup();
        std::vector<Player*> members;
        bool memberElsewhere = false;
        if (group)
            for (Group::MemberSlot const& slot : group->GetMemberSlots())
            {
                if (Player* member = ObjectAccessor::GetPlayer(*_player, slot.Guid))
                    members.push_back(member);
                else if (ObjectAccessor::WithPlayer(slot.Guid, [](Player*) { }, ObjectAccessor::PlayerScope::InOrOutOfWorld))
                    memberElsewhere = true;
            }

        if (group)
        {
            for (Player* player : members)
            {
                if (!player->IsAlive())
                {
                    ChatHandler(_player).PSendSysMessage("Error: Player not found or die.");
                    return;
                }

                if (player->isInCombat())
                {
                    ChatHandler(_player).PSendSysMessage("Error: Player in combat.");
                    return;
                }
            }

            if (memberElsewhere)
            {
                ChatHandler(_player).PSendSysMessage("Error: Player in group not this map.");
                return;
            }

            MapChallengeModeEntry const* keyEntry = sMapChallengeModeStore.LookupEntry(_player->m_challengeKeyInfo.ID);
            MapChallengeModeEntry const* challengeEntry = sDB2Manager.GetChallengeModeByMapID(_player->GetMapId());
            if (!keyEntry || !challengeEntry || challengeEntry->MapID != keyEntry->MapID)
            {
                Group::ChallengeInfo const previous = group->GetChallengeInfo();   // as before: the group's key is cleared
                group->SetChallenge(nullptr, previous.Owner, previous.Item, previous.Level, {});
                ChatHandler(_player).PSendSysMessage("Error: Is not this challenge.");
                return;
            }

            uint32 const level = _player->m_challengeKeyInfo.Level;
            std::array<uint32, 3> affixes{};
            if (level > 3)
                affixes[0] = _player->m_challengeKeyInfo.Affix;
            if (level > 6)
                affixes[1] = _player->m_challengeKeyInfo.Affix1;
            if (level > 9)
                affixes[2] = _player->m_challengeKeyInfo.Affix2;
            group->SetChallenge(keyEntry, _player->GetGUID(), item->GetGUID(), level, affixes);

            WorldPackets::Instance::ChangePlayerDifficultyResult result;
            result.Result = AsUnderlyingType(ChangeDifficultyResult::DIFFICULTY_CHANGE_SET_COOLDOWN_S);
            result.CooldownReason = 2813862382;
            group->BroadcastPacket(result.Write(), true);

            WorldPackets::Instance::ChangePlayerDifficultyResult result2;
            result2.Result = AsUnderlyingType(ChangeDifficultyResult::DIFFICULTY_CHANGE_BY_PARTY_LEADER);
            result2.InstanceMapID = _player->GetMapId();
            result2.DifficultyRecID = DIFFICULTY_MYTHIC_KEYSTONE;
            WorldPacket const* result2Packet = result2.Write();

            group->SetDungeonDifficultyID(DIFFICULTY_MYTHIC_KEYSTONE);

            for (Player* player : members)
            {
                player->SetDungeonDifficultyID(DIFFICULTY_MYTHIC_KEYSTONE);
                player->SendDirectMessage(result2Packet);
                player->TeleportToChallenge(_player->GetMapId(), x, y, z, o);
                player->CastSpell(player, ChallengersBurden, true);
            }
            if (GameObject* challengeOrb = sObjectAccessor->FindGameObject(packet.GameObjectGUID))
            {
                challengeOrb->SetGoState(GO_STATE_ACTIVE);
                challengeOrb->SetFlag(GAMEOBJECT_FIELD_FLAGS, GO_FLAG_NODESPAWN);
            }
        }
        else
        {
            _player->m_challengeKeyInfo.challengeEntry = sMapChallengeModeStore.LookupEntry(_player->m_challengeKeyInfo.ID);

            MapChallengeModeEntry const* challengeEntry = sDB2Manager.GetChallengeModeByMapID(_player->GetMapId());
            if (!_player->m_challengeKeyInfo.challengeEntry || !challengeEntry || challengeEntry->MapID != _player->m_challengeKeyInfo.challengeEntry->MapID)
            {
                _player->m_challengeKeyInfo.challengeEntry = nullptr;
                ChatHandler(_player).PSendSysMessage("Error: Is not this challenge.");
                return;
            }

            WorldPackets::Instance::ChangePlayerDifficultyResult result;
            result.Result = AsUnderlyingType(ChangeDifficultyResult::DIFFICULTY_CHANGE_SET_COOLDOWN_S);
            result.CooldownReason = 2813862382;
            SendPacket(result.Write(), true);

            WorldPackets::Instance::ChangePlayerDifficultyResult result2;
            result2.Result = AsUnderlyingType(ChangeDifficultyResult::DIFFICULTY_CHANGE_BY_PARTY_LEADER);
            result2.InstanceMapID = _player->GetMapId();
            result2.DifficultyRecID = DIFFICULTY_MYTHIC_KEYSTONE;

            _player->SetDungeonDifficultyID(DIFFICULTY_MYTHIC_KEYSTONE);
            SendPacket(result2.Write());
            _player->TeleportToChallenge(_player->GetMapId(), x, y, z, o);
            _player->CastSpell(_player, ChallengeSpells::ChallengersBurden, true);

            if (GameObject* challengeOrb = sObjectAccessor->FindGameObject(packet.GameObjectGUID))
            {
                challengeOrb->SetGoState(GOState::GO_STATE_ACTIVE);
                challengeOrb->SetFlag(GameObjectFields::GAMEOBJECT_FIELD_FLAGS, GameObjectFlags::GO_FLAG_NODESPAWN);
            }
        }
    }
}

void WorldSession::HandleResetChallengeMode(WorldPackets::ChallengeMode::ResetChallengeMode& /*packet*/)
{
    // any member could send the whole group to the graveyard and respawn the dungeon in the middle of a key
    if (Group* group = _player->GetGroup())
        if (!group->IsLeader(_player->GetGUID()))
            return;

    if (auto const& instanceScript = _player->GetInstanceScript())
        if (instanceScript->instance->isChallenge())
            instanceScript->ResetChallengeMode();
}
