#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm\_hud_util;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\zombies\_zm;
#include maps\mp\zombies\_zm_perks;
#include maps\mp\zombies\_zm_powerups;
#include maps\mp\gametypes_zm\spawnlogic;
#include maps\mp\gametypes_zm\_hostmigration;
#include maps\mp\zombies\_zm_laststand;
#include maps\mp\zombies\_zm_weapons;
#include maps\mp\gametypes_zm\_hud_message;


#include scripts\zm\healthbarV2;
#include scripts\zm\night_mode;
#include scripts\zm\style\style_menu;
#include scripts\zm\style\style_selector;
#include scripts\zm\style\style_edge_animation;
#include scripts\zm\style\style_font_position;
#include scripts\zm\style\style_font_animation;
#include scripts\zm\style\style_shaders_menu;
#include scripts\zm\style\style_transparecy;
#include scripts\zm\weapon;
#include scripts\zm\sqllocal;
#include scripts\zm\stats_local;
#include scripts\zm\topround;
#include scripts\zm\playsound;
#include scripts\zm\legacy_mods_performance;
#include scripts\zm\chat;

#include scripts\zm\menu;
#include scripts\zm\menu\menu_move;
#include scripts\zm\menu\menu_options;
#include scripts\zm\menu\menu_actions;
#include scripts\zm\menu\menu_stats;
#include scripts\zm\menu\menu_profiles;

open_perks_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("ms_1", self);
    menu = create_menu(title, self);
    menu.parent_menu = "player";
    
    
    map = getDvar("ui_zm_mapstartlocation");
    
    add_menu_item(menu, "Juggernog", ::give_perk_jugger_menu);
    add_menu_item(menu, "Speed Cola", ::give_perk_speed_menu);
    add_menu_item(menu, "Double Tap", ::give_perk_doubletap_menu);
    if (map != "prison" && map != "cellblock" && map != "docks" && map != "showers" && map != "rooftop")
    add_menu_item(menu, "Quick Revive", ::give_perk_revive_menu);
    if (map == "transit" || map == "town" || map == "farm" || map == "busdepot" ||
    map == "processing" || map == "maze" ||
    map == "highrise" || map == "building1top" || map == "redroom" ||
    map == "tomb" || map == "trenches" || map == "crazyplace")
    add_menu_item(menu, "Stamin-Up", ::give_perk_staminup_menu);
    if (map == "processing" || map == "maze" ||
    map == "highrise" || map == "building1top" || map == "redroom" ||
    map == "tomb" || map == "trenches" || map == "crazyplace")
    add_menu_item(menu, "Mule Kick", ::give_perk_mule_menu);
    if (map == "prison" || map == "cellblock" || map == "docks" || map == "showers" || map == "rooftop" ||
    map == "tomb" || map == "trenches" || map == "crazyplace")
    add_menu_item(menu, "Electric Cherry", ::give_perk_cherry_menu);
    if (map == "prison" || map == "cellblock" || map == "docks" || map == "showers" || map == "rooftop" ||
    map == "tomb" || map == "trenches" || map == "crazyplace")
    add_menu_item(menu, "Deadshot", ::give_perk_deadshot_menu);
    if (map == "tomb" || map == "trenches" || map == "crazyplace")
    add_menu_item(menu, "PhD Flopper", ::give_perk_phd_menu);
    if (map == "processing" || map == "maze")
    add_menu_item(menu, "Vulture Aid", ::give_perk_vulture_menu);
    if (map == "transit" || map == "town" || map == "farm" || map == "busdepot")
    add_menu_item(menu, "Tombstone", ::give_perk_tombstone_menu);
    if (map == "highrise" || map == "building1top" || map == "redroom")
    add_menu_item(menu, "Who's Who", ::give_perk_whoswho_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("reg_perk_all", self), ::give_all_perks_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);
    
    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }
    
    self thread menu_control(menu);
}


