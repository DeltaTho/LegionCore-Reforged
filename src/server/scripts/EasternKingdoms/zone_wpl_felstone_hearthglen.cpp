/*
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

// Western Plaguelands: the Bulwark, Felstone Field, Northridge, Hearthglen and Chillwind quests.

#include "ScriptMgr.h"
#include "wpl_valkyr.h"

void AddSC_wpl_felstone_hearthglen()
{
    // Felstone Field: the val'kyr, her troopers and Call to Arms (shared with the second battle of Andorhal, see wpl_valkyr.h)
    WplValkyr::RegisterWplValkyrScripts();
}
