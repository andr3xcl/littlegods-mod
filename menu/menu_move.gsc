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

lang(text_es, text_en)
{
    if (scripts\zm\lang\lang::get_lang_code(self) == "es") return text_es;
    return text_en;
}

init_menu(title_es, title_en, parent)
{
    self notify("destroy_current_menu");
    wait 0.1;
    menu = create_menu(self lang(title_es, title_en), self);
    if (isDefined(parent) && parent != "")
        menu.parent_menu = parent;
    return menu;
}

finalize_menu(menu)
{
    show_menu(menu);
    if (isDefined(self.font_position_index))
        menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);
    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        if (isDefined(menu.items) && menu.items.size > 0)
            menu.items[menu.selected].item.color = (1, 1, 1);
    }
    self thread menu_control(menu);
}

add_nav_items(menu)
{
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);
}

call_colorbar(index)
{
    self endon("disconnect");
    level endon("end_game");
    
    
    if (!isDefined(self.hud_zombie_health) || !isDefined(self.hud_zombie_health.bar))
    {
        
        self.saved_color_index = index;
        return;
    }
    
    
    colorbarlist = [];
    colorbarlist[0] = (1, 0, 0);   
    colorbarlist[1] = (0, 1, 0);   
    colorbarlist[2] = (0, 0, 1);   
    colorbarlist[3] = (1, 1, 0);   
    colorbarlist[4] = (1, 0, 1);   
    colorbarlist[5] = (0, 1, 1);   
    colorbarlist[6] = (1, 1, 1);   
    colorbarlist[7] = (0, 0, 0);   
    colorbarlist[8] = (0.5, 0, 0); 
    colorbarlist[9] = (0, 0.5, 0); 
    colorbarlist[10] = (0, 0, 0.5); 
    colorbarlist[11] = (0.5, 0.5, 0); 
    colorbarlist[12] = (0.5, 0, 0.5); 
    colorbarlist[13] = (0, 0.5, 0.5); 
    colorbarlist[14] = (0.75, 0.75, 0.75); 
    colorbarlist[15] = (0.25, 0.25, 0.25); 
    colorbarlist[16] = (1, 0.5, 0);  
    colorbarlist[17] = (0.5, 0.25, 0); 
    colorbarlist[18] = (1, 0.75, 0.8); 
    colorbarlist[19] = (0.5, 0, 0.25); 
    colorbarlist[20] = (0.5, 1, 0.5); 
    
    if (index == 0)
    {
        randomIndex = randomint(colorbarlist.size);
        self.hud_zombie_health.bar.color = colorbarlist[randomIndex];
        
    }
    else if (index >= 1 && index <= 21)
    {
        self.hud_zombie_health.bar.color = colorbarlist[index - 1];
        
    }
}

menu_listener()
{
    self endon("disconnect");
    
    
    wait 1.5;
    
    for (;;)
    {
        
        if (self adsbuttonpressed() && self meleebuttonpressed())
        {
            
            if (!self.menu_open)
            {
                
                self notify("destroy_all_menus");
                
                
                self.menu_open = true;
                self thread open_main_menu();
                
                
                wait 1.0;
            }
        }
        wait 0.05;
    }
}

menu_go_back()
{
    
    if (isDefined(self.is_going_back))
        return;
    
    self.is_going_back = true;
    
    
    if (!isDefined(self.menu_current) || !isDefined(self.menu_current.parent_menu))
    {
        self.is_going_back = undefined;
        return;
    }
    
    parent_type = self.menu_current.parent_menu;
    
    
    self notify("destroy_current_menu");
    wait 0.15; 
    
    
    self.is_going_back = undefined;
    
    
    switch(parent_type)
    {
        case "main":
            self thread open_main_menu(true); 
            break;
        
        case "settings":
            self thread open_settings_menu(true); 
            break;

        case "account":
            self thread open_account_menu();
            break;

        case "developer":
            self thread open_developer_menu(true); 
            break;

        case "bots":
            self thread open_bots_menu();
            break;

        case "public_player":
            self thread open_public_player_menu();
            break;

        case "coop_actions":
            self thread open_coop_actions_menu();
            break;

        case "challenges":
            self thread open_challenges_menu();
            break;

        case "skybases":
            self thread open_skybases_menu();
            break;

        case "mystery_box":
            self thread open_mystery_box_menu();
            break;

        case "box_sites":
            self thread open_box_sites_menu();
            break;

        case "player_abilities":
            self thread open_player_abilities_menu();
            break;

        case "score_editor":
            self thread open_score_editor_menu();
            break;

        case "player":
            self thread open_player_menu(true); 
            break;
        
        case "zombie":
            self thread open_zombie_menu();
            break;

        case "map_tools":
            self thread open_map_tools_menu();
            break;
        
        case "map":
            self thread open_map_menu();
            break;
        
        case "weapons":
            if (isDefined(self.last_weapon_menu))
            {
                if (self.last_weapon_menu == "staffs")
                    self thread open_staffs_menu();
                else
                    self thread open_weapons_menu();
            }
            else
            {
                self thread open_weapons_menu();
            }
            break;
        
        case "mods_littlegods":
        case "littlegods":
            self thread open_mods_littlegods_menu();
            break;
        
        case "performance_mods":
            self thread open_performance_mods_menu();
            break;
        
        case "teleport":
                self thread open_teleport_menu();
                break;
            
        case "teleport_categories":
                self thread open_teleport_categories_menu();
                break;

        case "recent_matches":
            self thread open_recent_matches_menu();
            break;

        case "manage_profiles":
            self thread open_manage_profiles_menu();
            break;

        case "startup_profile":
            self thread open_startup_profile_menu();
            break;
        
        case "save_profiles_0":
        case "save_profiles_1":
        case "save_profiles_2":
            save_type = int(strTok(parent_type, "_")[2]);
            self thread open_save_profiles_menu(save_type);
            break;

        case "match_startup":
            self thread open_startup_match_config_menu();
            break;

        case "match_profiles":
            self thread open_match_profiles_menu();
            break;

        case "match_config_editor":
            if (isDefined(self.hd_editing_mission_cfg) && self.hd_editing_mission_cfg != "")
                self thread open_match_config_editor(self.hd_editing_mission_cfg, true);
            else
                self thread open_match_profiles_menu();
            break;

        case "missions_hub":
            self thread open_missions_hub_menu(self.hd_editing_mission_cfg);
            break;

        case "missions_groups":
            self thread open_missions_groups_menu();
            break;

        case "match_load":
            self thread open_load_match_configs_menu();
            break;

        case "custom_dev_categories":
            self thread open_custom_dev_categories_menu();
            break;

        default:
            self thread open_main_menu(true); 
            break;
    }
}