open_recent_matches_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ms_2", self);
    menu = create_menu(title, self);
    menu.parent_menu = "map";

    
    map_name = getDvar("ui_zm_mapstartlocation");
    player_guid = self getGuid();

    
    if (!isDefined(self.recent_match_index))
        self.recent_match_index = 0;

    
    player_info = scripts\zm\lang\lang::tr1("ms_15", self.name, self);
    map_info = scripts\zm\lang\lang::tr1("ms_map_lbl", get_map_display_name_recent(map_name), self);

    add_menu_item(menu, player_info, ::do_nothing);
    add_menu_item(menu, map_info, ::do_nothing);
    add_menu_item(menu, "", ::do_nothing);

    recent_files = get_recent_match_files(player_guid, map_name);

    if (isDefined(recent_files) && recent_files.size > 0)
    {
        display_index = self.recent_match_index;
        if (display_index >= recent_files.size)
            display_index = 0;

        total_matches = recent_files.size;
        current_match = display_index + 1;

        if (total_matches > 1)
        {
            nav_info = scripts\zm\lang\lang::tr2("ms_match_of", current_match, total_matches, self);
            add_menu_item(menu, nav_info, ::do_nothing);
        }

        match_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + recent_files[display_index];
        if (fs_testfile(match_filename))
        {
            file = fs_fopen(match_filename, "read");
            if (isDefined(file))
            {
                file_size = fs_length(file);
                content = fs_read(file, file_size);
                fs_fclose(file);

                lines = strTok(content, "\n");
                round_num = "0";
                kills = "0";
                headshots = "0";
                revives = "0";
                downs = "0";
                score = "0";
                time_info = "N/A";
                most_used_weapon = "N/A";

                foreach (line in lines)
                {
                    if (isSubStr(line, "Ronda Alcanzada:"))
                        round_num = getSubStr(line, 17);
                    else if (isSubStr(line, "Kills:"))
                        kills = getSubStr(line, 7);
                    else if (isSubStr(line, "Headshots:"))
                        headshots = getSubStr(line, 11);
                    else if (isSubStr(line, "Revives:"))
                        revives = getSubStr(line, 9);
                    else if (isSubStr(line, "Downs:"))
                        downs = getSubStr(line, 7);
                    else if (isSubStr(line, "Score Total:"))
                        score = getSubStr(line, 13);
                    else if (isSubStr(line, "Arma Mas Usada:"))
                        most_used_weapon = getSubStr(line, 16);
                    else if (isSubStr(line, "Fecha/Hora:"))
                        time_info = getSubStr(line, 11);
                }

                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_statistics", self), ::open_recent_stats_menu);
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_weapon_usage", self), ::open_weapon_usage_menu);
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_bank_tx", self), ::open_bank_transactions_menu);
            }
        }

        if (total_matches > 1)
        {
            add_menu_item(menu, "", ::do_nothing);
            add_menu_item(menu, scripts\zm\lang\lang::tr("ms_prev_match", self), ::cycle_recent_match_back);
            add_menu_item(menu, scripts\zm\lang\lang::tr("ms_next_match", self), ::cycle_recent_match_forward);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ms_no_recent", self), ::do_nothing);
        add_menu_item(menu, scripts\zm\lang\lang::tr("ms_complete_to_save", self), ::do_nothing);
    }

    add_menu_item(menu, "", ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);
}


get_recent_match_files(player_guid, map_name)
{
    
    index_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + map_name + "_index.txt";

    if (!fs_testfile(index_filename))
    {
        return [];
    }

    
    file = fs_fopen(index_filename, "read");
    if (!isDefined(file))
    {
        return [];
    }

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    last_match_number = int(content);

    
    files = [];
    for (i = last_match_number; i > 0; i--)
    {
        filename = map_name + "_recent_" + i + ".txt";
        full_path = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + filename;

        if (fs_testfile(full_path))
        {
            files[files.size] = filename;
        }
    }

    return files;
}


cycle_recent_match_back()
{
    if (!isDefined(self.recent_match_index))
        self.recent_match_index = 0;

    map_name = getDvar("ui_zm_mapstartlocation");
    player_guid = self getGuid();

    recent_files = get_recent_match_files(player_guid, map_name);

    if (recent_files.size <= 1)
        return;

    self.recent_match_index--;

    
    if (self.recent_match_index < 0)
        self.recent_match_index = recent_files.size - 1;

    
    self change_recent_match_instantly(recent_files);
}


cycle_recent_match_forward()
{
    if (!isDefined(self.recent_match_index))
        self.recent_match_index = 0;

    map_name = getDvar("ui_zm_mapstartlocation");
    player_guid = self getGuid();

    recent_files = get_recent_match_files(player_guid, map_name);

    if (recent_files.size <= 1)
        return;

    self.recent_match_index++;

    
    if (self.recent_match_index >= recent_files.size)
        self.recent_match_index = 0;

    
    self change_recent_match_instantly(recent_files);
}


