#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\zombies\_zm_utility;
#include scripts\zm\sqllocal;

get_player_stat(player, stat_name)
{
    return scripts\zm\zm_stats_tracker::get_player_stat_universal(player, stat_name);
}


save_recent_match(player, map_name, round_number, kills, headshots, revives, downs, score, most_used_weapon, all_weapons_data)
{

    if ((isDefined(player.developer_mode_unlocked) && player.developer_mode_unlocked) ||
        (isDefined(player.partida_alterada_sv_cheats) && player.partida_alterada_sv_cheats) ||
        (isDefined(level.partida_alterada_global) && level.partida_alterada_global))
    {

        return;
    }
    
    map_name = get_corrected_map_name(map_name);


    if (!isDefined(player) || !isPlayer(player))
    {
        return;
    }


    if (isDefined(player.sessionstate) && player.sessionstate == "spectator")
    {
        return;
    }


    player_guid = player getGuid();


    directory = "scriptdata/recent/" + player_guid + "/" + map_name + "/";


    next_match_number = get_next_recent_match_number(player_guid, map_name);


    filename = directory + map_name + "_recent_" + next_match_number + ".txt";


    update_match_index(player_guid, map_name, next_match_number);

    file = fs_fopen(filename, "write");

    if (!isDefined(file))
    {
        self iPrintlnBold("^1Error: No se pudo crear archivo de partida reciente");
        return;
    }


    player_name = player.name;
    if (!isDefined(player_name) || player_name == "")
        player_name = "Unknown Player";


    
    if (!isDefined(most_used_weapon) || most_used_weapon == "")
        most_used_weapon = "None";


    fs_write(file, "================================\n");
    fs_write(file, "PARTIDA RECIENTE #" + next_match_number + "\n");
    fs_write(file, "================================\n");
    fs_write(file, "Jugador: " + player_name + "\n");
    fs_write(file, "GUID: " + player_guid + "\n");
    fs_write(file, "Mapa: " + map_name + "\n");
    fs_write(file, "Ronda Alcanzada: " + round_number + "\n");

    
    if (!isDefined(level.match_start_time))
        level.match_start_time = getTime();
        
    elapsed_time = getTime() - level.match_start_time;
    time = int(elapsed_time / 1000);
    hours = int(time / 3600);
    minutes = int((time % 3600) / 60);
    seconds = time % 60;
    
    time_str = "";
    if (hours < 10) time_str += "0";
    time_str += hours + ":";
    if (minutes < 10) time_str += "0";
    time_str += minutes + ":";
    if (seconds < 10) time_str += "0";
    time_str += seconds;

    fs_write(file, "Duracion: " + time_str + "\n");
    
    
    spr = 0;
    if (round_number > 0)
    {
        spr = time / round_number;
    }
    fs_write(file, "S.P.R: " + formatFloat(spr, 2) + "s\n");
    
    fs_write(file, "\n");
    
    
    
    
    
    
    fs_write(file, "[GENERAL]\n");
    fs_write(file, "Time Played: " + get_player_stat(player, "time_played_total") + "\n");
    fs_write(file, "Kills: " + get_player_stat(player, "kills") + "\n");
    fs_write(file, "Deaths: " + get_player_stat(player, "deaths") + "\n");
    fs_write(file, "Downs: " + get_player_stat(player, "downs") + "\n");
    fs_write(file, "Revives: " + get_player_stat(player, "revives") + "\n");
    fs_write(file, "Suicides: " + get_player_stat(player, "suicides") + "\n");
    fs_write(file, "Score Total: " + get_player_stat(player, "score") + "\n");
    fs_write(file, "Weighted Rounds: " + get_player_stat(player, "weighted_rounds_played") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[COMBAT]\n");
    fs_write(file, "Headshots: " + get_player_stat(player, "headshots") + "\n");
    fs_write(file, "Total Gibs: " + get_player_stat(player, "gibs") + "\n");
    fs_write(file, "Head Gibs: " + get_player_stat(player, "head_gibs") + "\n");
    fs_write(file, "Right Arm Gibs: " + get_player_stat(player, "right_arm_gibs") + "\n");
    fs_write(file, "Left Arm Gibs: " + get_player_stat(player, "left_arm_gibs") + "\n");
    fs_write(file, "Right Leg Gibs: " + get_player_stat(player, "right_leg_gibs") + "\n");
    fs_write(file, "Left Leg Gibs: " + get_player_stat(player, "left_leg_gibs") + "\n");
    fs_write(file, "Melee Kills: " + get_player_stat(player, "melee_kills") + "\n");
    fs_write(file, "Grenade Kills: " + get_player_stat(player, "grenade_kills") + "\n");
    fs_write(file, "Total Shots: " + get_player_stat(player, "total_shots") + "\n");
    fs_write(file, "Hits: " + get_player_stat(player, "hits") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[SURVIVAL & ECONOMY]\n");
    fs_write(file, "Distance Traveled: " + get_player_stat(player, "distance_traveled") + "\n");
    fs_write(file, "Doors Purchased: " + get_player_stat(player, "doors_purchased") + "\n");
    fs_write(file, "Boards Rebuilt: " + get_player_stat(player, "boards") + "\n");
    fs_write(file, "Wins: " + get_player_stat(player, "wins") + "\n");
    fs_write(file, "Losses: " + get_player_stat(player, "losses") + "\n");
    fs_write(file, "Failed Revives: " + get_player_stat(player, "failed_revives") + "\n");
    fs_write(file, "Sacrifices: " + get_player_stat(player, "sacrifices") + "\n");
    fs_write(file, "Failed Sacrifices: " + get_player_stat(player, "failed_sacrifices") + "\n");
    fs_write(file, "Drops: " + get_player_stat(player, "drops") + "\n");
    fs_write(file, "Wall Buy Weapons: " + get_player_stat(player, "wallbuy_weapons_purchased") + "\n");
    fs_write(file, "Ammo Purchased: " + get_player_stat(player, "ammo_purchased") + "\n");
    fs_write(file, "Upgraded Ammo: " + get_player_stat(player, "upgraded_ammo_purchased") + "\n");
    fs_write(file, "Power Turned On: " + get_player_stat(player, "power_turnedon") + "\n");
    fs_write(file, "Power Turned Off: " + get_player_stat(player, "power_turnedoff") + "\n");
    fs_write(file, "Buildables Picked Up: " + get_player_stat(player, "planted_buildables_pickedup") + "\n");
    fs_write(file, "Buildables Built: " + get_player_stat(player, "buildables_built") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[MAGIC BOX & PAP]\n");
    fs_write(file, "Box Used: " + get_player_stat(player, "use_magicbox") + "\n");
    fs_write(file, "Box Weapons Taken: " + get_player_stat(player, "grabbed_from_magicbox") + "\n");
    fs_write(file, "PAP Used: " + get_player_stat(player, "use_pap") + "\n");
    fs_write(file, "PAP Weapons Taken: " + get_player_stat(player, "pap_weapon_grabbed") + "\n");
    fs_write(file, "PAP Weapons Left: " + get_player_stat(player, "pap_weapon_not_grabbed") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[POWERUPS]\n");
    fs_write(file, "Nukes: " + get_player_stat(player, "nuke_pickedup") + "\n");
    fs_write(file, "Insta-Kills: " + get_player_stat(player, "insta_kill_pickedup") + "\n");
    fs_write(file, "Max Ammo: " + get_player_stat(player, "full_ammo_pickedup") + "\n");
    fs_write(file, "Double Points: " + get_player_stat(player, "double_points_pickedup") + "\n");
    fs_write(file, "Meat Stink: " + get_player_stat(player, "meat_stink_pickedup") + "\n");
    fs_write(file, "Carpenters: " + get_player_stat(player, "carpenter_pickedup") + "\n");
    fs_write(file, "Fire Sales: " + get_player_stat(player, "fire_sale_pickedup") + "\n");
    fs_write(file, "Zombie Blood: " + get_player_stat(player, "zombie_blood_pickedup") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[PERKS DRANK COUNTERS]\n");
    fs_write(file, "Total Perks: " + get_player_stat(player, "perks_drank") + "\n");
    fs_write(file, "Juggernog: " + get_player_stat(player, "specialty_armorvest_drank") + "\n");
    fs_write(file, "Quick Revive: " + get_player_stat(player, "specialty_quickrevive_drank") + "\n");
    fs_write(file, "Double Tap: " + get_player_stat(player, "specialty_rof_drank") + "\n");
    fs_write(file, "Speed Cola: " + get_player_stat(player, "specialty_fastreload_drank") + "\n");
    fs_write(file, "PhD Flopper: " + get_player_stat(player, "specialty_flakjacket_drank") + "\n");
    fs_write(file, "Mule Kick: " + get_player_stat(player, "specialty_additionalprimaryweapon_drank") + "\n");
    fs_write(file, "Stamin-Up: " + get_player_stat(player, "specialty_longersprint_drank") + "\n");
    fs_write(file, "Deadshot: " + get_player_stat(player, "specialty_deadshot_drank") + "\n");
    fs_write(file, "Tombstone/Who's Who: " + get_player_stat(player, "specialty_finalstand_drank") + "\n");
    fs_write(file, "Electric Cherry: " + get_player_stat(player, "specialty_grenadepulldeath_drank") + "\n");
    fs_write(file, "Vulture Aid: " + get_player_stat(player, "specialty_nomotionsensor_drank") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[EQUIPMENT]\n");
    fs_write(file, "Claymores Planted: " + get_player_stat(player, "claymores_planted") + "\n");
    fs_write(file, "Claymores Picked Up: " + get_player_stat(player, "claymores_pickedup") + "\n");
    fs_write(file, "Ballistic Knives Picked Up: " + get_player_stat(player, "ballistic_knives_pickedup") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[MAP SPECIFIC]\n");
    fs_write(file, "Hell Hounds Killed: " + get_player_stat(player, "zdogs_killed") + "\n");
    fs_write(file, "Hell Hound Rounds Won: " + get_player_stat(player, "zdog_rounds_finished") + "\n");
    fs_write(file, "Hell Hound Rounds Lost: " + get_player_stat(player, "zdog_rounds_lost") + "\n");
    fs_write(file, "Killed by Hell Hound: " + get_player_stat(player, "killed_by_zdog") + "\n");
    fs_write(file, "Screecher Minigames Won: " + get_player_stat(player, "screecher_minigames_won") + "\n");
    fs_write(file, "Screecher Minigames Lost: " + get_player_stat(player, "screecher_minigames_lost") + "\n");
    fs_write(file, "Screechers Killed: " + get_player_stat(player, "screechers_killed") + "\n");
    fs_write(file, "Screecher Teleporters: " + get_player_stat(player, "screecher_teleporters_used") + "\n");
    fs_write(file, "Avogadros Defeated: " + get_player_stat(player, "avogadro_defeated") + "\n");
    fs_write(file, "Killed by Avogadro: " + get_player_stat(player, "killed_by_avogadro") + "\n");
    fs_write(file, "Contaminations Received: " + get_player_stat(player, "contaminations_received") + "\n");
    fs_write(file, "Contaminations Given: " + get_player_stat(player, "contaminations_given") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[PERSISTENT UPGRADES]\n");
    fs_write(file, "Boarding Repair: " + get_player_stat(player, "pers_boarding") + "\n");
    fs_write(file, "Revive No Perk: " + get_player_stat(player, "pers_revivenoperk") + "\n");
    fs_write(file, "Multikill Headshots: " + get_player_stat(player, "pers_multikill_headshots") + "\n");
    fs_write(file, "Cash Back Bought: " + get_player_stat(player, "pers_cash_back_bought") + "\n");
    fs_write(file, "Cash Back Prone: " + get_player_stat(player, "pers_cash_back_prone") + "\n");
    fs_write(file, "Insta Kill: " + get_player_stat(player, "pers_insta_kill") + "\n");
    fs_write(file, "Juggernog Persistent: " + get_player_stat(player, "pers_jugg") + "\n");
    fs_write(file, "Juggernog Downgrades: " + get_player_stat(player, "pers_jugg_downgrade_count") + "\n");
    fs_write(file, "Carpenter Persistent: " + get_player_stat(player, "pers_carpenter") + "\n");
    fs_write(file, "Nube 5 Times: " + get_player_stat(player, "pers_nube_5_times") + "\n");
    fs_write(file, "PhD Flopper Counter: " + get_player_stat(player, "pers_flopper_counter") + "\n");
    fs_write(file, "Perk Lose Counter: " + get_player_stat(player, "pers_perk_lose_counter") + "\n");
    fs_write(file, "Pistol Points Counter: " + get_player_stat(player, "pers_pistol_points_counter") + "\n");
    fs_write(file, "Double Points Counter: " + get_player_stat(player, "pers_double_points_counter") + "\n");
    fs_write(file, "Sniper Counter: " + get_player_stat(player, "pers_sniper_counter") + "\n");
    fs_write(file, "Marathon Counter: " + get_player_stat(player, "pers_marathon_counter") + "\n");
    fs_write(file, "Box Weapon Counter: " + get_player_stat(player, "pers_box_weapon_counter") + "\n");
    fs_write(file, "Kiting Counter: " + get_player_stat(player, "pers_zombie_kiting_counter") + "\n");
    fs_write(file, "Max Ammo Counter: " + get_player_stat(player, "pers_max_ammo_counter") + "\n");
    fs_write(file, "Melee Bonus Counter: " + get_player_stat(player, "pers_melee_bonus_counter") + "\n");
    fs_write(file, "Nube Counter: " + get_player_stat(player, "pers_nube_counter") + "\n");
    fs_write(file, "Last Man Standing Counter: " + get_player_stat(player, "pers_last_man_standing_counter") + "\n");
    fs_write(file, "Reload Speed Counter: " + get_player_stat(player, "pers_reload_speed_counter") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[MOB OF THE DEAD STATS]\n");
    fs_write(file, "Brutus Killed: " + get_player_stat(player, "prison_brutus_killed") + "\n");
    fs_write(file, "Tomahawk Acquired: " + get_player_stat(player, "prison_tomahawk_acquired") + "\n");
    fs_write(file, "Fan Trap Used: " + get_player_stat(player, "prison_fan_trap_used") + "\n");
    fs_write(file, "Acid Trap Used: " + get_player_stat(player, "prison_acid_trap_used") + "\n");
    fs_write(file, "Sniper Tower Used: " + get_player_stat(player, "prison_sniper_tower_used") + "\n");
    fs_write(file, "Easter Egg Good Ending: " + get_player_stat(player, "prison_ee_good_ending") + "\n");
    fs_write(file, "Easter Egg Bad Ending: " + get_player_stat(player, "prison_ee_bad_ending") + "\n");
    fs_write(file, "Spoon Acquired: " + get_player_stat(player, "prison_ee_spoon_acquired") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[BURIED STATS]\n");
    fs_write(file, "LSAT Purchased: " + get_player_stat(player, "buried_lsat_purchased") + "\n");
    fs_write(file, "Fountain Transporter Used: " + get_player_stat(player, "buried_fountain_transporter_used") + "\n");
    fs_write(file, "Ghosts Killed: " + get_player_stat(player, "buried_ghost_killed") + "\n");
    fs_write(file, "Ghost Drained Player: " + get_player_stat(player, "buried_ghost_drained_player") + "\n");
    fs_write(file, "Ghost Perk Acquired: " + get_player_stat(player, "buried_ghost_perk_acquired") + "\n");
    fs_write(file, "Sloth Booze Given: " + get_player_stat(player, "buried_sloth_booze_given") + "\n");
    fs_write(file, "Sloth Booze Break Barricade: " + get_player_stat(player, "buried_sloth_booze_break_barricade") + "\n");
    fs_write(file, "Sloth Candy Given: " + get_player_stat(player, "buried_sloth_candy_given") + "\n");
    fs_write(file, "Sloth Candy Protect: " + get_player_stat(player, "buried_sloth_candy_protect") + "\n");
    fs_write(file, "Sloth Candy Build Buildable: " + get_player_stat(player, "buried_sloth_candy_build_buildable") + "\n");
    fs_write(file, "Sloth Candy Wallbuy: " + get_player_stat(player, "buried_sloth_candy_wallbuy") + "\n");
    fs_write(file, "Sloth Candy Fetch Buildable: " + get_player_stat(player, "buried_sloth_candy_fetch_buildable") + "\n");
    fs_write(file, "Sloth Candy Box Lock: " + get_player_stat(player, "buried_sloth_candy_box_lock") + "\n");
    fs_write(file, "Sloth Candy Box Move: " + get_player_stat(player, "buried_sloth_candy_box_move") + "\n");
    fs_write(file, "Sloth Candy Box Spin: " + get_player_stat(player, "buried_sloth_candy_box_spin") + "\n");
    fs_write(file, "Sloth Candy Powerup Cycle: " + get_player_stat(player, "buried_sloth_candy_powerup_cycle") + "\n");
    fs_write(file, "Sloth Candy Dance: " + get_player_stat(player, "buried_sloth_candy_dance") + "\n");
    fs_write(file, "Sloth Candy Crawler: " + get_player_stat(player, "buried_sloth_candy_crawler") + "\n");
    fs_write(file, "Wallbuy Placed: " + get_player_stat(player, "buried_wallbuy_placed") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[ORIGINS STATS]\n");
    fs_write(file, "Mechz Killed: " + get_player_stat(player, "tomb_mechz_killed") + "\n");
    fs_write(file, "Robot Stomped: " + get_player_stat(player, "tomb_giant_robot_stomped") + "\n");
    fs_write(file, "Robot Accessed: " + get_player_stat(player, "tomb_giant_robot_accessed") + "\n");
    fs_write(file, "Generators Captured: " + get_player_stat(player, "tomb_generator_captured") + "\n");
    fs_write(file, "Generators Defended: " + get_player_stat(player, "tomb_generator_defended") + "\n");
    fs_write(file, "Generators Lost: " + get_player_stat(player, "tomb_generator_lost") + "\n");
    fs_write(file, "Digs: " + get_player_stat(player, "tomb_dig") + "\n");
    fs_write(file, "Golden Shovel: " + get_player_stat(player, "tomb_golden_shovel") + "\n");
    fs_write(file, "Golden Helmet: " + get_player_stat(player, "tomb_golden_hard_hat") + "\n");
    fs_write(file, "Perk Slots Extended: " + get_player_stat(player, "tomb_perk_extension") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[CHEAT FLAGS DETECTED]\n");
    fs_write(file, "Too Many Weapons: " + get_player_stat(player, "cheat_too_many_weapons") + "\n");
    fs_write(file, "Out of Playable: " + get_player_stat(player, "cheat_out_of_playable") + "\n");
    fs_write(file, "Too Friendly: " + get_player_stat(player, "cheat_too_friendly") + "\n");
    fs_write(file, "Total Cheat Flags: " + get_player_stat(player, "cheat_total") + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[WEAPON USE]\n");
    fs_write(file, "Most Used: " + most_used_weapon + "\n");
    fs_write(file, "\n");
    
    
    fs_write(file, "[OTHER]\n");
    fs_write(file, "ZTeam: " + get_player_stat(player, "score") + "\n");
    fs_write(file, "\n");

    
    if (isDefined(player.weapon_kills_data) && player.weapon_kills_data.size > 0)
    {
        fs_write(file, "\nARMAS USADAS EN LA PARTIDA:\n");

        
        weapons_sorted = [];
        weapon_names = getArrayKeys(player.weapon_kills_data);
        
        foreach (weapon_name in weapon_names)
        {
            kills = player.weapon_kills_data[weapon_name].kills;
            weapons_sorted[weapons_sorted.size] = weapon_name + "|" + kills;
        }

        
        for (i = 0; i < weapons_sorted.size - 1; i++)
        {
            for (j = i + 1; j < weapons_sorted.size; j++)
            {
                weapon_i = strTok(weapons_sorted[i], "|");
                weapon_j = strTok(weapons_sorted[j], "|");

                kills_i = int(weapon_i[1]);
                kills_j = int(weapon_j[1]);

                if (kills_j > kills_i)
                {
                    temp = weapons_sorted[i];
                    weapons_sorted[i] = weapons_sorted[j];
                    weapons_sorted[j] = temp;
                }
            }
        }

        
        for (i = 0; i < weapons_sorted.size && i < 20; i++)
        {
            weapon_tokens = strTok(weapons_sorted[i], "|");
            weapon_name = weapon_tokens[0];
            weapon_data = player.weapon_kills_data[weapon_name];
            
            
            line = weapon_name + "|" + weapon_data.kills + "|" + weapon_data.headshots + "|";
            
            
            for (k = 0; k < weapon_data.kill_times.size; k++)
            {
                kill_time = weapon_data.kill_times[k];
                line += kill_time.time + "," + kill_time.isHeadshot + "," + kill_time.round;
                
                if (k < weapon_data.kill_times.size - 1)
                    line += ";";
            }
            
            fs_write(file, line + "\n");
        }
    }
    
    else if (isDefined(all_weapons_data) && all_weapons_data.size > 0)
    {
        fs_write(file, "\nARMAS USADAS EN LA PARTIDA:\n");

        weapons_sorted = [];
        foreach (weapon_name, kill_count in all_weapons_data)
        {
            weapons_sorted[weapons_sorted.size] = weapon_name + ":" + kill_count;
        }

        for (i = 0; i < weapons_sorted.size - 1; i++)
        {
            for (j = i + 1; j < weapons_sorted.size; j++)
            {
                weapon_i = strTok(weapons_sorted[i], ":");
                weapon_j = strTok(weapons_sorted[j], ":");

                kills_i = int(weapon_i[1]);
                kills_j = int(weapon_j[1]);

                if (kills_j > kills_i)
                {
                    temp = weapons_sorted[i];
                    weapons_sorted[i] = weapons_sorted[j];
                    weapons_sorted[j] = temp;
                }
            }
        }

        for (i = 0; i < weapons_sorted.size && i < 10; i++) 
        {
            weapon_data = strTok(weapons_sorted[i], ":");
            weapon_name = weapon_data[0];
            kill_count = weapon_data[1];
            
            display_line = weapon_name + ": " + kill_count + " kills";
            
            fs_write(file, display_line + "\n");
        }
    }

    


    if (isDefined(player.bank_transaction_history) && player.bank_transaction_history.size > 0)
    {
        fs_write(file, "\nTRANSACCIONES BANCARIAS:\n");
        fs_write(file, "--------------------------------\n");
        foreach (transaction in player.bank_transaction_history)
        {
            fs_write(file, transaction + "\n");
        }
        fs_write(file, "--------------------------------\n");
    }

    
    round_number = int(round_number);

    if (isDefined(level.last_round_start_time))
    {
        
        level.round_durations[round_number] = getTime() - level.last_round_start_time;
    }

    if (isDefined(level.round_durations) && level.round_durations.size > 0)
    {
        fs_write(file, "\n[ROUND DURATIONS]\n");
        fs_write(file, "--------------------------------\n");
        for (i = 1; i <= round_number; i++)
        {
            
            duration_val = 0;
            if (isDefined(level.round_durations[i]))
                duration_val = level.round_durations[i];
                
            r_duration = int(duration_val / 1000);
            r_hours = int(r_duration / 3600);
            r_minutes = int((r_duration % 3600) / 60);
            r_seconds = r_duration % 60;
            
            r_dur_str = "";
            if (r_hours < 10) r_dur_str += "0";
            r_dur_str += r_hours + ":";
            if (r_minutes < 10) r_dur_str += "0";
            r_dur_str += r_minutes + ":";
            if (r_seconds < 10) r_dur_str += "0";
            r_dur_str += r_seconds;
            
            
            if (i == round_number)
                fs_write(file, "Ronda " + i + ": " + r_dur_str + " (DEAD)\n");
            else
                fs_write(file, "Ronda " + i + ": " + r_dur_str + "\n");
        }
    }

    fs_write(file, "================================\n");

    fs_fclose(file);


    if (isDefined(player) && isPlayer(player))
    {
        player iPrintlnBold("^2Partida reciente guardada (#" + next_match_number + ")");
    }
}


save_player_round_data(player, map_name, round_number, kills, headshots, revives, downs, score)
{
    map_name = get_corrected_map_name(map_name);
    
    most_used_weapon = get_most_used_weapon(player);
    all_weapons_data = get_all_weapons_used(player);

    save_recent_match(player, map_name, round_number, kills, headshots, revives, downs, score, most_used_weapon, all_weapons_data);
}


get_most_used_weapon(player)
{
    if (!isDefined(player.weapon_kills) || player.weapon_kills.size == 0)
        return "None";
    
    most_used = "None";
    max_kills = 0;
    
    
    foreach (weapon_name, kill_count in player.weapon_kills)
    {
        if (kill_count > max_kills)
        {
            max_kills = kill_count;
            most_used = weapon_name;
        }
    }
    
    
    if (most_used != "None")
    {
        most_used = format_weapon_name(most_used);
    }
    
    return most_used + " (" + max_kills + " kills)";
}


get_all_weapons_used(player)
{
    if (!isDefined(player.weapon_kills) || player.weapon_kills.size == 0)
        return undefined;

    
    weapons_used = [];
    foreach (weapon_name, kill_count in player.weapon_kills)
    {
        if (kill_count > 0)
        {
            weapons_used[weapon_name] = kill_count;
        }
    }

    return weapons_used;
}


format_weapon_name(weapon_name)
{
    
    
    return weapon_name;
}


get_map_display_name(map_code)
{
    
    is_bonus = false;
    actual_map_code = map_code;
    
    if (isSubStr(map_code, " bonus"))
    {
        is_bonus = true;
        
        actual_map_code = getSubStr(map_code, 0, map_code.size - 6);
    }
    
    display_name = "";
    
    switch (actual_map_code)
    {
        
        case "tomb": display_name = "Origins"; break;
        case "transit": display_name = "Transit"; break;
        case "tranzit": display_name = "Transit"; break;
        case "busdepot": display_name = "Bus Depot"; break;
        case "processing": display_name = "Buried"; break;
        case "prison": display_name = "Mob of the Dead"; break;
        case "nuked": display_name = "Nuketown"; break;
        case "highrise": display_name = "Die Rise"; break;
        
        
        case "tunnel": display_name = "Tunnel"; break;
        case "diner": display_name = "Diner"; break;
        case "power": display_name = "Power Station"; break;
        case "cornfield": display_name = "Cornfield"; break;
        case "house": display_name = "Farm House"; break;
        case "town": display_name = "Town"; break;
        case "farm": display_name = "Farm"; break;
        
        
        case "nuketown": display_name = "Nuketown"; break;
        
        
        case "building1top": display_name = "Rooftop"; break;
        case "redroom": display_name = "Red Room"; break;
        
        
        case "showers": display_name = "Showers"; break;
        case "docks": display_name = "Docks"; break;
        case "cellblock": display_name = "Cell Block"; break;
        case "rooftop": display_name = "Rooftop"; break;
        
        
        case "maze": display_name = "Maze"; break;
        
        
        case "trenches": display_name = "Trenches"; break;
        case "crazyplace": display_name = "Crazy Place"; break;
        case "excavation": display_name = "Excavation Site"; break;
        case "ascension": display_name = "Ascension"; break;
        case "der riese": display_name = "Der Riese"; break;
        case "verruckt": display_name = "Verruckt"; break;
        case "moon": display_name = "Moon"; break;
        case "five": display_name = "Five"; break;
        case "nacht": display_name = "Nacht der Untoten"; break;
        case "shi no numa": display_name = "Shi No Numa"; break;
        case "theater": display_name = "Kino der Toten"; break;
        case "kino der toten": display_name = "Kino der Toten"; break;
        case "shangri-la": display_name = "Shangri-La"; break;
        
        default: display_name = actual_map_code; break;
    }
    
    
    if (is_bonus)
    {
        display_name += " Bonus";
    }
    
    return display_name;
}

get_corrected_map_name(map_name)
{
    
    custom_map = getDvar("customMap");
    
    if (isDefined(custom_map) && custom_map != "" && custom_map != "vanilla")
    {
        
        bonus_maps = strTok("diner power cornfield tunnel house town farm busdepot nuketown docks showers cellblock rooftop building1top maze trenches crazyplace", " ");
        
        foreach (bonus_map in bonus_maps)
        {
            if (custom_map == bonus_map)
            {
                return custom_map + " bonus";
            }
        }

        if (custom_map == "cosmodrome" || custom_map == "zm_cosmodrome") return "ascension";
        if (custom_map == "factory" || custom_map == "zm_factory") return "der riese";
        if (custom_map == "asalum" || custom_map == "asylum" || custom_map == "zm_asalum" || custom_map == "zm_asylum") return "verruckt";
        if (custom_map == "moon" || custom_map == "zm_moon") return "moon";
        if (custom_map == "pentagon" || custom_map == "zm_pentagon") return "five";
        if (custom_map == "prototype" || custom_map == "zm_prototype") return "nacht";
        if (custom_map == "sumpf" || custom_map == "zm_sumpf") return "shi no numa";
        if (custom_map == "theater" || custom_map == "zm_theater") return "kino der toten";
        if (custom_map == "temple" || custom_map == "zm_temple") return "shangri-la";
        
        return custom_map;
    }

    if (!isDefined(map_name) || map_name == "" || map_name == "vanilla")
        map_name = getDvar("mapname");

    actual_map_name = getDvar("mapname");
    if (isDefined(actual_map_name) && (actual_map_name == "zm_cosmodrome" || actual_map_name == "zm_factory" || actual_map_name == "zm_asalum" || actual_map_name == "zm_asylum" || actual_map_name == "zm_moon" || actual_map_name == "zm_pentagon" || actual_map_name == "zm_prototype" || actual_map_name == "zm_sumpf" || actual_map_name == "zm_theater" || actual_map_name == "zm_temple"))
        map_name = actual_map_name;

    if (map_name == "zm_cosmodrome" || map_name == "cosmodrome" || map_name == "ascension") return "ascension";
    if (map_name == "zm_factory" || map_name == "factory" || map_name == "der riese") return "der riese";
    if (map_name == "zm_asalum" || map_name == "zm_asylum" || map_name == "asalum" || map_name == "asylum" || map_name == "verruckt") return "verruckt";
    if (map_name == "zm_moon" || map_name == "moon") return "moon";
    if (map_name == "zm_pentagon" || map_name == "pentagon" || map_name == "five") return "five";
    if (map_name == "zm_prototype" || map_name == "prototype" || map_name == "nacht" || map_name == "nacht der untoten") return "nacht";
    if (map_name == "zm_sumpf" || map_name == "sumpf" || map_name == "shi no numa") return "shi no numa";
    if (map_name == "zm_theater" || map_name == "theater" || map_name == "kino der toten") return "kino der toten";
    if (map_name == "zm_temple" || map_name == "temple" || map_name == "shangri-la") return "shangri-la";
    
    
    if (map_name == "transit")
    {
        var = getdvar("ui_gametype");
        if (var == "zclassic")
            return "tranzit";
        else
            return "busdepot";
    }
    
    return map_name;
}


get_next_recent_match_number(player_guid, map_name)
{
    
    index_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + map_name + "_index.txt";

    if (!fs_testfile(index_filename))
    {
        
        return 1;
    }

    
    file = fs_fopen(index_filename, "read");
    if (!isDefined(file))
    {
        return 1; 
    }

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    
    last_number = int(content);

    
    return last_number + 1;
}


update_match_index(player_guid, map_name, match_number)
{
    index_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + map_name + "_index.txt";

    file = fs_fopen(index_filename, "write");
    if (!isDefined(file))
    {
        
        
        return;
    }

    
    fs_write(file, "" + match_number);
    fs_fclose(file);
}


show_recent_matches(player, map_name)
{
    
    if ((isDefined(player.developer_mode_unlocked) && player.developer_mode_unlocked) ||
        (isDefined(player.partida_alterada_sv_cheats) && player.partida_alterada_sv_cheats) ||
        (isDefined(level.partida_alterada_global) && level.partida_alterada_global))
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("stats_disabled_dev", player));
        return;
    }

    map_name = get_corrected_map_name(map_name);

    player_guid = player getGuid();

    
    index_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + map_name + "_index.txt";

    if (!fs_testfile(index_filename))
    {
        
        player iPrintlnBold(scripts\zm\lang\lang::tr1("stats_no_recent_matches", get_map_display_name(map_name), player));
        return;
    }

    
    file = fs_fopen(index_filename, "read");
    if (!isDefined(file))
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr1("stats_no_recent_matches", get_map_display_name(map_name), player));
        return;
    }

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    last_match_number = int(content);

    
    files = [];
    for (i = last_match_number; i > 0 && files.size < 5; i--)
    {
        filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + map_name + "_recent_" + i + ".txt";
        if (fs_testfile(filename))
        {
            files[files.size] = map_name + "_recent_" + i + ".txt";
        }
    }

    if (!isDefined(files) || files.size == 0)
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr1("stats_no_recent_matches", get_map_display_name(map_name), player));
        return;
    }

    
    player iPrintlnBold(scripts\zm\lang\lang::tr2("stats_recent_matches_header", get_map_display_name(map_name), files.size, player));

    
    display_count = min(files.size, 5);

    for (i = 0; i < display_count; i++)
    {
        filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + files[i];

        if (!fs_testfile(filename))
            continue;

        file = fs_fopen(filename, "read");
        if (!isDefined(file))
            continue;

        file_size = fs_length(file);
        content = fs_read(file, file_size);
        fs_fclose(file);

        
        lines = strTok(content, "\n");
        round_info = "";
        score_info = "";
        time_info = "";
        duration_info = "";

        foreach (line in lines)
        {
            if (isSubStr(line, "Ronda Alcanzada:"))
            {
                round_info = getSubStr(line, 16);
            }
            else if (isSubStr(line, "Score Total:"))
            {
                score_info = getSubStr(line, 12);
            }
            else if (isSubStr(line, "Fecha/Hora:"))
            {
                time_info = getSubStr(line, 11);
            }
            else if (isSubStr(line, "Duracion:"))
            {
                duration_info = getSubStr(line, 10);
            }
        }

        wait 0.2; 

        
        parts = strTok(files[i], "_");
        match_num = int(getSubStr(parts[2], 0, parts[2].size - 4));

        display_str = scripts\zm\lang\lang::tr2("stats_recent_match_line", match_num, round_info, player);
        if (duration_info != "")
            display_str += scripts\zm\lang\lang::tr1("stats_recent_match_time", duration_info, player);
        display_str += " ^3Score: ^7" + score_info;
        player iPrintln(display_str);
    }

    if (files.size > 5)
    {
        player iPrintln(scripts\zm\lang\lang::tr1("stats_and_more", (files.size - 5), player));
    }
}



load_player_round_data(player_guid, map_name)
{
    map_name = get_corrected_map_name(map_name);
    filename = map_name + "_" + player_guid + ".txt";

    if (!fs_testfile(filename))
    {
        return undefined;
    }

    file = fs_fopen(filename, "read");

    if (!isDefined(file))
    {
        return undefined;
    }

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);
    
    
    player_data = [];
    player_data["exists"] = true;
    player_data["guid"] = player_guid;
    player_data["map"] = map_name;

    return player_data;
}



check_round_result(player, map_name, current_round)
{
    
    if ((isDefined(player.developer_mode_unlocked) && player.developer_mode_unlocked) ||
        (isDefined(player.partida_alterada_sv_cheats) && player.partida_alterada_sv_cheats) ||
        (isDefined(level.partida_alterada_global) && level.partida_alterada_global))
    {
        return -1;
    }

    map_name = get_corrected_map_name(map_name);
    
    player_guid = player getGuid();

    if (!isDefined(player_guid) || player_guid == "" || player_guid == "0")
    {
        if (isDefined(player.name) && player.name != "")
        {
            player_guid = "name_" + player.name;
        }
        else
        {
            player_guid = "unknown_" + randomInt(999999);
        }
    }

    filename = map_name + "_" + player_guid + ".txt";

    
    if (!fs_testfile(filename))
        return 3; 

    
    file = fs_fopen(filename, "read");
    if (!isDefined(file))
        return 3; 

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);
    
    
    lines = strTok(content, "\n");
    saved_round = 0;

    foreach (line in lines)
    {
        if (isSubStr(line, "Ronda Alcanzada:"))
        {
            saved_round_str = getSubStr(line, 17);
            saved_round = int(saved_round_str);
            break;
        }
    }

    
    if (current_round > saved_round)
        return 2; 
    else if (current_round == saved_round)
        return 1; 
    else
        return 0; 
}


check_personal_record(player, map_name, current_round)
{
    result = check_round_result(player, map_name, current_round);
    return (result == 2 || result == 3); 
}


list_all_stats_files()
{
    
    if ((isDefined(self.developer_mode_unlocked) && self.developer_mode_unlocked) ||
        (isDefined(self.partida_alterada_sv_cheats) && self.partida_alterada_sv_cheats) ||
        (isDefined(level.partida_alterada_global) && level.partida_alterada_global))
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("stats_disabled_dev", self));
        return;
    }

    files = fs_listfiles("*.txt");

    if (!isDefined(files) || files.size == 0)
    {
        self iPrintlnBold("^3No hay archivos de estadísticas guardados");
        return;
    }

    self iPrintlnBold("^6=== ARCHIVOS DE ESTADÍSTICAS (" + files.size + ") ===");

    for (i = 0; i < files.size; i++)
    {
        wait 0.2;
        self iPrintln("^7" + (i + 1) + ". " + files[i]);
    }
}


show_player_stats(player_guid, map_name)
{
    
    if ((isDefined(self.developer_mode_unlocked) && self.developer_mode_unlocked) ||
        (isDefined(self.partida_alterada_sv_cheats) && self.partida_alterada_sv_cheats) ||
        (isDefined(level.partida_alterada_global) && level.partida_alterada_global))
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("stats_disabled_dev", self));
        return;
    }

    map_name = get_corrected_map_name(map_name);

    filename = map_name + "_" + player_guid + ".txt";

    if (!fs_testfile(filename))
    {
        self iPrintlnBold("^3No hay estadísticas para este jugador en " + map_name);
        return;
    }
    
    file = fs_fopen(filename, "read");
    
    if (!isDefined(file))
    {
        self iPrintlnBold("^1Error al leer archivo de estadísticas");
        return;
    }
    
    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);
    
    self iPrintlnBold("^6=== ESTADÍSTICAS DEL JUGADOR ===");
    self iPrintlnBold("^7Archivo: ^2" + filename);
    self iPrintlnBold("^7Jugador: ^2" + player_guid);
    self iPrintlnBold("^7Mapa: ^2" + map_name);
    self iPrintlnBold("^3Archivo existe y contiene datos");
}