create_menu(title, player)
{
    
    if (isDefined(player.menu_current))
    {
        player.menu_current menu_destroy();
    }

    
    if (isDefined(player.adding_to_cat))
    {
        if (!isSubStr(title, "["))
            title = "^3[SEL] ^7" + title;
    }
    
    menu = spawnStruct();
    menu.title = title;
    menu.user = player;
    menu.items = [];
    menu.selected = 0;
    menu.open = true;
    
    
    if (isDefined(player.menu_style_index))
    {
        menu.style_index = player.menu_style_index;
    }
    else
    {
        
    menu.active_color = (0, 0, 1); 
    menu.inactive_color = (1, 1, 1); 
    }
    
    
    menu.width = 200;
    
    
    switch(player.menu_position)
    {
        case 0: 
            menu.x_offset = 0;
            menu.y_offset = 120;
            menu.background_horzalign = "left"; 
            menu.background_vertalign = "top";  
            break;
        case 1: 
            menu.x_offset = 0;
            menu.y_offset = -150; 
            menu.background_horzalign = "center";
            menu.background_vertalign = "bottom";
            break;
        case 2: 
            menu.x_offset = 50;
            menu.y_offset = 0;
            menu.background_horzalign = "left";
            menu.background_vertalign = "middle";
            break;
        case 3: 
            menu.x_offset = -50;
            menu.y_offset = 0;
            menu.background_horzalign = "right";
            menu.background_vertalign = "middle";
            break;
        default: 
            menu.x_offset = 0;
            menu.y_offset = 120;
            menu.background_horzalign = "center";
            menu.background_vertalign = "top";
    }
    
    menu.item_height = 20;
    menu.header_height = 25;
    
    
    player.menu_current = menu;
    
    
    menu.background = newClientHudElem(player);
    menu.background.vertalign = menu.background_vertalign;
    menu.background.horzalign = menu.background_horzalign;
    menu.background.x = menu.x_offset;
    menu.background.y = menu.y_offset;
    menu.background.alpha = 0.8;
    menu.background.color = (0, 0, 0);
    menu.background setShader("white", menu.width, menu.header_height + (menu.item_height * 8)); 
    
    
    menu.header_bg = newClientHudElem(player);
    menu.header_bg.vertalign = menu.background_vertalign;
    menu.header_bg.horzalign = menu.background_horzalign;
    menu.header_bg.x = menu.x_offset;
    menu.header_bg.y = menu.y_offset;
    menu.header_bg.alpha = 0.95; 
    menu.header_bg.color = (0.15, 0.15, 0.25); 
    menu.header_bg setShader("white", menu.width, menu.header_height);

    
    menu.header_border_top = newClientHudElem(player);
    menu.header_border_top.vertalign = menu.background_vertalign;
    menu.header_border_top.horzalign = menu.background_horzalign;
    menu.header_border_top.x = menu.x_offset;
    menu.header_border_top.y = menu.y_offset;
    menu.header_border_top.alpha = 1;
    menu.header_border_top.color = (0.8, 0.8, 0.9); 
    menu.header_border_top setShader("white", menu.width, 1); 

    
    menu.title_text = newClientHudElem(player);
    menu.title_text.vertalign = menu.background_vertalign;
    menu.title_text.horzalign = menu.background_horzalign;

    
    if (menu.background_horzalign == "left")
    {
        menu.title_text.x = menu.x_offset + 12; 
        menu.title_text.alignX = "left"; 
    }
    else if (menu.background_horzalign == "right")
    {
        menu.title_text.x = menu.x_offset - 12; 
        menu.title_text.alignX = "right"; 
    }
    else 
    {
        menu.title_text.x = menu.x_offset;
        menu.title_text.alignX = "center"; 
    }

    menu.title_text.y = menu.y_offset + 3;
    menu.title_text.fontscale = 1.5;

    
    hide_title = scripts\zm\style\style_shaders_menu::should_hide_title_for_logo_shader(player);
    menu.title_text.alpha = hide_title ? 0 : 1;
    menu.title_text.color = (1, 1, 1);
    menu.title_text.sort = 2;
    
    if (isDefined(player.menu_glow_enabled) && player.menu_glow_enabled)
    {
        menu.title_text.glowAlpha = 0.1;
        menu.title_text.glowColor = (1, 1, 1);
    }
    
    menu.title_text setTextUnlimited(title);

    
    menu.title_shadow = newClientHudElem(player);
    menu.title_shadow.vertalign = menu.background_vertalign;
    menu.title_shadow.horzalign = menu.background_horzalign;
    
    
    if (menu.background_horzalign == "left")
    {
        menu.title_shadow.x = menu.x_offset + 14; 
        menu.title_shadow.alignX = "left";
    }
    else if (menu.background_horzalign == "right")
    {
        menu.title_shadow.x = menu.x_offset - 10;
        menu.title_shadow.alignX = "right";
    }
    else 
    {
        menu.title_shadow.x = menu.x_offset + 2;
        menu.title_shadow.alignX = "center";
    }
    
    menu.title_shadow.y = menu.y_offset + 5; 
    menu.title_shadow.fontscale = 1.5;
    menu.title_shadow.alpha = 0.4; 
    menu.title_shadow.color = (0, 0, 0); 
    menu.title_shadow.sort = 0; 
    menu.title_shadow setTextUnlimited(title);

    
    menu.selection_bar = newClientHudElem(player);
    menu.selection_bar.vertalign = menu.background_vertalign;
    menu.selection_bar.horzalign = menu.background_horzalign;
    menu.selection_bar.x = menu.x_offset;
    
    
    menu.selection_bar.y = menu.y_offset + menu.header_height;
    menu.selection_bar.alpha = 0.6;
    menu.selection_bar.color = menu.active_color;
    
    
    if (isDefined(menu.style_index))
    {
        menu = apply_menu_style(menu, menu.style_index);
    }

    
    if (isDefined(menu.user) && isDefined(menu.user.transparency_index))
    {
        menu = scripts\zm\style\style_transparecy::apply_transparency(menu, menu.user.transparency_index);
    }

    
    

    if (isDefined(menu.title_text))
    {
        
        hide_title = scripts\zm\style\style_shaders_menu::should_hide_title_for_logo_shader(menu.user);
        menu.title_text.alpha = hide_title ? 0 : 1;
        menu.title_text.sort = 2;
    }

    if (isDefined(menu.title_shadow))
    {
        menu.title_shadow.alpha = hide_title ? 0 : 0.4;
        menu.title_shadow.sort = 0;
    }

    
    if (isDefined(menu.user.font_animation_index) && menu.user.font_animation_index > 0)
    {
        scripts\zm\style\style_font_animation::apply_font_animation(menu, menu.user.font_animation_index);
    }

    return menu;
}