open_weapon_usage_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    
    if (!isDefined(self.weapon_page_index))
        self.weapon_page_index = 0;

    
    if (!isDefined(self.last_recent_match_index) || self.last_recent_match_index != self.recent_match_index)
    {
        self.weapon_page_index = 0;
        self.last_recent_match_index = self.recent_match_index;
    }

    self notify("destroy_current_menu");
    wait 0.1;

    
    weapons_per_page = 6;
    current_page = self.weapon_page_index;

    title = scripts\zm\lang\lang::tr("ms_3", self);
    menu = create_menu(title, self);
    menu.parent_menu = "recent_matches";

    
    map_name = getDvar("ui_zm_mapstartlocation");
    player_guid = self getGuid();

    if (!isDefined(self.recent_match_index))
        self.recent_match_index = 0;

    recent_files = get_recent_match_files(player_guid, map_name);
    if (isDefined(recent_files) && recent_files.size > 0)
    {
        display_index = self.recent_match_index;
        if (display_index >= recent_files.size)
            display_index = 0;

        match_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + recent_files[display_index];

        if (fs_testfile(match_filename))
        {
            file = fs_fopen(match_filename, "read");
            if (isDefined(file))
            {
                file_size = fs_length(file);
                content = fs_read(file, file_size);
                fs_fclose(file);

                
                lines = strTok(content, "\n");
                most_used_weapon = "None";
                all_weapons = [];

                in_weapons_section = false;
                foreach (line in lines)
                {
                    
                    if (isSubStr(line, "Most Used:"))
                        most_used_weapon = trim_string(getSubStr(line, 11));
                    else if (isSubStr(line, "ARMAS USADAS EN LA PARTIDA:"))
                        in_weapons_section = true;
                    else if (isSubStr(line, "PERKS USADOS EN LA PARTIDA:") && in_weapons_section)
                        in_weapons_section = false; 
                    else if (in_weapons_section)
                    {
                        
                        if (isSubStr(line, "|"))
                        {
                            parts = strTok(line, "|");
                            if (parts.size >= 3)
                            {
                                weapon_name = parts[0];
                                kills = parts[1];
                                headshots = parts[2];
                                
                                
                                time_display = "N/A";
                                if (parts.size >= 4)
                                {
                                    time_data = parts[3];
                                    if (time_data != "")
                                    {
                                        kill_events = strTok(time_data, ";");
                                        if (kill_events.size > 0)
                                        {
                                            last_event = kill_events[kill_events.size - 1];
                                            event_parts = strTok(last_event, ",");
                                            if (event_parts.size > 0)
                                            {
                                                
                                                time_display = event_parts[0];
                                            }
                                        }
                                    }
                                }
                                
                                
                                weapon_obj = spawnStruct();
                                weapon_obj.display = weapon_name + " | " + time_display + " | " + kills + " | " + headshots;
                                weapon_obj.name = weapon_name;
                                weapon_obj.kills = kills;
                                weapon_obj.headshots = headshots;
                                weapon_obj.raw_data = (parts.size >= 4) ? parts[3] : "";
                                
                                all_weapons[all_weapons.size] = weapon_obj;
                            }
                        }
                        
                        else if (isSubStr(line, " kills"))
                        {
                            parts = strTok(line, ": ");
                            if (parts.size >= 2)
                            {
                                weapon_name = parts[0];
                                kills_part = strTok(parts[1], " ")[0];
                                
                                
                                weapon_obj = spawnStruct();
                                weapon_obj.display = weapon_name + ": " + kills_part + " kills";
                                weapon_obj.name = weapon_name;
                                weapon_obj.kills = kills_part;
                                weapon_obj.headshots = "0";
                                weapon_obj.raw_data = "";
                                
                                all_weapons[all_weapons.size] = weapon_obj;
                            }
                        }
                        
                        else if (isSubStr(line, "================================"))
                        {
                            break;
                        }
                    } 
                }

                
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_12", self), ::do_nothing);
                add_menu_item(menu, most_used_weapon, ::do_nothing);
                add_menu_item(menu, "", ::do_nothing);
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_13", self), ::do_nothing);

                
                total_weapons = all_weapons.size;
                start_index = current_page * weapons_per_page;
                end_index = min(start_index + weapons_per_page, total_weapons);
                total_pages = int((total_weapons - 1) / weapons_per_page) + 1;

                
                for (i = start_index; i < end_index; i++)
                {
                    
                    if (!isDefined(self.weapon_data_cache))
                        self.weapon_data_cache = [];
                    
                    self.weapon_data_cache[i] = all_weapons[i];
                    
                    
                    params = spawnStruct();
                    params.weapon_index = i;
                    params.filename = match_filename;
                    
                    add_menu_item(menu, all_weapons[i].display, ::open_weapon_detail_view, params);
                }

                
                if (total_pages > 1)
                {
                    add_menu_item(menu, "", ::do_nothing);

                    
                    page_info = scripts\zm\lang\lang::tr2("ms_page_of", (current_page + 1), total_pages, self);
                    add_menu_item(menu, page_info, ::do_nothing);

                    
                    if (current_page > 0)
                    {
                        add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::weapon_page_previous);
                    }
                    else
                    {
                        add_menu_item(menu, "", ::do_nothing);
                    }

                    if (current_page < total_pages - 1)
                    {
                        add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::weapon_page_next);
                    }
                    else
                    {
                        add_menu_item(menu, "", ::do_nothing);
                    }
                }
            }
        }
    }

    
    add_menu_item(menu, "", ::do_nothing);

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);
}