show_recent_match_details(player, map_name, match_number)
{
    map_name = get_corrected_map_name(map_name);
    player_guid = player getGuid();
    filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + map_name + "_recent_" + match_number + ".txt";

    if (!fs_testfile(filename))
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr1("stats_recent_not_found", match_number, player));
        return;
    }

    file = fs_fopen(filename, "read");

    if (!isDefined(file))
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("stats_recent_read_err", player));
        return;
    }

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    
    player iPrintlnBold(scripts\zm\lang\lang::tr1("stats_recent_details_hdr", match_number, player));

    
    lines = strTok(content, "\n");

    foreach (line in lines)
    {
        if (line != "")
        {
            wait 0.1; 
            player iPrintln("^7" + line);
        }
    }
}





init_weapon_tracking(player)
{
    
    if (!isDefined(level.match_start_time))
    {
        level.match_start_time = getTime();
    }
    
    
    if (!isDefined(player.weapon_kills_data))
    {
        player.weapon_kills_data = [];
    }
    
    
    if (!isDefined(player.weapon_kills))
    {
        player.weapon_kills = [];
    }
    
    player thread track_weapon_kills_callback();
    player thread init_round_pacing();
}

init_round_pacing()
{
    if (isDefined(level.round_pacing_initialized))
        return;
    
    level.round_pacing_initialized = true;
    level.round_durations = [];
    level.last_round_start_time = getTime();
    level.pacing_current_round = level.round_number;
    
    while (true)
    {
        
        if (level.round_number > level.pacing_current_round)
        {
            current_time = getTime();
            duration = current_time - level.last_round_start_time;
            
            
            level.round_durations[level.pacing_current_round] = duration;
            
            
            level.pacing_current_round = level.round_number;
            level.last_round_start_time = current_time;
        }
        
        wait 1;
    }
}