add_menu_item(menu, text, func, arg, arg2, arg3)
{
    item = spawnStruct();
    
    
    item.item = newClientHudElem(menu.user);
    item.item.vertalign = menu.background_vertalign;
    item.item.horzalign = menu.background_horzalign;
    
    
    if (menu.background_horzalign == "left")
    {
        item.item.x = menu.background.x + 15; 
        item.item.alignX = "left"; 
    }
    else if (menu.background_horzalign == "right")
    {
        item.item.x = menu.background.x - 15; 
        item.item.alignX = "right"; 
    }
    else 
    {
        item.item.x = menu.background.x;
        item.item.alignX = "center"; 
    }
    
    
    if (menu.background_vertalign == "top")
    {
        item.item.y = menu.background.y + menu.header_height + (menu.item_height * menu.items.size) + (menu.item_height / 2) - 6;
    }
    else if (menu.background_vertalign == "bottom")
    {
        
        item.item.y = menu.background.y + menu.header_height + (menu.item_height * menu.items.size) + (menu.item_height / 2) - 6;
    }
    else 
    {
        
        total_height = menu.header_height + (menu.item_height * (menu.items.size + 1));
        item.item.y = menu.background.y - (total_height / 2) + menu.header_height + (menu.item_height * menu.items.size) + (menu.item_height / 2) - 6;
    }
    
    item.item.fontscale = 1.2;
    item.item.alpha = 1;

    if (isDefined(menu.user.menu_glow_enabled) && menu.user.menu_glow_enabled)
    {
        item.item.glowAlpha = 0.1;
        
    }
    
    
    if (menu.items.size == 0)
        item.item.color = menu.active_color;
    else
        item.item.color = menu.inactive_color;

    if (isDefined(menu.user.menu_glow_enabled) && menu.user.menu_glow_enabled)
    {
        item.item.glowColor = item.item.color;
    }
    
    item.item setTextUnlimited(text);
    item.func = func;
    item.arg = arg;
    item.arg2 = arg2;
    item.arg3 = arg3;
    item.is_menu = false;
    
    menu.items[menu.items.size] = item;
    return item;
}