open_weapon_detail_view(params)
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    weapon_index = params.weapon_index;
    
    
    if (!isDefined(self.weapon_data_cache) || !isDefined(self.weapon_data_cache[weapon_index]))
    {
        self iPrintlnBold("^1Error: Weapon data not found");
        return;
    }
    
    weapon_data = self.weapon_data_cache[weapon_index];
    weapon_name = weapon_data.name;
    
    title = weapon_name;
    menu = create_menu(title, self);
    menu.parent_menu = "recent_matches";
    
    
    header_text = weapon_name + " - " + weapon_data.kills + " kills, " + weapon_data.headshots + " HS";
    add_menu_item(menu, header_text, ::do_nothing);
    add_menu_item(menu, "", ::do_nothing);
    
    
    if (weapon_data.raw_data != "")
    {
        kill_events = strTok(weapon_data.raw_data, ";");
        
        if (kill_events.size > 0)
        {
            
            column_header = scripts\zm\lang\lang::tr("ms_6", self);
            add_menu_item(menu, column_header, ::do_nothing);
            
            
            if (!isDefined(self.weapon_detail_page_index))
                self.weapon_detail_page_index = 0;
                
            kills_per_page = 5;
            total_kills = kill_events.size;
            current_page = self.weapon_detail_page_index;
            total_pages = int((total_kills - 1) / kills_per_page) + 1;
            
            if (current_page >= total_pages)
            {
                current_page = 0;
                self.weapon_detail_page_index = 0;
            }
            
            start_index = current_page * kills_per_page;
            end_index = min(start_index + kills_per_page, total_kills);
            
            
            for (i = start_index; i < end_index; i++)
            {
                event_parts = strTok(kill_events[i], ",");
                if (event_parts.size >= 3)
                {
                    
                    time_str = event_parts[0];
                    is_headshot = event_parts[1];
                    round_num = event_parts[2];
                    
                    
                    hs_str = (is_headshot == "1") ? "YES" : "NO";
                    
                    
                    kill_line = time_str + " | R" + round_num + " | " + hs_str;
                    add_menu_item(menu, kill_line, ::do_nothing);
                }
            }
            
            
            if (total_pages > 1)
            {
                add_menu_item(menu, "", ::do_nothing);
                
                page_info = scripts\zm\lang\lang::tr2("ms_page_slash", (current_page + 1), total_pages, self);
                add_menu_item(menu, page_info, ::do_nothing);
                
                if (current_page > 0)
                    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::weapon_detail_page_prev);
                    
                if (current_page < total_pages - 1)
                    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::weapon_detail_page_next);
            }
        }
        else
        {
            add_menu_item(menu, scripts\zm\lang\lang::tr("ms_7", self), ::do_nothing);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ms_7", self), ::do_nothing);
    }
    
    add_menu_item(menu, "", ::do_nothing);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);
}

weapon_detail_page_next()
{
    if (!isDefined(self.weapon_detail_page_index))
        self.weapon_detail_page_index = 0;
    self.weapon_detail_page_index++;
    
    
    self thread menu_go_back();
}

weapon_detail_page_prev()
{
    if (!isDefined(self.weapon_detail_page_index))
        self.weapon_detail_page_index = 0;
    self.weapon_detail_page_index--;
    if (self.weapon_detail_page_index < 0)
        self.weapon_detail_page_index = 0;
    
    
    self thread menu_go_back();
}


stats_cat_page_next()
{
    if (!isDefined(self.stats_cat_page_index))
        self.stats_cat_page_index = 0;
    self.stats_cat_page_index++;
    self thread open_recent_stats_menu();
}

stats_cat_page_prev()
{
    if (!isDefined(self.stats_cat_page_index))
        self.stats_cat_page_index = 0;
    self.stats_cat_page_index--;
    if (self.stats_cat_page_index < 0)
        self.stats_cat_page_index = 0;
    self thread open_recent_stats_menu();
}