track_weapon_kills_callback()
{
    self endon("disconnect");
    level endon("end_game");

    wait 1;

    
    self.weapon_tracking_last_kills = 0;
    self.weapon_tracking_last_headshots = 0;
    
    if (isDefined(self.pers["kills"]))
        self.weapon_tracking_last_kills = self.pers["kills"];
    if (isDefined(self.pers["headshots"]))
        self.weapon_tracking_last_headshots = self.pers["headshots"];

    while (true)
    {
        wait 0.05;

        
        current_kills = get_player_stat(self, "kills");
        current_headshots = get_player_stat(self, "headshots");

        
        if (current_kills > self.weapon_tracking_last_kills)
        {
            current_weapon = self getCurrentWeapon();

            
            if (!isDefined(current_weapon) || current_weapon == "none" || current_weapon == "")
            {
                if (isDefined(self.primaryweapon) && self.primaryweapon != "none")
                    current_weapon = self.primaryweapon;
                else if (isDefined(self.secondaryweapon) && self.secondaryweapon != "none")
                    current_weapon = self.secondaryweapon;
            }

            if (isDefined(current_weapon) && current_weapon != "none" && current_weapon != "")
            {
                
                if (!isDefined(self.weapon_kills_data[current_weapon]))
                {
                    self.weapon_kills_data[current_weapon] = spawnStruct();
                    self.weapon_kills_data[current_weapon].kills = 0;
                    self.weapon_kills_data[current_weapon].headshots = 0;
                    self.weapon_kills_data[current_weapon].kill_times = [];
                }

                
                kills_diff = current_kills - self.weapon_tracking_last_kills;
                headshots_diff = current_headshots - self.weapon_tracking_last_headshots;

                
                self.weapon_kills_data[current_weapon].kills += kills_diff;
                self.weapon_kills_data[current_weapon].headshots += headshots_diff;

                
                if (!isDefined(self.weapon_kills[current_weapon]))
                    self.weapon_kills[current_weapon] = 0;
                self.weapon_kills[current_weapon] += kills_diff;

                
                current_round = level.round_number;
                
                
                if (!isDefined(level.match_start_time))
                    level.match_start_time = getTime();
                    
                elapsed_time = getTime() - level.match_start_time;
                game_time = int(elapsed_time / 1000);
                hours = int(game_time / 3600);
                minutes = int((game_time % 3600) / 60);
                seconds = game_time % 60;
                
                time_str = "";
                if (hours < 10) time_str += "0";
                time_str += hours + ":";
                if (minutes < 10) time_str += "0";
                time_str += minutes + ":";
                if (seconds < 10) time_str += "0";
                time_str += seconds;

                
                for (i = 0; i < kills_diff && self.weapon_kills_data[current_weapon].kill_times.size < 1000; i++)
                {
                    kill_entry = spawnStruct();
                    kill_entry.time = time_str;
                    kill_entry.round = current_round;
                    
                    
                    if (i < headshots_diff)
                        kill_entry.isHeadshot = 1;
                    else
                        kill_entry.isHeadshot = 0;
                    
                    self.weapon_kills_data[current_weapon].kill_times[self.weapon_kills_data[current_weapon].kill_times.size] = kill_entry;
                }
            }

            
            self.weapon_tracking_last_kills = current_kills;
            self.weapon_tracking_last_headshots = current_headshots;
        }
    }
}