add_menu_item_value(menu, text, func, arg, initial_value)
{
    item = spawnStruct();
    
    
    item.item = newClientHudElem(menu.user);
    item.item.vertalign = menu.background_vertalign;
    item.item.horzalign = menu.background_horzalign;
    
    
    if (menu.background_horzalign == "left")
    {
        item.item.x = menu.background.x + 15; 
        item.item.alignX = "left"; 
    }
    else if (menu.background_horzalign == "right")
    {
        item.item.x = menu.background.x - 15; 
        item.item.alignX = "right"; 
    }
    else 
    {
        item.item.x = menu.background.x;
        item.item.alignX = "center"; 
    }
    
    if (menu.background_vertalign == "top")
    {
        item.item.y = menu.background.y + menu.header_height + (menu.item_height * menu.items.size) + (menu.item_height / 2) - 6;
    }
    else if (menu.background_vertalign == "bottom")
    {
        item.item.y = menu.background.y + menu.header_height + (menu.item_height * menu.items.size) + (menu.item_height / 2) - 6;
    }
    else 
    {
        total_height = menu.header_height + (menu.item_height * (menu.items.size + 1));
        item.item.y = menu.background.y - (total_height / 2) + menu.header_height + (menu.item_height * menu.items.size) + (menu.item_height / 2) - 6;
    }
    
    item.item.fontscale = 1.2;
    item.item.alpha = 1;

    if (isDefined(menu.user.menu_glow_enabled) && menu.user.menu_glow_enabled)
    {
        item.item.glowAlpha = 0.1;
    }
    
    
    if (menu.items.size == 0)
        item.item.color = menu.active_color;
    else
        item.item.color = menu.inactive_color;

    if (isDefined(menu.user.menu_glow_enabled) && menu.user.menu_glow_enabled)
    {
        item.item.glowColor = item.item.color;
    }
    
    
    item.label_text = text;
    item.item setTextUnlimited(text + initial_value);
    
    item.func = func;
    item.arg = arg;
    item.is_menu = false;
    
    menu.items[menu.items.size] = item;
    return item;
}