open_recent_stats_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ms_8", self);
    menu = create_menu(title, self);
    menu.parent_menu = "recent_matches";

    
    map_name = getDvar("ui_zm_mapstartlocation");
    player_guid = self getGuid();

    if (!isDefined(self.recent_match_index))
        self.recent_match_index = 0;

    recent_files = get_recent_match_files(player_guid, map_name);
    if (isDefined(recent_files) && recent_files.size > 0)
    {
        display_index = self.recent_match_index;
        if (display_index >= recent_files.size)
            display_index = 0;

        match_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + recent_files[display_index];

        if (fs_testfile(match_filename))
        {
            file = fs_fopen(match_filename, "read");
            if (isDefined(file))
            {
                file_size = fs_length(file);
                content = fs_read(file, file_size);
                fs_fclose(file);

                
                
                
                lines = strTok(content, "\n");
                
                
                round_num = "N/A";
                duration = "N/A";
                
                foreach (line in lines)
                {
                    if (isSubStr(line, "Ronda Alcanzada:")) target_str = "Ronda Alcanzada:";
                    else if (isSubStr(line, "Ronda:")) target_str = "Ronda:";
                    else if (isSubStr(line, "Round:")) target_str = "Round:";
                    else target_str = undefined;
                    
                    if (isDefined(target_str) && isSubStr(line, target_str) && round_num == "N/A")
                        round_num = getSubStr(line, target_str.size + 1);
                        
                    if (isSubStr(line, "Duracion:"))
                        duration = getSubStr(line, 10);
                }
                
                
                header_info = scripts\zm\lang\lang::tr1("ms_16", round_num, self);
                if (duration != "N/A")
                    header_info += scripts\zm\lang\lang::tr1("ms_17", duration, self);
                    
                add_menu_item(menu, header_info, ::do_nothing);
                add_menu_item(menu, "", ::do_nothing); 

                
                categories_found = [];
                current_cat = "";
                
                foreach (line in lines)
                {
                    line = trim_string(line);
                    
                    if (line.size > 2 && line[0] == "[" && line[line.size-1] == "]")
                    {
                        current_cat = line;
                        categories_found[categories_found.size] = current_cat;
                    }
                }
                
                
                
                all_categories = [];
                foreach (cat in categories_found)
                {
                    all_categories[all_categories.size] = cat;
                }
                
                
                has_weapons = false;
                foreach (line in lines)
                {
                    if (isSubStr(line, "ARMAS USADAS EN LA PARTIDA"))
                    {
                        has_weapons = true;
                        break;
                    }
                }
                
                if (has_weapons)
                {
                    all_categories[all_categories.size] = "ARMAS";
                }
                
                
                if (!isDefined(self.stats_cat_page_index))
                    self.stats_cat_page_index = 0;
                    
                items_per_page = 5; 
                current_page = self.stats_cat_page_index;
                total_items_list = all_categories.size;
                total_pages = int((total_items_list - 1) / items_per_page) + 1;
                
                if (current_page >= total_pages)
                {
                    current_page = 0;
                    self.stats_cat_page_index = 0;
                }
                
                start_index = current_page * items_per_page;
                end_index = min(start_index + items_per_page, total_items_list);
                
                
                for (i = start_index; i < end_index; i++)
                {
                    cat_item = all_categories[i];
                    
                    if (cat_item == "ARMAS")
                    {
                        params = spawnStruct();
                        params.filename = match_filename;
                        params.category = "ARMAS";
                        
                        wep_text = scripts\zm\lang\lang::tr("ms_9", self);
                        add_menu_item(menu, wep_text, ::open_stats_category_view, params);
                    }
                    else
                    {
                        display_name = get_category_display_name(cat_item, self.langLEN);
                        
                        params = spawnStruct();
                        params.filename = match_filename;
                        params.category = cat_item;
                        
                        add_menu_item(menu, display_name + " ->", ::open_stats_category_view, params);
                    }
                }
                
                
                if (total_pages > 1)
                {
                    add_menu_item(menu, "", ::do_nothing);
                    
                    if (current_page > 0)
                    {
                         text_prev = scripts\zm\lang\lang::tr("ms_4", self);
                         add_menu_item(menu, text_prev, ::stats_cat_page_prev);
                    }
                    
                    if (current_page < total_pages - 1)
                    {
                         text_next = scripts\zm\lang\lang::tr("ms_5", self);
                         add_menu_item(menu, text_next, ::stats_cat_page_next);
                    }
                    
                    page_info = scripts\zm\lang\lang::tr2("ms_page_slash", (current_page + 1), total_pages, self);
                    add_menu_item(menu, page_info, ::do_nothing);
                }

            }
        }
    }

    add_menu_item(menu, "", ::do_nothing);

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);
}


open_stats_category_view(params)
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    filename = params.filename;
    category = params.category;
    
    title_text = get_category_display_name(category, self.langLEN);
    menu = create_menu(title_text, self);
    menu.parent_menu = "recent_stats_menu"; 
    
    
    if (fs_testfile(filename))
    {
        file = fs_fopen(filename, "read");
        if (isDefined(file))
        {
            file_size = fs_length(file);
            content = fs_read(file, file_size);
            fs_fclose(file);
            
            lines = strTok(content, "\n");
            
            if (category == "ARMAS")
            {
                parse_weapons_category(menu, lines);
            }
            else
            {
                parse_stats_category(menu, lines, category);
            }
        }
    }
    
    add_menu_item(menu, "", ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_recent_stats_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);
    
    show_menu(menu);
    self thread menu_control(menu);
}