show_menu(menu)
{
    menu.open = true;
    
    
    total_height = menu.header_height + (menu.item_height * menu.items.size);
    menu.background setShader("white", menu.width, total_height);
    
    
    if (isDefined(menu.user))
    {
        menu = scripts\zm\style\style_shaders_menu::apply_menu_shaders(menu);
    }
    
    
    if (!isDefined(menu.selected) || menu.selected < 0 || menu.selected >= menu.items.size || menu.items[menu.selected].item.alpha == 0)
    {
        
        menu.selected = 0; 
        while (menu.selected < menu.items.size && menu.items[menu.selected].item.alpha == 0)
        {
            menu.selected++;
        }
        
        
        if (menu.selected >= menu.items.size)
        {
            menu.selected = 0;
        }
    }
    
    
    if (menu.background_horzalign == "left")
    {
        
        menu.selection_bar.x = menu.background.x;
    }
    else if (menu.background_horzalign == "right")
    {
        
        menu.selection_bar.x = menu.background.x;
    }
    else 
    {
        
        menu.selection_bar.x = menu.background.x;
    }
    
    
    if (menu.background_vertalign == "top")
    {
        
        menu.selection_bar.y = menu.background.y + menu.header_height + (menu.item_height * menu.selected);
    }
    else if (menu.background_vertalign == "bottom")
    {
        
        menu.selection_bar.y = menu.background.y + menu.header_height + (menu.item_height * menu.selected);
    }
    else 
    {
        
        menu.selection_bar.y = menu.background.y - (total_height / 2) + menu.header_height + (menu.item_height * menu.selected);
    }
    
    menu.selection_bar setShader("white", menu.width, menu.item_height);
    
    
    if (isDefined(menu.user) && isDefined(menu.user.selection_shader_index) && menu.user.selection_shader_index >= 0)
    {
        shader_name = scripts\zm\style\style_shaders_menu::get_selector_shader_by_index(menu.user.selection_shader_index);
        menu.selection_bar setShader(shader_name, menu.width, menu.item_height);
    }
    
    
    is_option_blocked = false;
    if (isDefined(menu.items[menu.selected]) && isDefined(menu.items[menu.selected].func))
    {
        borders_active = (menu.user.edge_animation_style_index > 0);
        healthbar_active = menu.user.healthbar_enabled;
        legacy_mods_active = are_legacy_mods_active();
        
        
        if ((menu.items[menu.selected].func == ::toggle_healthbar && !menu.user.healthbar_enabled && borders_active))
        {
            is_option_blocked = true;
        }
        
        else if (menu.items[menu.selected].func == ::cycle_edge_animation_style && menu.user.edge_animation_style_index == 0 && (healthbar_active || legacy_mods_active))
        {
            is_option_blocked = true;
        }
    }
    
    
    for (i = 0; i < menu.items.size; i++)
    {
        if (i == menu.selected)
        {
            menu.items[i].item.color = (1, 1, 1); 
            
            
            if (is_option_blocked)
            {
                menu.selection_bar.color = (1, 0.2, 0.2); 
            }
            else
            {
                menu.selection_bar.color = menu.active_color; 
            }
        }
        else
        {
            menu.items[i].item.color = menu.inactive_color;
        }

        if (isDefined(menu.user.menu_glow_enabled) && menu.user.menu_glow_enabled)
        {
            menu.items[i].item.glowColor = menu.items[i].item.color;
        }
    }
    
    
    if (isDefined(menu.user.font_position_index))
    {
        
        menu = scripts\zm\style\style_font_position::apply_font_position(menu, menu.user.font_position_index);
    }
    
    
    if (isDefined(menu.user.selector_style_index))
    {
        menu.selector_style_index = menu.user.selector_style_index;
        menu = scripts\zm\style\style_selector::apply_selector_style(menu, menu.selector_style_index);
        
        
        if (is_option_blocked && isDefined(menu.selector_elements) && menu.selector_elements.size > 0)
        {
            for (i = 0; i < menu.selector_elements.size; i++)
            {
                if (isDefined(menu.selector_elements[i]))
                {
                    menu.selector_elements[i].color = (1, 0.2, 0.2); 
                }
            }
            
            
            scripts\zm\style\style_selector::update_selector_visuals(menu);
        }
    }
    
    
    if (isDefined(menu.user.edge_animation_style_index))
    {
        menu.edge_animation_style_index = menu.user.edge_animation_style_index;
        menu = scripts\zm\style\style_edge_animation::apply_edge_animation(menu, menu.edge_animation_style_index);
    }
}

menu_scroll(dir)
{
    old_selected = self.selected;

    if (dir == -1)
    {
        if (self.selected == 0)
            self.selected = self.items.size - 1;
        else
            self.selected--;
    }
    else
    {
        if (self.selected == self.items.size - 1)
            self.selected = 0;
        else
            self.selected++;
    }

    _skip_guard = 0;
    while (_skip_guard < self.items.size && self.items[self.selected].item.alpha == 0)
    {
        if (dir == -1)
        {
            if (self.selected == 0)
                self.selected = self.items.size - 1;
            else
                self.selected--;
        }
        else
        {
            if (self.selected == self.items.size - 1)
                self.selected = 0;
            else
                self.selected++;
        }
        _skip_guard++;
    }

    is_option_blocked = false;
    borders_active = (self.user.edge_animation_style_index > 0);
    healthbar_active = self.user.healthbar_enabled;

    if (isDefined(self.items[self.selected].func))
    {
        if (self.items[self.selected].func == ::toggle_healthbar && !self.user.healthbar_enabled && borders_active)
            is_option_blocked = true;
        else if (self.items[self.selected].func == ::cycle_edge_animation_style && self.user.edge_animation_style_index == 0 && healthbar_active)
            is_option_blocked = true;
    }

    if (!isDefined(self.active_color))
        self.active_color = (0.4, 0.7, 1);
    if (!isDefined(self.inactive_color))
        self.inactive_color = (0.6, 0.6, 0.6);

    if (isDefined(self.items[old_selected]))
    {
        self.items[old_selected].item.color = self.inactive_color;
        if (isDefined(self.user.menu_glow_enabled) && self.user.menu_glow_enabled)
            self.items[old_selected].item.glowColor = self.inactive_color;
    }

    if (isDefined(self.items[self.selected]))
    {
        i = self.selected;
        if (is_option_blocked)
        {
            self.items[i].item.color = (1, 1, 1);
            self.selection_bar.color = (1, 0.2, 0.2);

            if (isDefined(self.selector_style_index) && self.selector_style_index > 0 && isDefined(self.selector_elements))
            {
                for (j = 0; j < self.selector_elements.size; j++)
                {
                    if (isDefined(self.selector_elements[j]))
                        self.selector_elements[j].color = (1, 0.2, 0.2);
                }
            }
        }
        else
        {
            selector_color = self.active_color;
            if (self.title == "BANCO" || self.title == "BANK")
            {
                if (self.selected == 2) selector_color = (0.2, 1, 0.2);
                else if (self.selected == 3) selector_color = (1, 0.2, 0.2);
                else if (self.selected == 4 || self.selected == 5) selector_color = (1, 1, 0.2);
                else if (self.selected == 6 || self.selected == 7) selector_color = (0.2, 0.2, 1);
            }

            self.items[i].item.color = (1, 1, 1);
            self.selection_bar.color = selector_color;

            if (isDefined(self.selector_style_index) && self.selector_style_index > 0 && isDefined(self.selector_elements))
            {
                for (j = 0; j < self.selector_elements.size; j++)
                {
                    if (isDefined(self.selector_elements[j]))
                        self.selector_elements[j].color = selector_color;
                }
            }
        }

        if (isDefined(self.user.menu_glow_enabled) && self.user.menu_glow_enabled)
            self.items[i].item.glowColor = self.items[i].item.color;
    }

    self.selection_bar.y = self.background.y + self.header_height + (self.item_height * self.selected);

    if (isDefined(self.user) && isDefined(self.user.selection_shader_index) && self.user.selection_shader_index >= 0)
    {
        shader_name = scripts\zm\style\style_shaders_menu::get_selector_shader_by_index(self.user.selection_shader_index);
        self.selection_bar setShader(shader_name, self.width, self.item_height);
    }

    if (isDefined(self.selector_style_index) && self.selector_style_index > 0)
    {
        scripts\zm\style\style_selector::update_selector_position(self);
        scripts\zm\style\style_selector::update_selector_visuals(self);
    }

    if (isDefined(self.user))
        scripts\zm\playsound::play_menu_scroll_sound(self.user);
    else
        scripts\zm\playsound::play_menu_scroll_sound(self);

    self notify("selector_moved");
}

menu_scroll_up()   { self menu_scroll(-1); }
menu_scroll_down() { self menu_scroll(1);  }

menu_destroy()
{
    
    if (isDefined(self.selector_effect_active) && self.selector_effect_active)
    {
        self.selector_effect_active = false;
        self notify("stop_selector_effect");
    }

    
    if (isDefined(self.edge_animation_active) && self.edge_animation_active)
    {
        self.edge_animation_active = false;
        self notify("stop_edge_animation");
    }

    
    if (isDefined(self.selector_elements))
    {
        for (i = 0; i < self.selector_elements.size; i++)
        {
            if (isDefined(self.selector_elements[i]))
                self.selector_elements[i] destroy();
        }
        self.selector_elements = [];
    }

    
    if (isDefined(self.edge_animation_elements))
    {
        for (i = 0; i < self.edge_animation_elements.size; i++)
        {
            if (isDefined(self.edge_animation_elements[i]))
                self.edge_animation_elements[i] destroy();
        }
        self.edge_animation_elements = [];
    }

    
    if (isDefined(self.background))
        self.background destroy();

    if (isDefined(self.title_text))
        self.title_text destroy();

    if (isDefined(self.title_shadow))
        self.title_shadow destroy();

    if (isDefined(self.header_bg))
        self.header_bg destroy();

    if (isDefined(self.header_border_top))
        self.header_border_top destroy();

    if (isDefined(self.selection_bar))
        self.selection_bar destroy();

    for (i = 0; i < self.items.size; i++)
    {
        if (isDefined(self.items[i].item))
            self.items[i].item destroy();
    }

    self.open = false;
    
    
    self.user.is_going_back = undefined;
    
    
    self notify("destroy_current_menu");
}

close_all_menus()
{
    
    scripts\zm\playsound::play_menu_close_sound(self);

    
    if (isDefined(self.menu_current))
    {
        self.menu_current menu_destroy();
    }
    
    
    self.menu_open = false;
    self.is_going_back = undefined;


    
    self.menu_current = undefined;

    
    wait 0.1;
}