parse_stats_category(menu, lines, target_cat)
{
    in_category = false;
    
    
    
    
    foreach (line in lines)
    {
        
        line = trim_string(line);
        
        
        if (line.size > 2 && line[0] == "[" && line[line.size-1] == "]")
        {
            if (line == target_cat)
            {
                in_category = true;
                continue;
            }
            else if (in_category)
            {
                
                break;
            }
        }
        
        if (in_category && isDefined(line) && line != "")
        {
             add_menu_item(menu, line, ::do_nothing);
        }
    }
}


parse_weapons_category(menu, lines)
{
    in_weapons = false;
    
    foreach (line in lines)
    {
        line = trim_string(line);
        
        if (isSubStr(line, "ARMAS USADAS EN LA PARTIDA"))
        {
            in_weapons = true;
            continue;
        }
        
        if (!in_weapons) continue;
        
        if (line.size > 2 && line[0] == "[" && line[line.size-1] == "]")
            break;
            
        if (isDefined(line) && line != "")
        {
            
            if (isSubStr(line, "|"))
            {
                parts = strTok(line, "|");
                if (parts.size >= 3)
                {
                    
                    weapon_name = parts[0];
                    kills = parts[1];
                    headshots = parts[2];
                    
                    clean_name = get_base_name(weapon_name);
                    display = clean_name + ": " + kills + " kills (" + headshots + " HS)";
                    add_menu_item(menu, display, ::do_nothing);
                }
            }
            else
            {
                add_menu_item(menu, line, ::do_nothing);
            }
        }
    }
}

get_base_name(weapon_name)
{
    
    
    if (isSubStr(weapon_name, "+"))
        return getSubStr(weapon_name, 0, weapon_name.size - 1); 
        
    return weapon_name;
}

get_category_display_name(category, lang)
{
    display = category;
    
    switch(category)
    {
        case "[GENERAL]":               display = scripts\zm\lang\lang::tr_lang("ms_cat_general", lang); break;
        case "[COMBAT]":                display = scripts\zm\lang\lang::tr_lang("ms_cat_combat", lang); break;
        case "[SURVIVAL & ECONOMY]":    display = scripts\zm\lang\lang::tr_lang("ms_cat_survival", lang); break;
        case "[MAGIC BOX & PAP]":       display = scripts\zm\lang\lang::tr_lang("ms_cat_box", lang); break;
        case "[POWERUPS]":              display = scripts\zm\lang\lang::tr_lang("ms_cat_powerups", lang); break;
        case "[PERKS DRANK COUNTERS]":  display = scripts\zm\lang\lang::tr_lang("ms_cat_perks", lang); break;
        case "[EQUIPMENT]":             display = scripts\zm\lang\lang::tr_lang("ms_cat_equip", lang); break;
        case "[MAP SPECIFIC]":          display = scripts\zm\lang\lang::tr_lang("ms_cat_map", lang); break;
        case "[PERSISTENT UPGRADES]":   display = scripts\zm\lang\lang::tr_lang("ms_cat_pers", lang); break;
        case "[CHEAT FLAGS DETECTED]":  display = scripts\zm\lang\lang::tr_lang("ms_cat_cheat", lang); break;
        case "[MOB OF THE DEAD STATS]": display = scripts\zm\lang\lang::tr_lang("ms_cat_motd", lang); break;
        case "[BURIED STATS]":          display = scripts\zm\lang\lang::tr_lang("ms_cat_buried", lang); break;
        case "[ORIGINS STATS]":         display = scripts\zm\lang\lang::tr_lang("ms_cat_origins", lang); break;
        case "[ROUND DURATIONS]":       display = scripts\zm\lang\lang::tr_lang("ms_cat_rounds", lang); break;
        case "ARMAS":                   display = scripts\zm\lang\lang::tr_lang("ms_cat_weapons", lang); break;
        default:                        display = category; break;
    }
    
    if (!isDefined(display))
        display = "Unknown Category";
        
    return display;
}




weapon_page_next()
{
    self.weapon_page_index++;
    self thread open_weapon_usage_menu();
    scripts\zm\playsound::play_menu_scroll_sound(self);
}


weapon_page_previous()
{
    self.weapon_page_index--;
    if (self.weapon_page_index < 0)
        self.weapon_page_index = 0;
    self thread open_weapon_usage_menu();
    scripts\zm\playsound::play_menu_scroll_sound(self);
}