menu_control(menu)
{
    self notify("new_menu_control");
    self endon("new_menu_control");
    self.is_going_back = undefined; 
    self endon("disconnect");
    menu endon("destroy_all_menus");
    menu endon("destroy_current_menu");

    
    menu thread menu_destroy_listener();
    
    
    if (isDefined(menu.selected) && menu.selected >= 0 && menu.selected < menu.items.size)
    {
        is_option_blocked = false;
        borders_active = (menu.user.edge_animation_style_index > 0);
        healthbar_active = menu.user.healthbar_enabled;
        legacy_mods_active = are_legacy_mods_active();
        
        
        if (isDefined(menu.items[menu.selected].func))
        {
            
            if ((menu.items[menu.selected].func == ::toggle_healthbar && !menu.user.healthbar_enabled && borders_active))
            {
                is_option_blocked = true;
            }
            
            else if (menu.items[menu.selected].func == ::cycle_edge_animation_style && menu.user.edge_animation_style_index == 0 && (healthbar_active || legacy_mods_active))
            {
                is_option_blocked = true;
            }
        }
        
        
        if (is_option_blocked)
        {
            menu.selection_bar.color = (1, 0.2, 0.2); 
            
            
            if (isDefined(menu.selector_style_index) && menu.selector_style_index > 0)
            {
                
                if (isDefined(menu.selector_elements) && menu.selector_elements.size > 0)
                {
                    for (i = 0; i < menu.selector_elements.size; i++)
                    {
                        if (isDefined(menu.selector_elements[i]))
                        {
                            menu.selector_elements[i].color = (1, 0.2, 0.2); 
                        }
                    }
                }
                
                
                scripts\zm\style\style_selector::update_selector_visuals(menu);
            }
        }
        else
        {
            menu.selection_bar.color = menu.active_color; 
            
            
            if (isDefined(menu.selector_style_index) && menu.selector_style_index > 0)
            {
                
                if (isDefined(menu.selector_elements) && menu.selector_elements.size > 0)
                {
                    for (i = 0; i < menu.selector_elements.size; i++)
                    {
                        if (isDefined(menu.selector_elements[i]))
                        {
                            menu.selector_elements[i].color = menu.active_color; 
                        }
                    }
                }
                
                
                scripts\zm\style\style_selector::update_selector_visuals(menu);
            }
        }
    }

    for (;;)
    {
        
        wait 0.05;

        if (!menu.open)
            continue;

        if (!isDefined(self.menu_up_button_index)) self.menu_up_button_index = 0;
        if (!isDefined(self.menu_down_button_index)) self.menu_down_button_index = 0;
        if (!isDefined(self.menu_select_button_index)) self.menu_select_button_index = 0;
        if (!isDefined(self.menu_cancel_button_index)) self.menu_cancel_button_index = 1;

        up_pressed = (self.menu_up_button_index == 0 && self actionslotonebuttonpressed()) ||
                     (self.menu_up_button_index == 1 && self adsbuttonpressed()) ||
                     (self.menu_up_button_index == 2 && self actionslotfourbuttonpressed());

        down_pressed = (self.menu_down_button_index == 0 && self actionslottwobuttonpressed()) ||
                       (self.menu_down_button_index == 1 && self attackbuttonpressed()) ||
                       (self.menu_down_button_index == 2 && self secondaryoffhandbuttonpressed());

        select_pressed = (self.menu_select_button_index == 0 && self usebuttonpressed()) ||
                         (self.menu_select_button_index == 1 && self jumpbuttonpressed()) ||
                         (self.menu_select_button_index == 2 && self sprintbuttonpressed()) ||
                         (self.menu_select_button_index == 3 && self fragbuttonpressed());

        cancel_pressed = (self.menu_cancel_button_index == 0 && self stancebuttonpressed()) ||
                         (self.menu_cancel_button_index == 1 && self meleebuttonpressed());

        if (up_pressed || down_pressed || select_pressed || cancel_pressed)
        {
            if (up_pressed)
            {
                menu menu_scroll_up();
                
                
                held_time = 0;
                while ((self.menu_up_button_index == 0 && self actionslotonebuttonpressed()) ||
                       (self.menu_up_button_index == 1 && self adsbuttonpressed()) ||
                       (self.menu_up_button_index == 2 && self actionslotfourbuttonpressed()))
                {
                    wait 0.05;
                    held_time += 0.05;
                    if (held_time > 0.3) 
                    {
                        menu menu_scroll_up();
                        wait 0.1; 
                    }
                }
            }
            else if (down_pressed)
            {
                menu menu_scroll_down();
                
                
                held_time = 0;
                while ((self.menu_down_button_index == 0 && self actionslottwobuttonpressed()) ||
                       (self.menu_down_button_index == 1 && self attackbuttonpressed()) ||
                       (self.menu_down_button_index == 2 && self secondaryoffhandbuttonpressed()))
                {
                    wait 0.05;
                    held_time += 0.05;
                    if (held_time > 0.3) 
                    {
                        menu menu_scroll_down();
                        wait 0.1; 
                    }
                }
            }
            else if (select_pressed)
            {
                
                while ((self.menu_select_button_index == 0 && self usebuttonpressed()) ||
                       (self.menu_select_button_index == 1 && self jumpbuttonpressed()) ||
                       (self.menu_select_button_index == 2 && self sprintbuttonpressed()) ||
                       (self.menu_select_button_index == 3 && self fragbuttonpressed()))
                    wait 0.05;

                menu menu_select_item();
            }
            else if (cancel_pressed && !up_pressed && !down_pressed && !select_pressed)
            {
                
                while ((self.menu_cancel_button_index == 0 && self stancebuttonpressed()) ||
                       (self.menu_cancel_button_index == 1 && self meleebuttonpressed()))
                    wait 0.05;

                self thread menu_go_back();
                scripts\zm\playsound::play_menu_cancel_sound(self);
            }
            
            
            wait 0.05;
        }
    }
}

menu_destroy_listener()
{
    self endon("disconnect");
    
    self.user waittill_any("destroy_all_menus", "destroy_current_menu");
    self menu_destroy();
}
menu_select_item()
{
    item = self.items[self.selected];

    
    is_option_blocked = false;
    if (isDefined(item) && isDefined(item.func))
    {
        borders_active = (self.user.edge_animation_style_index > 0);
        healthbar_active = self.user.healthbar_enabled;
            
        
        if ((item.func == ::toggle_healthbar && !self.user.healthbar_enabled && borders_active))
        {
            is_option_blocked = true;
            self.user iPrintlnBold(scripts\zm\lang\lang::tr("move_blocked_borders", self.user));
            return;
        }
        
        else if (item.func == ::cycle_edge_animation_style && self.user.edge_animation_style_index == 0 && (healthbar_active))
        {
            is_option_blocked = true;
            self.user iPrintlnBold(scripts\zm\lang\lang::tr("move_blocked_healthbar", self.user));
            return;
        }
    }


    if (isDefined(item) && isDefined(item.func) && isDefined(item.item) && item.item.alpha != 0 && !is_option_blocked)
    {
        
        is_sound_option = (item.func == ::cycle_menu_open_sound ||
                          item.func == ::cycle_menu_close_sound ||
                          item.func == ::cycle_menu_scroll_sound ||
                          item.func == ::cycle_menu_select_sound ||
                          item.func == ::cycle_menu_cancel_sound);

        if (!is_sound_option)
        {
            scripts\zm\playsound::play_menu_select_sound(self.user);
        }

        
        self.user.menu_current = self;
        
        
        if (item.func == ::close_all_menus)
        {
            self.user thread close_all_menus();
        }
        else
        {
            
            if (isDefined(self.user.adding_to_cat))
            {
                reg_key = get_registry_key_by_func(item.func);
                if (isDefined(reg_key))
                {
                    if (reg_key == "give_weapon" && isDefined(item.weapon_name))
                    {
                        reg_key = "WPN|" + item.weapon_name;
                    }
                    else if (reg_key == "give_weapon" && isDefined(item.arg))
                    {
                        reg_key = "WPN|" + item.arg;
                    }
                    
                    self.user thread add_item_to_custom_category_from_nav(self.user.adding_to_cat, reg_key);
                    return;
                }
            }
            
            
            if (isDefined(self.user.selecting_match_start_weapon) && self.user.selecting_match_start_weapon)
            {
                
                if (item.func == ::give_specific_weapon_menu || item.func == ::give_random_weapon_menu)
                {
                    
                    w_name = undefined;
                    if (item.func == ::give_random_weapon_menu) w_name = "random";
                    else if (isDefined(item.weapon_name)) w_name = item.weapon_name;
                    else if (isDefined(item.arg)) w_name = item.arg;
                    
                    if (isDefined(w_name))
                    {
                        self.user.selecting_match_start_weapon = undefined; 
                        self.user thread prompt_match_start_weapon_upgrade(self.user.match_config_editing_name, w_name);
                        return;
                    }
                }
            }
            
            
            if (isDefined(self.user.selecting_match_start_weapon_camo) && self.user.selecting_match_start_weapon_camo)
            {
                 if (item.func == ::apply_camo_menu)
                 {
                     camo_idx = undefined;
                     if (isDefined(item.camo_index)) camo_idx = item.camo_index;
                     
                     
                     if (isDefined(camo_idx))
                     {
                         self.user.selecting_match_start_weapon_camo = undefined; 
                         self.user thread match_config_set_weapon_final(camo_idx);
                         return;
                     }
                 }
            }
            
            if (isDefined(item.arg3))
                self.user thread [[item.func]](item.arg, item.arg2, item.arg3);
            else if (isDefined(item.arg2))
                self.user thread [[item.func]](item.arg, item.arg2);
            else if (isDefined(item.arg))
                self.user thread [[item.func]](item.arg);
            else
                self.user thread [[item.func]]();
        }
    }
    
    else if (isDefined(item) && isDefined(item.item) && item.item.alpha == 0)
    {
        self.user iPrintlnBold(scripts\zm\lang\lang::tr("move_option_unavailable", self.user));
    }
}



custom_configbar()
{
    self endon("disconnect");
    self endon("end_configbar");
    level endon("end_game");
    
    
    if (isDefined(self.hud_zombie_health))
    {
        self.hud_zombie_health.width = self.sizeW;
        self.hud_zombie_health.height = self.sizeH;
        
        if (isDefined(self.hud_zombie_health.bar))
        {
            self.hud_zombie_health.bar.width = self.sizeW;
        }
        
        if (isDefined(self.hud_zombie_health_text))
        {
            self.hud_zombie_health_text.fontScale = self.sizeN;
        }
        
        self.hud_zombie_health.alpha = self.shaderON;
    }
    
    
    while(true)
    {
        
        if (isDefined(self.hud_zombie_health))
        {
            self.hud_zombie_health.width = self.sizeW;
            self.hud_zombie_health.height = self.sizeH;
            
            if (isDefined(self.hud_zombie_health.bar))
            {
                self.hud_zombie_health.bar.width = self.sizeW;
            }
            
            if (isDefined(self.hud_zombie_health_text))
            {
                self.hud_zombie_health_text.fontScale = self.sizeN;
            }
            
            self.hud_zombie_health.alpha = self.shaderON;
        }
        
        wait 0.5;
    }
}


do_nothing()
{
    
}