change_recent_match_instantly(recent_files)
{
    
    if (isDefined(self.menu_current))
    {
        
        if (isDefined(self.menu_current.title_text))
            self.menu_current.title_text destroy();
        if (isDefined(self.menu_current.title_shadow))
            self.menu_current.title_shadow destroy();

        
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (isDefined(self.menu_current.items[i]))
            {
                if (isDefined(self.menu_current.items[i].item))
                    self.menu_current.items[i].item destroy();
                if (isDefined(self.menu_current.items[i].background))
                    self.menu_current.items[i].background destroy();
            }
        }

        
        if (isDefined(self.menu_current.selection_bar))
            self.menu_current.selection_bar destroy();

        
        self.menu_current = undefined;
        self notify("menu_destroyed");
    }

    
    wait 0.01; 
    self thread open_recent_matches_menu();

    
    self playsound("menu_click");
}


get_map_display_name_recent(map_code)
{
    switch (map_code)
    {
        case "tomb": return "Origins";
        case "transit": return "Transit";
        case "processing": return "Buried";
        case "prison": return "Mob of the Dead";
        case "nuked": return "Nuketown";
        case "highrise": return "Die Rise";
        case "town": return "Town (Transit)";
        case "farm": return "Farm (Transit)";
        case "busdepot": return "Bus Depot (Transit)";
        case "diner": return "Diner (Buried)";
        case "cornfield": return "Cornfield (Buried)";
        case "cellblock": return "Cellblock (Mob of the Dead)";
        case "ascension":
        case "cosmodrome":
        case "zm_cosmodrome": return "Ascension";
        case "der riese":
        case "factory":
        case "zm_factory": return "Der Riese";
        case "verruckt":
        case "asalum":
        case "asylum":
        case "zm_asalum":
        case "zm_asylum": return "Verruckt";
        case "moon":
        case "zm_moon": return "Moon";
        case "five":
        case "pentagon":
        case "zm_pentagon": return "Five";
        case "nacht":
        case "prototype":
        case "zm_prototype": return "Nacht der Untoten";
        case "shi no numa":
        case "sumpf":
        case "zm_sumpf": return "Shi No Numa";
        case "theater":
        case "kino der toten":
        case "zm_theater": return "Kino der Toten";
        case "shangri-la":
        case "temple":
        case "zm_temple": return "Shangri-La";
        default: return map_code;
    }
}
open_bank_transactions_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ms_10", self);
    menu = create_menu(title, self);
    menu.parent_menu = "recent_matches";

    
    map_name = getDvar("ui_zm_mapstartlocation");
    player_guid = self getGuid();

    if (!isDefined(self.recent_match_index))
        self.recent_match_index = 0;

    recent_files = get_recent_match_files(player_guid, map_name);
    if (isDefined(recent_files) && recent_files.size > 0)
    {
        display_index = self.recent_match_index;
        if (display_index >= recent_files.size)
            display_index = 0;

        match_filename = "scriptdata/recent/" + player_guid + "/" + map_name + "/" + recent_files[display_index];

        if (fs_testfile(match_filename))
        {
            file = fs_fopen(match_filename, "read");
            if (isDefined(file))
            {
                file_size = fs_length(file);
                content = fs_read(file, file_size);
                fs_fclose(file);

                
                lines = strTok(content, "\n");
                all_transactions = [];

                in_transactions_section = false;
                foreach (line in lines)
                {
                    if (isSubStr(line, "TRANSACCIONES BANCARIAS:"))
                        in_transactions_section = true;
                    else if (in_transactions_section && isSubStr(line, "--------------------------------"))
                        continue; 
                    else if (isSubStr(line, "[ROUND DURATIONS]") && in_transactions_section)
                        break; 
                    else if (isSubStr(line, "================================") && in_transactions_section)
                        break; 
                    else if (in_transactions_section && line != "")
                    {
                        all_transactions[all_transactions.size] = line;
                    }
                }

                if (all_transactions.size > 0)
                {
                    
                    
                    
                    transactions_per_page = 6;
                    
                    if (!isDefined(self.transaction_page_index))
                        self.transaction_page_index = 0;

                    
                    if (!isDefined(self.last_recent_match_index_trans) || self.last_recent_match_index_trans != self.recent_match_index)
                    {
                        self.transaction_page_index = 0;
                        self.last_recent_match_index_trans = self.recent_match_index;
                    }

                    total_transactions = all_transactions.size;
                    start_index = self.transaction_page_index * transactions_per_page;
                    end_index = min(start_index + transactions_per_page, total_transactions);
                    total_pages = int((total_transactions - 1) / transactions_per_page) + 1;

                    for (i = start_index; i < end_index; i++)
                    {
                        add_menu_item(menu, all_transactions[i], ::do_nothing);
                    }

                    if (total_pages > 1)
                    {
                        add_menu_item(menu, "", ::do_nothing);
                        
                        page_info = scripts\zm\lang\lang::tr2("ms_page_of", (self.transaction_page_index + 1), total_pages, self);
                        add_menu_item(menu, page_info, ::do_nothing);

                        if (self.transaction_page_index > 0)
                            add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::transaction_page_previous);
                        
                        if (self.transaction_page_index < total_pages - 1)
                            add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::transaction_page_next);
                    }
                }
                else
                {
                    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_14", self), ::do_nothing);
                }
            }
        }
    }

    
    add_menu_item(menu, "", ::do_nothing);

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);
}

transaction_page_next()
{
    self.transaction_page_index++;
    self thread open_bank_transactions_menu();
    scripts\zm\playsound::play_menu_scroll_sound(self);
}

transaction_page_previous()
{
    self.transaction_page_index--;
    if (self.transaction_page_index < 0)
        self.transaction_page_index = 0;
    self thread open_bank_transactions_menu();
    scripts\zm\playsound::play_menu_scroll_sound(self);
}

open_bank_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ms_11", self);
    menu = create_menu(title, self);
    menu.parent_menu = "account";

    
    if (!isDefined(self.bank_amount))
    {
        self.bank_amount = 1000;
    }

    
    current_balance = scripts\zm\sqllocal::get_bank_balance(self);
    balance_text = scripts\zm\lang\lang::tr1("ms_18", current_balance, self);
    amount_text = scripts\zm\lang\lang::tr1("ms_19", self.bank_amount, self);

    add_menu_item_value(menu, scripts\zm\lang\lang::tr("ms_bal_lbl", self), ::do_nothing, undefined, current_balance);
    add_menu_item_value(menu, scripts\zm\lang\lang::tr("ms_amt_lbl", self), ::do_nothing, undefined, self.bank_amount);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_inc_1000", self), ::bank_increase_1000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_dec_1000", self), ::bank_decrease_1000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_dep_amt", self), ::bank_deposit_selected);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_wd_amt", self), ::bank_withdraw_selected);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_dep_all", self), ::bank_deposit_all);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ms_wd_all", self), ::bank_withdraw_all);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);
}




bank_increase_1000()
{
    if (!isDefined(self.bank_amount))
        self.bank_amount = 1000;

    
    if (self.bank_amount < 100000)
    {
        self.bank_amount += 1000;
    }

    
    update_bank_menu_display();
}


bank_decrease_1000()
{
    if (!isDefined(self.bank_amount))
        self.bank_amount = 1000;

    
    if (self.bank_amount > 1000)
    {
        self.bank_amount -= 1000;
    }

    
    update_bank_menu_display();
}


bank_deposit_selected()
{
    if (!isDefined(self.bank_amount) || self.bank_amount <= 0)
    {
        self.bank_amount = 1000;
    }

    self thread scripts\zm\sqllocal::bank_deposit(self, self.bank_amount);
    wait 0.5;

    
    update_bank_menu_display();
}


bank_withdraw_selected()
{
    if (!isDefined(self.bank_amount) || self.bank_amount <= 0)
    {
        self.bank_amount = 1000;
    }

    self thread scripts\zm\sqllocal::bank_withdraw(self, self.bank_amount);
    wait 0.5;

    
    update_bank_menu_display();
}


bank_deposit_all()
{
    self thread scripts\zm\sqllocal::bank_deposit_all(self);
    wait 0.5;

    
    update_bank_menu_display();
}


bank_withdraw_all()
{
    self thread scripts\zm\sqllocal::bank_withdraw_all(self);
    wait 0.5;

    
    update_bank_menu_display();
}


update_bank_menu_display()
{
    
    if (isDefined(self.is_updating_bank_display))
        return;

    self.is_updating_bank_display = true;

    
    wait 0.1;

    if (isDefined(self.menu_current))
    {
        
        current_balance = scripts\zm\sqllocal::get_bank_balance(self);

        
        if (self.menu_current.items.size > 0)
        {
            
            
            label = self.menu_current.items[0].label_text;
            if (isDefined(label))
                self.menu_current.items[0].item setTextUnlimited(label + current_balance);
            else
                self.menu_current.items[0].item setValue(current_balance);
        }

        
        if (self.menu_current.items.size > 1)
        {
            
            label = self.menu_current.items[1].label_text;
            if (isDefined(label))
                self.menu_current.items[1].item setTextUnlimited(label + self.bank_amount);
            else
                self.menu_current.items[1].item setValue(self.bank_amount);
        }
    }

    self.is_updating_bank_display = undefined;
}






