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
#include scripts\zm\funciones\funciones_bots;
#include scripts\zm\funciones\funciones_world;
#include scripts\zm\funciones\funciones_player;
#include scripts\zm\funciones\funciones_zombies;
#include scripts\zm\funciones\funciones_core;

watch_password_chat()
{
    self endon("disconnect");
    
    for(;;)
    {
        level waittill("say", message, player);
        
        if(player != self)
            continue;
            
        
        if (isDefined(self.is_changing_dev_pass) && self.is_changing_dev_pass)
        {
            self thread watch_dev_password_chat(message);
            continue;
        }
            
        message_lower = toLower(message);
        
        
        pass = "admin";
        if (isDefined(self.dev_password))
            pass = self.dev_password;
            
        if(message_lower == pass)
        {
            if (!isDefined(self.developer_mode_unlocked) || !self.developer_mode_unlocked)
            {
                self.developer_mode_unlocked = true;
                self iPrintlnBold(scripts\zm\lang\lang::tr("ma_1", self));
                
                wait 0.5;
                
                self thread open_developer_menu();
            }
            else
            {
                self iPrintlnBold(scripts\zm\lang\lang::tr("ma_2", self));
                    
                wait 0.5;
                self thread open_developer_menu();
            }
        }
        else if(message_lower == "teleport")
        {
            if (!isDefined(self.developer_mode_unlocked) || !self.developer_mode_unlocked)
            {
                self iPrintlnBold(scripts\zm\lang\lang::tr("ma_3", self));
                continue;
            }

            
            wait 0.2;
            self thread open_teleport_menu();
        }
        
        
        else if(isSubStr(message_lower, "añadir posicion "))
        {
            position_name = getSubStr(message, 16); 
            if(position_name != "" && position_name != " ")
                self thread scripts\zm\funciones\funciones_player::save_position_with_name(position_name);
            else
            {
                self iPrintlnBold(scripts\zm\lang\lang::tr("fp_11", self));
            }
        }
        else if(isSubStr(message_lower, "tp "))
        {
            position_name = getSubStr(message, 3); 
            if(position_name != "" && position_name != " ")
                self thread scripts\zm\funciones\funciones_player::teleport_to_position(position_name);
            else
            {
                self iPrintlnBold(scripts\zm\lang\lang::tr("ma_4", self));
            }
        }
        else if(isSubStr(message_lower, "eliminar posicion "))
        {
            position_name = getSubStr(message, 18); 
            if(position_name != "" && position_name != " ")
                self thread scripts\zm\funciones\funciones_player::delete_position(position_name);
            else
            {
                self iPrintlnBold(scripts\zm\lang\lang::tr("ma_4", self));
            }
        }
        else if(message_lower == "lista posiciones")
        {
            self thread scripts\zm\funciones\funciones_player::list_saved_positions();
        }
    }
}


toggle_night_mode()
{
    
    if (isDefined(self.is_toggling_night_mode))
    {
        wait 0.1; 
        return;
    }
    
    self.is_toggling_night_mode = true;
    
    self.night_mode_enabled = !self.night_mode_enabled;
    
    if (self.night_mode_enabled)
    {
        
        if (!isDefined(self.night_mode_darkness) || self.night_mode_darkness < 4.5)
            self.night_mode_darkness = 4.5;
        
        self thread night_mode_toggle(self.night_mode_filter);
        
        self setclientdvar("r_exposureValue", self.night_mode_darkness);
    }
    else
    {
        
        self thread disable_night_mode();
    }
    
    
    if (isDefined(self.menu_current))
    {
        
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_night_mode)
            {
                status = self.night_mode_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("ma_31", status, self));
            }
            
            else if (self.menu_current.items[i].func == ::cycle_night_filter)
            {
                self.menu_current.items[i].item.alpha = self.night_mode_enabled ? 1 : 0;
            }
            
            else if (self.menu_current.items[i].func == ::cycle_night_darkness)
            {
                self.menu_current.items[i].item.alpha = self.night_mode_enabled ? 1 : 0;
            }
        }
    }
    
    
    wait 0.2;
    self.is_toggling_night_mode = undefined;
}

toggle_healthbar()
{
    
    if (isDefined(self.is_toggling_healthbar))
    {
        wait 0.1;
        return;
    }

    
    if (!self.healthbar_enabled && are_legacy_mods_active())
    {
        
        legacy_was_disabled = self disable_all_legacy_mods();

        if (legacy_was_disabled)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("ma_58", self));
        self iPrintlnBold(scripts\zm\lang\lang::tr("ma_59", self));
            wait 0.2; 
        }
    }
    
    
    if (!self.healthbar_enabled && self.edge_animation_style_index > 0)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("ma_60", self));
        self iPrintlnBold(scripts\zm\lang\lang::tr("ma_61", self));
        self playsound("menu_error");
        return;
    }

    
    if (!self.healthbar_enabled && scripts\zm\style\style_shaders_menu::has_active_shaders(self))
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("ma_60", self));
        self iPrintlnBold(scripts\zm\lang\lang::tr("ma_62", self));
        self playsound("menu_error");
        return;
    }

    
    self.is_toggling_healthbar = true;
    
    self.healthbar_enabled = !self.healthbar_enabled;
    
    if (self.healthbar_enabled)
    {

        
        if (self.healthbar_position == "left")
            functions = 2;
        else if (self.healthbar_position == "top_left")
            functions = 3;
        else
            functions = 1; 
        self thread bar_funtion_and_toogle(functions);
    }
    else
    {
        
        if (isDefined(self.health_bar))
        {
            self notify("endbar_health");
            self thread bar_funtion_and_toogle(100);
        }
    }
    
    
    if (isDefined(self.menu_current))
    {
        status = self.healthbar_enabled ? "ON" : "OFF";
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_healthbar)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr(self.healthbar_enabled ? "str_status_on" : "str_status_off", self));
                break;
            }
        }
        
        
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_healthbar_position ||
                self.menu_current.items[i].func == ::toggle_healthbar_shader || self.menu_current.items[i].func == ::cycle_healthbar_width || 
                self.menu_current.items[i].func == ::cycle_healthbar_height || 
                self.menu_current.items[i].func == ::cycle_healthbar_font_scale ||
                self.menu_current.items[i].func == ::toggle_healthbar_zombie_bar)
            {
                self.menu_current.items[i].item.alpha = self.healthbar_enabled ? 1 : 0;
            }
        }
    }
    
    
    wait 0.2;
    self.is_toggling_healthbar = undefined;
}

toggle_healthbar_shader()
{
    if (!isDefined(self.healthbar_shader))
        self.healthbar_shader = false;

    self.healthbar_shader = !self.healthbar_shader;
    
    if (self.healthbar_enabled)
        self thread bar_funtion_and_toogle(0);
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_healthbar_shader)
            {
                status = self.healthbar_shader ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("ma_57", self) + status);
                break;
            }
        }
    }
}

toggle_fog()
{
    if (isDefined(self.is_toggling_fog))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_fog = true;
    if (!isDefined(self.fog_enabled))
        self.fog_enabled = false;

    self.fog_enabled = !self.fog_enabled;
    // fog_enabled == true => niebla visible; false => sin niebla
    self scripts\zm\night_mode::_apply_fog_state(!self.fog_enabled);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_fog)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr(self.fog_enabled ? "str_fog_on" : "str_fog_off", self));
                break;
            }
        }
    }

    wait 0.2;
    self.is_toggling_fog = undefined;
}


toggle_healthbar_zombie_bar()
{
    if (!self.healthbar_enabled)
        return;

    self.healthbar_zombie_bar_enabled = !is_true(self.healthbar_zombie_bar_enabled);

    if (!self.healthbar_zombie_bar_enabled)
    {
        if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bar))
            self.hb_zombie_bar.bar.alpha = 0;
    }

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_healthbar_zombie_bar)
            {
                zombie_status = self.healthbar_zombie_bar_enabled ? "ON" : "OFF";
                label = scripts\zm\lang\lang::tr1("ma_34", zombie_status, self);
                self.menu_current.items[i].item setTextUnlimited(label);
                break;
            }
        }
    }
}

toggle_language(source_menu)
{
    
    if (isDefined(self.is_toggling_language))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_language = true;

    if (!isDefined(self.langLEN))
        self.langLEN = 0;
    self.langLEN = (self.langLEN + 1) % scripts\zm\lang\lang::get_lang_count();
    
    
    self.language_defined = true;
    
    
    scripts\zm\sqllocal::save_language_only(self);

    
    if (isDefined(source_menu) && source_menu == "account")
    {
        self thread open_account_menu();
    }
    else if (isDefined(source_menu) && source_menu == "first_time")
    {
        
        self iPrintLnBold(scripts\zm\lang\lang::tr("lang_set_msg", self));
        
        wait 0.5;
        self thread open_main_menu();
    }
    else
    {
        
        self thread open_settings_menu(true, 0);
    }

    
    wait 0.5;
    self.is_toggling_language = undefined;
}

open_developer_menu(is_returning)
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    if (!isDefined(self.developer_mode_unlocked) || !self.developer_mode_unlocked)
    {
        self thread close_all_menus();
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_5", self));
        if (isDefined(self.dev_password) && self.dev_password == "admin")
        {
            wait 2;
            self iPrintLn(scripts\zm\lang\lang::tr("ma_6", self));
        }
        return;
    }

    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(self.target_round))
        self.target_round = level.round_number;

    menu = create_menu("DEVELOPER", self);
    menu.parent_menu = "main";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m1", self),      ::open_player_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m2", self),       ::open_zombie_menu);
    add_menu_item(menu, "Bots",                 ::open_bots_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m3", self),         ::open_map_tools_menu);
    add_menu_item(menu, "Config.gods",          ::open_match_profiles_menu);
    if (!isDefined(self.adding_to_cat))
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m4", self),   ::open_custom_dev_categories_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("reg_photo", self), scripts\zm\funciones\funciones_core::toggle_photo_mode);
    if (isDefined(self.adding_to_cat))
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m5", self), ::cancel_nav_selection);
    else
        add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),           ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),          ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);
    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
    }
    menu.items[menu.selected].item.color = (1, 1, 1);
    self thread menu_control(menu);
}



request_developer_password()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    
    self thread close_all_menus();
    wait 0.2;
    
    
    self.password_hud = newClientHudElem(self);
    self.password_hud.horzalign = "center";
    self.password_hud.vertalign = "middle";
    self.password_hud.alignX = "center";
    self.password_hud.alignY = "middle";
    self.password_hud.x = 0;
    self.password_hud.y = 0;
    self.password_hud.fontScale = 1.5;
    self.password_hud.alpha = 1;
    self.password_hud.color = (1, 1, 0); 
    self.password_hud.hidewheninmenu = false;

    self.password_hud setTextUnlimited(scripts\zm\lang\lang::tr("ma_32", self));

    
    wait 5;

    if (isDefined(self.password_hud))
    {
        self.password_hud destroy();
        self.password_hud = undefined;
    }
}


toggle_player_health_display()
{
    
    borders_active = (self.edge_animation_style_index > 0);
    healthbar_active = self.healthbar_enabled;
    legacy_mods_active = are_legacy_mods_active();

    if (!level.player_health_display.enabled && (borders_active || healthbar_active || scripts\zm\style\style_shaders_menu::has_active_shaders(self)))
    {
        
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_7", self));
        return;
    }

    
    if (!level.player_health_display.enabled && legacy_mods_active)
    {
        
        
    }

    scripts\zm\legacy_mods_performance::lmp_toggle_player_health(self);

    
    if (isDefined(self.menu_current) && (self.menu_current.title == "VIDA JUGADOR" || self.menu_current.title == "PLAYER HEALTH"))
    {
        
        if (isDefined(self.menu_current.items[0]) && isDefined(self.menu_current.items[0].item))
        {
            status = level.player_health_display.enabled ? "ON" : "OFF";
            lbl = scripts\zm\lang\lang::tr("ma_35", self);
            self.menu_current.items[0].item setTextUnlimited(lbl + status);
        }
        
        update_config_menu_visibility(self.menu_current);
    }
    else
    {
        
        wait 0.1;
        if (isDefined(self.menu_current))
        {
            self notify("destroy_current_menu");
            self thread open_player_health_config_menu();
        }
    }
}

toggle_zombie_health_display()
{
    
    borders_active = (self.edge_animation_style_index > 0);
    healthbar_active = self.healthbar_enabled;

    if (!level.zombie_health_display.enabled && (borders_active || healthbar_active || scripts\zm\style\style_shaders_menu::has_active_shaders(self)))
    {
        
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_7", self));
        return;
    }

    scripts\zm\legacy_mods_performance::lmp_toggle_zombie_health(self);

    
    if (isDefined(self.menu_current) && (self.menu_current.title == "VIDA ZOMBIE" || self.menu_current.title == "ZOMBIE HEALTH"))
    {
        
        if (isDefined(self.menu_current.items[0]) && isDefined(self.menu_current.items[0].item))
        {
            status = level.zombie_health_display.enabled ? "ON" : "OFF";
            lbl = scripts\zm\lang\lang::tr("ma_35", self);
            self.menu_current.items[0].item setTextUnlimited(lbl + status);
        }
        
        update_config_menu_visibility(self.menu_current);
    }
    else
    {
        
        wait 0.1;
        if (isDefined(self.menu_current))
        {
            self notify("destroy_current_menu");
            self thread open_zombie_health_config_menu();
        }
    }
}

toggle_zombie_counter_display()
{
    
    borders_active = (self.edge_animation_style_index > 0);
    healthbar_active = self.healthbar_enabled;

    if (!level.zombie_counter_display.enabled && (borders_active || healthbar_active || scripts\zm\style\style_shaders_menu::has_active_shaders(self)))
    {

        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_7", self));
        return;
    }

    scripts\zm\legacy_mods_performance::lmp_toggle_zombie_counter(self);

    
    if (isDefined(self.menu_current) && (self.menu_current.title == "CONTADOR ZOMBIES" || self.menu_current.title == "ZOMBIE COUNTER"))
    {
        
        if (isDefined(self.menu_current.items[0]) && isDefined(self.menu_current.items[0].item))
        {
            status = level.zombie_counter_display.enabled ? "ON" : "OFF";
            lbl = scripts\zm\lang\lang::tr("ma_35", self);
            self.menu_current.items[0].item setTextUnlimited(lbl + status);
        }
        
        update_config_menu_visibility(self.menu_current);
    }
    else
    {
        
        wait 0.1;
        if (isDefined(self.menu_current))
        {
            self notify("destroy_current_menu");
            self thread open_zombie_counter_config_menu();
        }
    }
}






toggle_player_health_gradient()
{
    level.player_health_display.color_gradient_enabled = !level.player_health_display.color_gradient_enabled;

    
    if (isDefined(self.menu_current) && (self.menu_current.title == "VIDA JUGADOR" || self.menu_current.title == "PLAYER HEALTH"))
    {
        
        if (isDefined(self.menu_current.items[4]) && isDefined(self.menu_current.items[4].item))
        {
            gradient_status = level.player_health_display.color_gradient_enabled ? "ON" : "OFF";
            self.menu_current.items[4].item setTextUnlimited(scripts\zm\lang\lang::tr1("ma_33", gradient_status, self));
        }
    }
}

toggle_zombie_health_gradient()
{
    level.zombie_health_display.color_gradient_enabled = !level.zombie_health_display.color_gradient_enabled;

    
    if (isDefined(self.menu_current) && (self.menu_current.title == "VIDA ZOMBIE" || self.menu_current.title == "ZOMBIE HEALTH"))
    {
        
        if (isDefined(self.menu_current.items[4]) && isDefined(self.menu_current.items[4].item))
        {
            gradient_status = level.zombie_health_display.color_gradient_enabled ? "ON" : "OFF";
            self.menu_current.items[4].item setTextUnlimited(scripts\zm\lang\lang::tr1("ma_33", gradient_status, self));
        }
    }
}

open_weapons_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    
    title = scripts\zm\lang\lang::tr("ma_36", self);
    if (isDefined(self.selecting_match_start_weapon) && self.selecting_match_start_weapon)
    {
        title = "^3[SEL] ^7" + title;
    }
    
    menu = create_menu(title, self);
    menu.parent_menu = "player";
    
    if (!isDefined(self.selecting_match_start_weapon))
    {
        unlimited_ammo_status = (isDefined(self.unlimited_ammo) && self.unlimited_ammo) ? "ON" : "OFF";
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_unlim_ammo", self) + unlimited_ammo_status, scripts\zm\funciones\funciones_player::toggle_unlimited_ammo);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_random", self), ::give_random_weapon_menu);

    if (!isDefined(self.selecting_match_start_weapon))
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_upgrade", self), ::upgrade_current_weapon_menu);

        insta_reload_status = (isDefined(self.insta_reload_enabled) && self.insta_reload_enabled) ? "ON" : "OFF";
        add_menu_item(menu, "Insta-Reload: " + insta_reload_status, scripts\zm\funciones\funciones_player::toggle_insta_reload);

        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_drop", self), scripts\zm\funciones\funciones_player::drop_current_weapon);

        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_camos", self), ::open_camo_menu);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_grp1", self), ::open_weapons_submenu, 1);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_grp2", self), ::open_weapons_submenu, 2);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_grp3", self), ::open_weapons_submenu, 3);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_grp4", self), ::open_weapons_submenu, 4);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_wpn_grp5", self), ::open_weapons_submenu, 5);
    if (!isDefined(self.selecting_match_start_weapon))
        add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);
    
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



give_random_weapon_menu()
{
    self thread scripts\zm\weapon::GiveRandomWeapon();
}


upgrade_current_weapon_menu()
{
    self thread scripts\zm\weapon::Upgrade_arma(undefined);
}


open_weapons_submenu(group_index)
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    menu = self init_menu("ARMAS - GRUPO " + group_index, "WEAPONS - GROUP " + group_index, "weapons");

    starts = []; starts[1] = 1; starts[2] = 8; starts[3] = 15; starts[4] = 22; starts[5] = 29;
    ends = []; ends[1] = 7; ends[2] = 14; ends[3] = 21; ends[4] = 28; ends[5] = level.weaponList.size;

    start_i = starts[group_index];
    end_i = ends[group_index];
    if (end_i > level.weaponList.size) end_i = level.weaponList.size;

    for (i = start_i; i <= end_i; i++)
    {
        if (isDefined(level.weaponList[i]))
        {
            weapon_name = level.weaponList[i];
            display_name = get_weapon_display_name(weapon_name);
            menu.items[menu.items.size] = create_weapon_menu_item(menu, display_name, weapon_name);
        }
    }

    if (!isDefined(self.selecting_match_start_weapon))
        add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    self finalize_menu(menu);
}

create_weapon_menu_item(menu, display_name, weapon_name)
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
    
    if (menu.items.size == 0)
        item.item.color = menu.active_color;
    else
        item.item.color = menu.inactive_color;
    
    item.item setTextUnlimited(display_name);
    item.weapon_name = weapon_name;
    item.func = ::give_specific_weapon_menu;
    item.is_menu = false;
    
    return item;
}


give_specific_weapon_menu(weapon_name)
{
    if (!isDefined(weapon_name))
    {
        if (isDefined(self.menu_current) && isDefined(self.menu_current.items[self.menu_current.selected]))
            weapon_name = self.menu_current.items[self.menu_current.selected].weapon_name;
    }
    
    if (isDefined(weapon_name))
    {
        self thread scripts\zm\weapon::GiveSpecificWeapon(weapon_name);
    }
}


get_weapon_display_name(weapon_name)
{
    
    display_name = weapon_name;
    
    
    display_name = strTok(display_name, "_")[0];
    
    
    switch(weapon_name)
    {
        case "raygun_mark2_zm": return "Ray Gun Mark II";
        case "ray_gun_zm": return "Ray Gun";
        case "galil_zm": return "Galil";
        case "hamr_zm": return "HAMR";
        case "rpd_zm": return "RPD";
        case "usrpg_zm": return "RPG";
        case "m32_zm": return "M32 (War Machine)";
        case "python_zm": return "Python";
        case "judge_zm": return "Judge";
        case "ak74u_zm": return "AK74u";
        case "tar21_zm": return "TAR-21";
        case "m16_zm": return "M16";
        case "xm8_zm": return "M8A1";
        case "srm1216_zm": return "M1216";
        case "870mcs_zm": return "Remington 870";
        case "dsr50_zm": return "DSR 50";
        case "barretm82_zm": return "Barrett M82";
        case "type95_zm": return "Type 95";
        case "qcw05_zm": return "Chicom";
        case "saiga12_zm": return "S12";
        case "mp5k_zm": return "MP5K";
        case "fnfal_zm": return "FAL";
        case "kard_zm": return "Kap 40";
        case "beretta93r_zm": return "B23R";
        case "fivesevendw_zm": return "Five-Seven DW";
        case "fiveseven_zm": return "Five-Seven";
        case "rottweil72_zm": return "Olympia";
        case "saritch_zm": return "SMR";
        case "m14_zm": return "M14";
        case "knife_ballistic_zm": return "Ballistic Knife";
        case "m1911_zm": return "M1911";
        case "svu_zm": return "SVU";
        case "thompson_zm": return "Thompson";
        case "pdw57_zm": return "PDW-57";
        case "uzi_zm": return "Uzi";
        case "gl_tar21_zm": return "TAR-21 (GL)";
        case "ak47_zm": return "AK-47";
        case "lsat_zm": return "LSAT";
        case "minigun_alcatraz_zm": return "Death Machine";
        case "knife_ballistic_bowie_zm": return "Ballistic Bowie";
        case "knife_ballistic_no_melee_zm": return "Ballistic (No Melee)";
        case "blundergat_zm": return "Blundergat";
        case "blundersplat_zm": return "Acid Gat";
        case "ballista_zm": return "Ballista";
        case "ak74u_extclip_zm": return "AK74u (Ext)";
        case "mp40_zm": return "MP40";
        case "mp40_stalker_zm": return "MP40 (Stalker)";
        case "evoskorpion_zm": return "Skorpion EVO";
        case "mp44_zm": return "STG-44";
        case "scar_zm": return "SCAR";
        case "ksg_zm": return "KSG";
        case "mg08_zm": return "MG08";
        case "c96_zm": return "C96";
        case "beretta93r_extclip_zm": return "B23R (Ext)";
        case "an94_zm": return "AN-94";
        case "rnma_zm": return "Remington New Model";
        case "slowgun_zm": return "Paralyzer";
        default: return display_name;
    }
}


open_staffs_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("ma_37", self);
    menu = create_menu(title, self);
    menu.parent_menu = "player";
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_63", self), ::give_staff_fire);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_64", self), ::give_staff_ice);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_65", self), ::give_staff_wind);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_66", self), ::give_staff_lightning);
    add_menu_item(menu, scripts\zm\lang\lang::tr("reg_staff_upg", self), ::upgrade_current_staff);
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



give_staff_fire()
{
    self thread scripts\zm\weapon::weapon_baston_fire();
}

give_staff_ice()
{
    self thread scripts\zm\weapon::weapon_baston_hielo();
}

give_staff_wind()
{
    self thread scripts\zm\weapon::weapon_baston_aire();
}

give_staff_lightning()
{
    self thread scripts\zm\weapon::weapon_baston_relampago();
}


upgrade_current_staff()
{
    self thread scripts\zm\weapon::upgrade_baston_zm();
}


open_camo_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("ma_38", self);
    menu = create_menu(title, self);
    menu.parent_menu = "weapons";
    
    
    available_camos = scripts\zm\weapon::get_available_camos_for_map();
    
    
    for (i = 0; i < available_camos.size; i++)
    {
        camo_index = available_camos[i];
        camo_name = get_camo_display_name(camo_index, self.langLEN);
        
        
        item = add_menu_item(menu, camo_name, ::apply_camo_menu);
        item.camo_index = camo_index;
    }
    
    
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



apply_camo_menu()
{
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items[self.menu_current.selected]))
    {
        camo_index = self.menu_current.items[self.menu_current.selected].camo_index;
        if (isDefined(camo_index))
        {
            self thread scripts\zm\weapon::apply_weapon_camo(camo_index);
        }
    }
}


get_camo_display_name(camo_index, lang_index)
{
    switch(camo_index)
    {
        case 39:
            return "OG PAP";
        case 40:
            return "MOB PAP";
        case 41:
            return "Aqua";
        case 42:
            return "Breach";
        case 43:
            return "Coyote";
        case 44:
            return "Glam";
        case 45:
            return "Origins PAP";
        default:
            return "Unknown";
    }
}









give_perk_jugger_menu()
{
    self thread scripts\zm\weapon::give_perks_jugger();
}

give_perk_revive_menu()
{
    self thread scripts\zm\weapon::give_perks_revive();
}

give_perk_speed_menu()
{
    self thread scripts\zm\weapon::give_perks_speed();
}

give_perk_doubletap_menu()
{
    self thread scripts\zm\weapon::give_perks_dobletap();
}

give_perk_staminup_menu()
{
    self thread scripts\zm\weapon::give_perks_correr();
}

give_perk_mule_menu()
{
    self thread scripts\zm\weapon::give_perks_mule();
}

give_perk_cherry_menu()
{
    self thread scripts\zm\weapon::give_perks_cherry();
}

give_perk_deadshot_menu()
{
    self thread scripts\zm\weapon::give_perks_deashot();
}

give_perk_phd_menu()
{
    self thread scripts\zm\weapon::give_perks_phd();
}

give_perk_vulture_menu()
{
    self thread scripts\zm\weapon::give_perk_sensor();
}

give_perk_tombstone_menu()
{
    self thread scripts\zm\weapon::give_perk_tumba();
}

give_perk_whoswho_menu()
{
    self thread scripts\zm\weapon::give_perk_whoswho();
}

give_all_perks_menu()
{
    self thread scripts\zm\weapon::func_GiveAllPerks();
}






open_enemies_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("ma_39", self);
    menu = create_menu(title, self);
    menu.parent_menu = "zombie";
    
    
    map = getDvar("ui_zm_mapstartlocation");
    mapname = toLower(getDvar("mapname"));
    has_dogs = (isDefined(level.dog_spawners) && level.dog_spawners.size > 0);
    
    if (has_dogs)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m6", self), scripts\zm\funciones\funciones_zombies::spawn_hellhound_action);
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m7", self), scripts\zm\funciones\funciones_zombies::cancel_dogs_action);
    }
    if (map == "tomb" || mapname == "zm_tomb")
    {
        add_menu_item(menu, "Spawn Panzer Soldat", ::spawn_panzer_menu);
    }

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

spawn_panzer_menu()
{
    self thread scripts\zm\weapon::spawn_panzer_soldat();
    self iPrintlnBold(scripts\zm\lang\lang::tr("ma_8", self));
}

spawn_hellhound_menu()
{
    self thread scripts\zm\weapon::spawn_hellhounds(1);
}

spawn_dog_round_menu()
{
    self thread scripts\zm\weapon::spawn_dog_round();
}






















open_player_menu(is_returning)
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t113", self), self);
    menu.parent_menu = "developer";

    coop_lbl = self scripts\zm\funciones\funciones_player::_get_coop_target_label(self.langLEN);

    add_menu_item(menu, coop_lbl,                scripts\zm\funciones\funciones_player::cycle_coop_target);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m8", self), ::open_coop_actions_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m9", self),  ::open_player_abilities_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m10", self), ::open_player_gear_menu);
    add_menu_item(menu, "Teleport",              ::open_teleport_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m11", self),        ::open_advanced_mods_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),                ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),           ::close_all_menus);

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

open_bots_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    bots = scripts\zm\funciones\funciones_bots::_get_active_bots();
    bot_god_status = (isDefined(level.hd_bots_godmode) && level.hd_bots_godmode) ? "ON" : "OFF";
    bot_ai_status = (!isDefined(level.hd_bots_ai_enabled) || level.hd_bots_ai_enabled) ? "ON" : "OFF";

    menu = create_menu("BOTS", self);
    menu.parent_menu = "developer";

    add_menu_item(menu, scripts\zm\lang\lang::tr("fb_10", self) + bots.size,           scripts\zm\funciones\funciones_bots::bot_count_noop);
    add_menu_item(menu, scripts\zm\lang\lang::tr("fb_11", self) + bot_ai_status,        scripts\zm\funciones\funciones_bots::toggle_bots_ai);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m12", self),                ::open_bots_settings_menu);
    add_menu_item(menu, "^2+ Spawn Bot",                          scripts\zm\funciones\funciones_bots::spawn_bot_action);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m13", self),                     scripts\zm\funciones\funciones_bots::kick_one_bot_action);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m14", self),              scripts\zm\funciones\funciones_bots::kick_all_bots_action);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m15", self),                  scripts\zm\funciones\funciones_bots::teleport_bots_to_me);
    add_menu_item(menu, scripts\zm\lang\lang::tr("fb_12", self) + bot_god_status,       scripts\zm\funciones\funciones_bots::toggle_bots_godmode);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m16", self),                  scripts\zm\funciones\funciones_bots::give_bots_points);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m17", self),                     scripts\zm\funciones\funciones_bots::give_bots_current_weapon);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m18", self),               scripts\zm\funciones\funciones_bots::revive_all_bots);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),      ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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

open_bots_settings_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    scripts\zm\funciones\funciones_bots::_bot_ensure_settings();

    menu = create_menu(scripts\zm\lang\lang::tr("ma_40", self), self);
    menu.parent_menu = "bots";

    hp_lbl    = (scripts\zm\lang\lang::tr("fb_13", self)) + level.hd_bot_max_health;
    ammo_lbl  = scripts\zm\funciones\funciones_bots::_bot_get_ammo_mode_label(scripts\zm\lang\lang::get_lang_code(self));
    spd_lbl   = (scripts\zm\lang\lang::tr("fb_14", self)) + level.hd_bot_speed_scale + "x";
    aim_lbl   = scripts\zm\funciones\funciones_bots::_bot_get_aim_mode_label(scripts\zm\lang\lang::get_lang_code(self));

    rev_lbl   = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_revive, "bot_flag_revive");
    perk_lbl  = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_perks, "bot_flag_perks");
    pap_lbl   = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_pap, "bot_flag_pap");
    weap_lbl  = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_weapons, "bot_flag_weapons");
    door_lbl  = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_doors, "bot_flag_doors");
    rep_lbl   = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_repair, "bot_flag_repair");
    nade_lbl  = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_grenades, "bot_flag_grenades");
    pu_lbl    = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_powerups, "bot_flag_powerups");
    foll_lbl  = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_follow_owner, "bot_flag_follow");
    flee_lbl  = self scripts\zm\funciones\funciones_bots::_bot_toggle_flag_lbl(level.hd_bot_can_flee, "bot_flag_flee");

    add_menu_item(menu, hp_lbl,   scripts\zm\funciones\funciones_bots::cycle_bot_health);
    add_menu_item(menu, ammo_lbl, scripts\zm\funciones\funciones_bots::cycle_bot_ammo_mode);
    add_menu_item(menu, spd_lbl,  scripts\zm\funciones\funciones_bots::cycle_bot_speed);
    add_menu_item(menu, aim_lbl,  scripts\zm\funciones\funciones_bots::cycle_bot_aim_mode);
    add_menu_item(menu, rev_lbl,  scripts\zm\funciones\funciones_bots::toggle_bot_can_revive);
    add_menu_item(menu, perk_lbl, scripts\zm\funciones\funciones_bots::toggle_bot_can_perks);
    add_menu_item(menu, pap_lbl,  scripts\zm\funciones\funciones_bots::toggle_bot_can_pap);
    add_menu_item(menu, weap_lbl, scripts\zm\funciones\funciones_bots::toggle_bot_can_weapons);
    add_menu_item(menu, door_lbl, scripts\zm\funciones\funciones_bots::toggle_bot_can_doors);
    add_menu_item(menu, rep_lbl,  scripts\zm\funciones\funciones_bots::toggle_bot_can_repair);
    add_menu_item(menu, nade_lbl, scripts\zm\funciones\funciones_bots::toggle_bot_can_grenades);
    add_menu_item(menu, pu_lbl,   scripts\zm\funciones\funciones_bots::toggle_bot_can_powerups);
    add_menu_item(menu, foll_lbl, scripts\zm\funciones\funciones_bots::toggle_bot_follow_owner);
    add_menu_item(menu, flee_lbl, scripts\zm\funciones\funciones_bots::toggle_bot_can_flee);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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


open_player_abilities_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    ts_scales = [];
    ts_scales[0] = 1.0; ts_scales[1] = 1.5; ts_scales[2] = 2.0; ts_scales[3] = 0.5; ts_scales[4] = 0.25;
    ts_idx = isDefined(self.timescale_index) ? self.timescale_index : 0;
    ts_lbl = "x" + ts_scales[ts_idx];

    godmode_status = (isDefined(self.godmode_enabled) && self.godmode_enabled) ? "ON" : "OFF";
    speed_status = (isDefined(self.speed_boost_enabled) && self.speed_boost_enabled) ? "ON" : "OFF";
    super_jump_status = (isDefined(self.super_jump_enabled) && self.super_jump_enabled) ? "ON" : "OFF";
    fc_status = (isDefined(self.free_camera_enabled) && self.free_camera_enabled) ? "ON" : "OFF";
    tpp_status = (isDefined(self.TPP) && self.TPP) ? "ON" : "OFF";
    tpp_ang = isDefined(self.hd_tpp_angle) ? self.hd_tpp_angle : 0;
    fov_val = isDefined(self.hd_fov_val) ? self.hd_fov_val : 65;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t114", self), self);
    menu.parent_menu = "player";

    add_menu_item(menu, "God Mode: " + godmode_status,       scripts\zm\funciones\funciones_player::toggle_godmode);
    add_menu_item(menu, "Score",                             ::open_score_editor_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_88", self) + speed_status,     scripts\zm\funciones\funciones_player::toggle_speed);
    add_menu_item(menu, "Super Jump: " + super_jump_status,  scripts\zm\funciones\funciones_player::toggle_super_jump);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m19", self) + ts_lbl,       scripts\zm\funciones\funciones_core::cycle_timescale);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m20", self) + fc_status,        scripts\zm\funciones\funciones_player::toggle_free_camera);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m21", self) + tpp_status,    scripts\zm\funciones\funciones_player::ThirdPerson);
    add_menu_item(menu, scripts\zm\lang\lang::tr("fp_74", self) + tpp_ang,  scripts\zm\funciones\funciones_player::cycle_third_person_angle);
    add_menu_item(menu, "FOV: ^5" + fov_val,                 scripts\zm\funciones\funciones_player::cycle_fov);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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


open_player_gear_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    map = getDvar("ui_zm_mapstartlocation");
    mapname = toLower(getDvar("mapname"));
    has_shield = (mapname == "zm_transit" || mapname == "zm_prison" || mapname == "zm_tomb");
    menu = create_menu(scripts\zm\lang\lang::tr("ma_t115", self), self);
    menu.parent_menu = "player";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m22", self),          ::open_weapons_menu);
    add_menu_item(menu, "Perks",          ::open_perks_menu);
    add_menu_item(menu, "Powerups",       ::open_powerups_menu);
    if (has_shield)
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m23", self), scripts\zm\funciones\funciones_player::repair_riot_shield);
    if (map == "tomb" || mapname == "zm_tomb")
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m24", self),   ::open_staffs_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),         ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),    ::close_all_menus);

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




open_zombie_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    current_map = getDvar("ui_zm_mapstartlocation");
    mapname = toLower(getDvar("mapname"));
    has_special_enemies = (current_map == "tomb" || mapname == "zm_tomb" || (isDefined(level.dog_spawners) && level.dog_spawners.size > 0));

    menu = create_menu("ZOMBIE", self);
    menu.parent_menu = "developer";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_67", self),                    ::open_zombie_rounds_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_68", self),            ::open_zombie_control_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m25", self),         ::open_zombie_settings_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m26", self),  ::open_target_tools_menu);
    if (has_special_enemies)
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m27", self),         ::open_enemies_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m28", self),        ::open_challenges_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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



open_zombie_rounds_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(self.target_round))
        self.target_round = level.round_number;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t116", self), self);
    menu.parent_menu = "zombie";

    add_menu_item(menu, scripts\zm\lang\lang::tr("reg_round", self),                      scripts\zm\funciones\funciones_zombies::advance_round);
    add_menu_item(menu, scripts\zm\lang\lang::tr("reg_round_back", self),                   scripts\zm\funciones\funciones_zombies::go_back_round);
    add_menu_item(menu, "Round 255",                          scripts\zm\funciones\funciones_zombies::set_round_255);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m29", self) + self.target_round,scripts\zm\funciones\funciones_zombies::apply_round_change);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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



open_zombie_control_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    freeze_status   = (isDefined(self.Fr3ZzZoM)                 && self.Fr3ZzZoM)                 ? "ON" : "OFF";
    tp_zom_status   = (isDefined(self.teleport_zombies_enabled) && self.teleport_zombies_enabled) ? "ON" : "OFF";
    dis_zom_status  = (isDefined(self.disable_zombies_enabled)  && self.disable_zombies_enabled)  ? "ON" : "OFF";
    notarget_status = (isDefined(self.notarget_enabled)         && self.notarget_enabled)         ? "ON" : "OFF";

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t117", self), self);
    menu.parent_menu = "zombie";

    add_menu_item(menu, "Zombie Freeze: " + freeze_status,    scripts\zm\funciones\funciones_zombies::Fr3ZzZoM);
    add_menu_item(menu, "Kill All Zombies",                   scripts\zm\funciones\funciones_zombies::kill_all_zombies);
    add_menu_item(menu, "Teleport Zombies: " + tp_zom_status, scripts\zm\funciones\funciones_zombies::toggle_teleport_zombies);
    add_menu_item(menu, "Disable Zombies: " + dis_zom_status, scripts\zm\funciones\funciones_zombies::toggle_disable_zombies);
    add_menu_item(menu, "No-Target: " + notarget_status,      scripts\zm\funciones\funciones_player::toggle_notarget);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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



open_zombie_settings_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    zs_idx = isDefined(self.zombie_speed_index) ? self.zombie_speed_index : 0;
    zs_lbl = scripts\zm\lang\lang::tr("zspeed_" + zs_idx, self);

    zl_limits = []; zl_limits[0]=24; zl_limits[1]=32; zl_limits[2]=48; zl_limits[3]=64; zl_limits[4]=12; zl_limits[5]=6;
    zl_idx = isDefined(self.zombie_ai_limit_index) ? self.zombie_ai_limit_index : 0;
    zl_lbl = "" + zl_limits[zl_idx];

    sd_delays = []; sd_delays[0]=2.0; sd_delays[1]=1.0; sd_delays[2]=0.5; sd_delays[3]=0.1; sd_delays[4]=5.0; sd_delays[5]=10.0;
    sd_idx = isDefined(self.zombie_spawn_delay_index) ? self.zombie_spawn_delay_index : 0;
    sd_lbl = "" + sd_delays[sd_idx] + "s";

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t118", self), self);
    menu.parent_menu = "zombie";

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_95", self) + zs_lbl, scripts\zm\funciones\funciones_zombies::cycle_zombie_speed);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m30", self) + zl_lbl,    scripts\zm\funciones\funciones_zombies::cycle_zombie_ai_limit);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_97", self) + sd_lbl,       scripts\zm\funciones\funciones_zombies::cycle_zombie_spawn_delay);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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




// ── MAP TOOLS ────────────────────────────────────────────────────────────────
open_map_tools_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t119", self), self);
    menu.parent_menu = "developer";

    // visionset label
    vs_idx = isDefined(self.visionset_index) ? self.visionset_index : 5;
    vs_lbl = scripts\zm\lang\lang::tr("vs_lbl_" + vs_idx, self);

    mapname = toLower(getDvar("mapname"));
    has_debris = (getEntArray("zombie_debris", "targetname").size > 0);
    has_traps  = (mapname == "zm_transit" || mapname == "zm_highrise" || mapname == "zm_prison" || mapname == "zm_buried" || mapname == "zm_tomb");
    has_tessie = (mapname == "zm_transit");

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m31", self),  scripts\zm\funciones\funciones_world::activate_map_power);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m32", self),             scripts\zm\funciones\funciones_world::open_all_doors);
    if (has_debris)
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m33", self),              scripts\zm\funciones\funciones_world::open_all_debris);
    if (has_traps)
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m34", self),                   ::open_traps_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m35", self),        ::open_powerups_menu);
    add_menu_item(menu, "Preset Skybases",           ::open_skybases_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m36", self),   ::open_map_locations_menu);
    if (has_tessie)
        add_menu_item(menu, "Tessie / Bus",              scripts\zm\funciones\funciones_world::teleport_to_tessie);
    if (isDefined(level.chests) && level.chests.size > 0)
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m37", self),           ::open_mystery_box_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m38", self) + vs_lbl,  scripts\zm\funciones\funciones_world::cycle_visionset);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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



// ── TRAPS ────────────────────────────────────────────────────────────────────
open_traps_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t120", self), self);
    menu.parent_menu = "map_tools";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m39", self),         scripts\zm\funciones\funciones_world::activate_all_traps);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m40", self),          scripts\zm\funciones\funciones_world::activate_electric_trap);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m41", self),           scripts\zm\funciones\funciones_world::activate_fire_trap);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m42", self),          scripts\zm\funciones\funciones_world::activate_rotating_trap);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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



// ── MAP LOCATIONS ─────────────────────────────────────────────────────────────
open_map_locations_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t121", self), self);
    menu.parent_menu = "map_tools";

    locations = [];
    location_angles = [];
    location_names = [];
    loc_count = 0;

    // Cajas misteriosas reales del mapa
    if (isDefined(level.chests))
    {
        for (i = 0; i < level.chests.size; i++)
        {
            if (isDefined(level.chests[i]) && isDefined(level.chests[i].orig_origin))
            {
                locations[loc_count] = level.chests[i].orig_origin;
                location_angles[loc_count] = isDefined(level.chests[i].angles) ? level.chests[i].angles : (0, 0, 0);
                lbl_box = (isDefined(level.chest_index) && level.chest_index == i)
                    ? scripts\zm\lang\lang::tr("ma_t122", self)
                    : scripts\zm\lang\lang::tr1("ma_box_n", (i + 1), self);
                location_names[loc_count] = lbl_box;
                loc_count++;
            }
        }
    }

    // Maquinas de Perks y Pack-a-Punch
    vendings = getentarray("zombie_vending", "targetname");
    for (i = 0; i < vendings.size; i++)
    {
        if (!isDefined(vendings[i])) continue;
        pname = "Perk";
        if (isDefined(vendings[i].script_noteworthy))
        {
            sw = vendings[i].script_noteworthy;
            if (sw == "specialty_weapupgrade") pname = "Pack-a-Punch";
            else if (sw == "specialty_armorvest") pname = "Juggernog";
            else if (sw == "specialty_quickrevive") pname = "Quick Revive";
            else if (sw == "specialty_fastreload") pname = "Speed Cola";
            else if (sw == "specialty_rof") pname = "Double Tap";
            else if (sw == "specialty_longersprint") pname = "Stamin-Up";
            else if (sw == "specialty_additionalprimaryweapon") pname = "Mule Kick";
            else if (sw == "specialty_deadshot") pname = "Deadshot";
            else if (sw == "specialty_flakjacket") pname = "PhD Flopper";
            else if (sw == "specialty_scavenger") pname = "Tombstone";
            else if (sw == "specialty_finalstand") pname = "Who's Who";
            else if (sw == "specialty_grenadepulldeath") pname = "Electric Cherry";
            else if (sw == "specialty_nomotionsensor") pname = "Vulture Aid";
        }
        locations[loc_count] = vendings[i].origin;
        location_angles[loc_count] = isDefined(vendings[i].angles) ? vendings[i].angles : (0, 0, 0);
        location_names[loc_count] = pname;
        loc_count++;
    }

    if (loc_count == 0)
    {
        self iPrintLn(scripts\zm\lang\lang::tr("ma_9", self));
        self thread open_map_tools_menu();
        return;
    }

    for (i = 0; i < loc_count; i++)
    {
        item = add_menu_item(menu, location_names[i], ::_tp_to_location);
        item.location_origin = locations[i];
        item.location_angles = location_angles[i];
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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


_tp_to_location()
{
    self endon("disconnect");
    if (!isDefined(self.menu_current)) return;
    sel = self.menu_current.selected;
    if (!isDefined(self.menu_current.items[sel])) return;
    item = self.menu_current.items[sel];
    if (!isDefined(item.location_origin)) return;

    ang = isDefined(item.location_angles) ? item.location_angles : (0, 0, 0);
    self scripts\zm\funciones\funciones_world::_teleport_safe_front(item.location_origin, ang, 68);
    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_10", self));
}


// ── TARGET TOOLS ─────────────────────────────────────────────────────────────
open_target_tools_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t123", self), self);
    menu.parent_menu = "zombie";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m43", self),         scripts\zm\funciones\funciones_zombies::mark_aimed_zombie);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m44", self),                   scripts\zm\funciones\funciones_zombies::clear_marked_zombie);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m45", self),            scripts\zm\funciones\funciones_zombies::damage_aimed_zombie);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m46", self),          scripts\zm\funciones\funciones_zombies::heal_aimed_zombie);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m47", self),  scripts\zm\funciones\funciones_zombies::freeze_aimed_zombie);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m48", self),               scripts\zm\funciones\funciones_zombies::thaw_all_frozen_zombies);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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



open_mods_littlegods_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ma_42", self);
    menu = create_menu(title, self);
    menu.parent_menu = "main";

    
    borders_active = (self.edge_animation_style_index > 0);
    healthbar_active = self.healthbar_enabled;
    legacy_mods_active = are_legacy_mods_active();

    add_menu_item(menu, "Night Mode", ::open_night_mode_menu);

    
    healthbar_item = add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m49", self), ::open_healthbar_menu);
    if ((borders_active && !self.healthbar_enabled) || (legacy_mods_active && !self.healthbar_enabled))
    {
        healthbar_item.item.color = (1, 0.2, 0.2); 
    }

    
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m50", self), ::open_performance_mods_menu);

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
    }
    
    menu.items[menu.selected].item.color = (1, 1, 1);

    self thread menu_control(menu);
}







init_teleport_system()
{
    
    loaded_count = scripts\zm\sqllocal::load_teleport_points(self);
    
    
    loaded_categories = scripts\zm\sqllocal::load_teleport_categories(self);
    
    
    if (!isDefined(self.teleport_points))
    {
        self.teleport_points = [];
        self.teleport_names = [];
        self.teleport_count = 0;
    }
    
    if (!isDefined(self.teleport_categories))
    {
        self.teleport_categories = [];
    }
}



create_teleport_point(name, category)
{
    self endon("disconnect");

    
    if (!isDefined(self.teleport_points))
        self thread scripts\zm\funciones\funciones_player::init_teleport_system();

    
    for (i = 0; i < self.teleport_count; i++)
    {
        if (self.teleport_names[i] == name)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr1("ma_11", name, self));

            self playLocalSound("menu_error");
            return false;
        }
    }

    
    point_data = spawnStruct();
    point_data.origin = self.origin;
    point_data.angles = self getPlayerAngles();
    point_data.category = (isDefined(category) ? category : "");

    
    self.teleport_points[self.teleport_count] = point_data;
    self.teleport_names[self.teleport_count] = name;
    self.teleport_count++;

    
    save_success = scripts\zm\sqllocal::save_teleport_point(self, name, point_data.origin, point_data.angles, point_data.category);

    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("ma_12", name, self));

    self playLocalSound("uin_positive_feedback");
    return true;
}


list_teleport_points()
{
    self endon("disconnect");

    if (!isDefined(self.teleport_points) || self.teleport_count == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_13", self));

        return;
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_14", self));

    wait 0.05;

    for (i = 0; i < self.teleport_count; i++)
    {
        self iPrintLn(scripts\zm\lang\lang::tr2("fp_19", (i + 1), self.teleport_names[i], self));

        wait 0.05;
    }

    self iPrintLn(scripts\zm\lang\lang::tr("ma_15", self));

    wait 0.05;
}


teleport_to_point(index)
{
    self endon("disconnect");

    if (!isDefined(self.teleport_points) || index >= self.teleport_count || index < 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_16", self));

        self playLocalSound("menu_error");
        return false;
    }

    
    self setOrigin(self.teleport_points[index].origin);
    self setPlayerAngles(self.teleport_points[index].angles);

    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_14", self.teleport_names[index], self));

    self playLocalSound("uin_positive_feedback");
    return true;
}


delete_teleport_point(index)
{
    self endon("disconnect");

    if (!isDefined(self.teleport_points) || index >= self.teleport_count || index < 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_16", self));
        self playLocalSound("menu_error");
        return false;
    }

    
    deleted_name = self.teleport_names[index];

    
    for (i = index; i < self.teleport_count - 1; i++)
    {
        self.teleport_points[i] = self.teleport_points[i + 1];
        self.teleport_names[i] = self.teleport_names[i + 1];
    }

    
    self.teleport_points[self.teleport_count - 1] = undefined;
    self.teleport_names[self.teleport_count - 1] = undefined;
    self.teleport_count--;

    
    scripts\zm\sqllocal::delete_teleport_point_persistent(self, deleted_name);

    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("ma_17", deleted_name, self));

    self playLocalSound("uin_positive_feedback");
    return true;
}


delete_all_teleport_points()
{
    self endon("disconnect");

    if (!isDefined(self.teleport_points) || self.teleport_count == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_18", self));

        return false;
    }

    
    self.teleport_points = [];
    self.teleport_names = [];
    self.teleport_count = 0;

    
    scripts\zm\sqllocal::delete_all_teleport_points_persistent(self);

    
    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_19", self));

    self playLocalSound("uin_positive_feedback");
    return true;
}


open_teleport_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ma_43", self);
    menu = create_menu(title, self);
    menu.parent_menu = "player";

    
    if (!isDefined(self.teleport_points))
        self thread scripts\zm\funciones\funciones_player::init_teleport_system();

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_69", self), ::teleport_create_point_prompt);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_70", self), ::teleport_create_category_prompt);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_71", self), ::open_teleport_categories_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_72", self), ::teleport_list_points_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_73", self), ::teleport_select_point_menu);
    add_menu_item(menu, "Locate zone", ::open_locate_zone_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_74", self), ::teleport_delete_point_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_75", self), ::teleport_delete_all_points);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);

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



teleport_create_point_prompt()
{
    self endon("disconnect");

    self notify("destroy_current_menu");
    self.menu_open = false;

    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_20", self));

    self.waiting_for_teleport_name = true;
    self thread teleport_listen_for_chat_input();
}


teleport_listen_for_chat_input()
{
    self endon("disconnect");
    level endon("end_game");
    self endon("stop_teleport_name_listen");

    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_21", self));

    self thread teleport_chat_watcher();

    self waittill_any("teleport_name_received", "stop_teleport_name_listen");
}


open_teleport_categories_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    
    if (!isDefined(self.tele_cat_page))
        self.tele_cat_page = 0;

    title = (scripts\zm\lang\lang::tr("ma_44", self)) + " [" + (self.tele_cat_page + 1) + "]";
    menu = create_menu(title, self);
    menu.parent_menu = "teleport";

    if (isDefined(self.teleport_categories) && self.teleport_categories.size > 0)
    {
        items_per_page = 7;
        start_index = self.tele_cat_page * items_per_page;
        end_index = start_index + items_per_page;
        if (end_index > self.teleport_categories.size)
            end_index = self.teleport_categories.size;
            
        total_pages = int((self.teleport_categories.size - 1) / items_per_page) + 1;

        for (i = start_index; i < end_index; i++)
        {
            category = self.teleport_categories[i];
            add_menu_item(menu, "^5[CAT] ^7" + category, ::open_category_submenu, category);
        }

        if (total_pages > 1)
        {
            add_menu_item(menu, "----------------------", ::do_nothing);
            if (self.tele_cat_page > 0)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::navigate_tele_cat_page, -1);
            if (end_index < self.teleport_categories.size)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::navigate_tele_cat_page, 1);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_46", self), ::menu_go_back);
    }

    add_menu_item(menu, "Volver", ::menu_go_back);
    
    show_menu(menu);
    self thread menu_control(menu);
}


teleport_chat_watcher()
{
    self endon("disconnect");
    level endon("end_game");
    self endon("stop_teleport_name_listen");

    for (;;)
    {
        level waittill("say", message, player);

        if (player == self && self.waiting_for_teleport_name)
        {
            if (message.size > 15)
                message = getSubStr(message, 0, 15);

            self.waiting_for_teleport_name = false;
            self notify("teleport_name_received");

            wait 0.5;
            self thread prompt_category_for_point(message);
            return;
        }
    }
}

prompt_category_for_point(point_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ma_45", self);
    menu = create_menu(title, self);
    menu.parent_menu = "teleport";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m51", self), ::create_teleport_point_with_cat, point_name, "");
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m52", self), ::teleport_create_cat_for_point_prompt, point_name);
    
    if (isDefined(self.teleport_categories) && self.teleport_categories.size > 0)
    {
        foreach (category in self.teleport_categories)
        {
            add_menu_item(menu, category, ::create_teleport_point_with_cat, point_name, category);
        }
    }

    show_menu(menu);
    self thread menu_control(menu);
}


create_teleport_point_with_cat(point_name, category)
{
    self thread create_teleport_point(point_name, category);
    wait 0.5;
    self thread open_teleport_menu();
}

teleport_create_category_prompt()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    self.menu_open = false;

    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_22", self));

    self.waiting_for_category_name = true;
    self thread category_chat_watcher();
}

category_chat_watcher()
{
    self endon("disconnect");
    level endon("end_game");
    
    for (;;)
    {
        level waittill("say", message, player);

        if (player == self && isDefined(self.waiting_for_category_name) && self.waiting_for_category_name)
        {
            if (message.size > 15)
                message = getSubStr(message, 0, 15);

            self.waiting_for_category_name = false;
            
            scripts\zm\sqllocal::save_teleport_category(self, message);
            self thread scripts\zm\funciones\funciones_player::init_teleport_system(); 
            
            self iPrintLnBold(scripts\zm\lang\lang::tr1("ma_23", message, self));

            wait 1.0;
            self thread open_teleport_menu();
            return;
        }
    }
}

teleport_create_cat_for_point_prompt(point_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    self.menu_open = false;

    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_24", self));

    self.waiting_for_point_cat_name = true;
    self thread category_for_point_chat_watcher(point_name);
}

category_for_point_chat_watcher(point_name)
{
    self endon("disconnect");
    level endon("end_game");
    
    for (;;)
    {
        level waittill("say", message, player);

        if (player == self && isDefined(self.waiting_for_point_cat_name) && self.waiting_for_point_cat_name)
        {
            if (message.size > 15)
                message = getSubStr(message, 0, 15);

            self.waiting_for_point_cat_name = false;
            
            scripts\zm\sqllocal::save_teleport_category(self, message);
            self thread scripts\zm\funciones\funciones_player::init_teleport_system(); 
            
            wait 0.5;
            self thread create_teleport_point_with_cat(point_name, message);
            return;
        }
    }
}


teleport_list_points_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    if(!isDefined(self.teleport_points) || self.teleport_count == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_25", self));

        return;
    }

    self notify("destroy_current_menu");
    wait 0.1;

    
    if (!isDefined(self.tele_list_page))
        self.tele_list_page = 0;

    title = (scripts\zm\lang\lang::tr("ma_46", self)) + " [" + (self.tele_list_page + 1) + "]";
    menu = create_menu(title, self);
    menu.parent_menu = "teleport";

    items_per_page = 7;
    start_index = self.tele_list_page * items_per_page;
    end_index = start_index + items_per_page;
    if (end_index > self.teleport_count)
        end_index = self.teleport_count;
        
    total_pages = int((self.teleport_count - 1) / items_per_page) + 1;

    for (i = start_index; i < end_index; i++)
    {
        add_menu_item(menu, (i+1) + ". " + self.teleport_names[i], ::do_nothing);
    }

    if (total_pages > 1)
    {
        add_menu_item(menu, "----------------------", ::do_nothing);
        if (self.tele_list_page > 0)
            add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::navigate_tele_list_page, -1);
        if (end_index < self.teleport_count)
            add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::navigate_tele_list_page, 1);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);

    show_menu(menu);
    self thread menu_control(menu);
}



teleport_select_point_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    if(!isDefined(self.teleport_points) || self.teleport_count == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_25", self));

        return;
    }

    self notify("destroy_current_menu");
    wait 0.1;

    
    if (!isDefined(self.tele_global_page))
        self.tele_global_page = 0;

    title = (scripts\zm\lang\lang::tr("ma_47", self)) + " [" + (self.tele_global_page + 1) + "]";
    menu = create_menu(title, self);
    menu.parent_menu = "teleport";

    if (isDefined(self.teleport_points) && self.teleport_count > 0)
    {
        items_per_page = 7;
        start_index = self.tele_global_page * items_per_page;
        end_index = start_index + items_per_page;
        if (end_index > self.teleport_count)
            end_index = self.teleport_count;
            
        total_pages = int((self.teleport_count - 1) / items_per_page) + 1;

        for (i = start_index; i < end_index; i++)
        {
            item = add_menu_item(menu, (i+1) + ". " + self.teleport_names[i], ::teleport_to_selected_point);
            item.teleport_index = i;
        }

        if (total_pages > 1)
        {
            add_menu_item(menu, "----------------------", ::do_nothing);
            if (self.tele_global_page > 0)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::navigate_tele_global_page, -1);
            if (end_index < self.teleport_count)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::navigate_tele_global_page, 1);
        }
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);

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



teleport_delete_point_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    if(!isDefined(self.teleport_points) || self.teleport_count == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("ma_25", self));

        return;
    }

    self notify("destroy_current_menu");
    wait 0.1;

    
    if (!isDefined(self.tele_del_page))
        self.tele_del_page = 0;

    title = (scripts\zm\lang\lang::tr("ma_48", self)) + " [" + (self.tele_del_page + 1) + "]";
    menu = create_menu(title, self);
    menu.parent_menu = "teleport";

    if (isDefined(self.teleport_points) && self.teleport_count > 0)
    {
        items_per_page = 7;
        start_index = self.tele_del_page * items_per_page;
        end_index = start_index + items_per_page;
        if (end_index > self.teleport_count)
            end_index = self.teleport_count;
            
        total_pages = int((self.teleport_count - 1) / items_per_page) + 1;

        for (i = start_index; i < end_index; i++)
        {
            item = add_menu_item(menu, (i+1) + ". " + self.teleport_names[i], ::delete_selected_point);
            item.teleport_index = i;
        }

        if (total_pages > 1)
        {
            add_menu_item(menu, "----------------------", ::do_nothing);
            if (self.tele_del_page > 0)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::navigate_tele_del_page, -1);
            if (end_index < self.teleport_count)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::navigate_tele_del_page, 1);
        }
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);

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



delete_selected_point()
{
    self endon("disconnect");
    
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items))
    {
        selected_item = self.menu_current.items[self.menu_current.selected];
        
        
        if (isDefined(selected_item.teleport_index))
        {
            index = selected_item.teleport_index;
            self delete_teleport_point(index);
            wait 1.0;
            self thread open_teleport_menu();
        }
    }
}


teleport_delete_all_points()
{
    self endon("disconnect");

    success = self delete_all_teleport_points();

    if (success)
        wait 1.0;
}







open_powerups_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ma_49", self);
    menu = create_menu(title, self);
    menu.parent_menu = "player";

    
    current_map = getDvar("ui_zm_mapstartlocation");

    
    available_powerups = get_available_powerups_for_map(current_map);

    
    for (i = 0; i < available_powerups.size; i++)
    {
        powerup_key = available_powerups[i];
        powerup_name = get_powerup_display_name(powerup_key, self.langLEN); 
        powerup_function = get_powerup_function(powerup_key);

        add_menu_item(menu, powerup_name, powerup_function);
    }

    pu_gun_lbl = (isDefined(self.hd_powerup_fire_tool) && self.hd_powerup_fire_tool) ? scripts\zm\lang\lang::tr("fw_34", self) : scripts\zm\lang\lang::tr("fw_35", self);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m53", self), scripts\zm\funciones\funciones_world::spawn_powerup_shower);
    add_menu_item(menu, pu_gun_lbl, scripts\zm\funciones\funciones_world::toggle_powerup_fire_tool);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m54", self), scripts\zm\funciones\funciones_world::spawn_all_powerups);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m55", self), scripts\zm\funciones\funciones_world::spawn_random_powerup);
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



get_available_powerups_for_map(map_name)
{
    available_powerups = [];

    
    if (map_name == "nuke") 
    {
        available_powerups[0] = "nuke";
        available_powerups[1] = "double_points";
        available_powerups[2] = "full_ammo";
        available_powerups[3] = "insta_kill";
        available_powerups[4] = "fire_sale";
    }
    else if (map_name == "transit" || map_name == "town" || map_name == "farm" || map_name == "diner") 
    {
        available_powerups[0] = "full_ammo";
        available_powerups[1] = "insta_kill";
        available_powerups[2] = "carpenter";
        available_powerups[3] = "double_points";
        available_powerups[4] = "nuke";
    }
    else if (map_name == "buried") 
    {
        available_powerups[0] = "full_ammo";
        available_powerups[1] = "insta_kill";
        available_powerups[2] = "carpenter";
        available_powerups[3] = "double_points";
        available_powerups[4] = "fire_sale";
        available_powerups[5] = "nuke";
    }
    else if (map_name == "tomb") 
    {
        available_powerups[0] = "full_ammo";
        available_powerups[1] = "insta_kill";
        available_powerups[2] = "double_points";
        available_powerups[3] = "fire_sale";
        available_powerups[4] = "nuke";
        available_powerups[5] = "zombie_blood";
    }
    else if (map_name == "prison") 
    {
        available_powerups[0] = "nuke";
        available_powerups[1] = "double_points";
        available_powerups[2] = "full_ammo";
        available_powerups[3] = "insta_kill";
        available_powerups[4] = "fire_sale";
    }
    else 
    {
        available_powerups[0] = "full_ammo";
        available_powerups[1] = "insta_kill";
        available_powerups[2] = "carpenter";
        available_powerups[3] = "double_points";
        available_powerups[4] = "fire_sale";
        available_powerups[5] = "nuke";
    }

    return available_powerups;
}


get_powerup_display_name(powerup_key, language)
{
    return scripts\zm\lang\lang::tr_lang("pwr_" + powerup_key, language);
}


get_powerup_function(powerup_key)
{
    functions = [];
    functions["full_ammo"] = scripts\zm\funciones\funciones_world::spawn_max_ammo;
    functions["insta_kill"] = scripts\zm\funciones\funciones_world::spawn_insta_kill;
    functions["carpenter"] = scripts\zm\funciones\funciones_world::spawn_carpenter;
    functions["double_points"] = scripts\zm\funciones\funciones_world::spawn_double_points;
    functions["fire_sale"] = scripts\zm\funciones\funciones_world::spawn_fire_sale;
    functions["nuke"] = scripts\zm\funciones\funciones_world::spawn_nuke;
    functions["zombie_blood"] = scripts\zm\funciones\funciones_world::spawn_zombie_blood;

    return functions[powerup_key];
}





open_advanced_mods_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_t124", self), self);
    menu.parent_menu = "player";

    add_menu_item(menu, scripts\zm\lang\lang::tr("reg_clone", self),                 scripts\zm\funciones\funciones_player::clone_player);
    gore_status = (isDefined(self.gore_enabled) && self.gore_enabled) ? "ON" : "OFF";
    add_menu_item(menu, "Gore Mode: " + gore_status,      scripts\zm\funciones\funciones_player::toggle_gore_mode);
    add_menu_item(menu, "Kamikaze",                       scripts\zm\funciones\funciones_player::do_kamikaze);
    forge_status = (isDefined(self.forge_enabled) && self.forge_enabled) ? "ON" : "OFF";
    add_menu_item(menu, "Forge Mode: " + forge_status,   scripts\zm\funciones\funciones_player::toggle_forge_mode);
    jetpack_status = (isDefined(self.jetpack_enabled) && self.jetpack_enabled) ? "ON" : "OFF";
    add_menu_item(menu, "JetPack: " + jetpack_status,    scripts\zm\funciones\funciones_player::toggle_jetpack);
    aimbot_status = (isDefined(self.aimbot_enabled) && self.aimbot_enabled) ? "ON" : "OFF";
    add_menu_item(menu, "Aimbot: " + aimbot_status,      scripts\zm\funciones\funciones_player::toggle_aimbot);
    artillery_status = (isDefined(self.artillery_enabled) && self.artillery_enabled) ? "ON" : "OFF";
    add_menu_item(menu, "Artillery: " + artillery_status, scripts\zm\funciones\funciones_player::toggle_artillery);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),          ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),     ::close_all_menus);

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

cycle_box_price_amount()
{
    
    if (!isDefined(self.box_price_change_amount))
        self.box_price_change_amount = 50;

    
    switch(self.box_price_change_amount)
    {
        case 50:
            self.box_price_change_amount = 100;
            break;
        case 100:
            self.box_price_change_amount = 300;
            break;
        case 300:
            self.box_price_change_amount = 500;
            break;
        case 500:
            self.box_price_change_amount = 700;
            break;
        case 700:
            self.box_price_change_amount = 1000;
            break;
        case 1000:
            self.box_price_change_amount = 5000;
            break;
        case 5000:
            self.box_price_change_amount = 10000;
            break;
        case 10000:
            self.box_price_change_amount = 50;
            break;
        default:
            self.box_price_change_amount = 50;
            break;
    }

    
    self thread scripts\zm\playsound::play_menu_scroll_sound(self);

    
    self thread scripts\zm\funciones\funciones_world::update_mystery_box_menu_display();
}

open_mystery_box_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("ma_50", self);
    menu = create_menu(title, self);
    menu.parent_menu = "map_tools";

    
    current_price = 950;
    if (isDefined(level.zombie_treasure_chest_cost))
        current_price = level.zombie_treasure_chest_cost;


    
    current_price_text = scripts\zm\lang\lang::tr1("fw_32", current_price, self);

    
    if (!isDefined(self.box_price_change_amount))
        self.box_price_change_amount = 50;

    
    change_amount = self.box_price_change_amount;
    amount_text = scripts\zm\lang\lang::tr1("fw_box_step", change_amount, self);

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m56", self),              scripts\zm\funciones\funciones_world::teleport_to_active_box);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m57", self),   ::open_box_sites_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m58", self),                  scripts\zm\funciones\funciones_world::spawn_box_at_player);
    menu.box_price_item = add_menu_item(menu, current_price_text, ::do_nothing);
    menu.box_step_item  = add_menu_item(menu, amount_text,        ::cycle_box_price_amount);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m59", self),              scripts\zm\funciones\funciones_world::increase_box_price);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m60", self),             scripts\zm\funciones\funciones_world::decrease_box_price);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m61", self),                      scripts\zm\funciones\funciones_world::set_box_price_950);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m62", self),                      scripts\zm\funciones\funciones_world::set_box_price_500);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m63", self),               scripts\zm\funciones\funciones_world::set_box_price_0);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),                           ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),                      ::close_all_menus);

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

monitor_sv_cheats_activation()
{
    self endon("disconnect");
    level endon("end_game");

    
    if (!isDefined(self.partida_alterada_sv_cheats))
        self.partida_alterada_sv_cheats = false;

    wait 3;

    
    
    
    for (;;)
    {
        wait 999;
    }
}

open_locate_zone_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    map_raw = getDvar("mapname");
    map_name = tolower(map_raw);
    
    
    if (!isDefined(self.tele_zone_page))
        self.tele_zone_page = 0;

    title = (scripts\zm\lang\lang::tr("ma_51", self)) + " [" + (self.tele_zone_page + 1) + "]";
    menu = create_menu(title, self);
    menu.parent_menu = "teleport";

    
    zones = get_map_zones(map_name);
    
    if (zones.size > 0)
    {
        items_per_page = 7;
        start_index = self.tele_zone_page * items_per_page;
        end_index = start_index + items_per_page;
        if (end_index > zones.size)
            end_index = zones.size;
            
        total_pages = int((zones.size - 1) / items_per_page) + 1;

        for (i = start_index; i < end_index; i++)
        {
            add_menu_item(menu, zones[i].name, ::locate_zone_teleport).zone_origin = zones[i].origin;
        }

        if (total_pages > 1)
        {
            add_menu_item(menu, "----------------------", ::do_nothing);
            if (self.tele_zone_page > 0)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::navigate_locate_zone_page, -1);
            if (end_index < zones.size)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::navigate_locate_zone_page, 1);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_78", self), ::menu_go_back);
    }

    add_menu_item(menu, "Volver", ::menu_go_back);
    add_menu_item(menu, "Cerrar Menú", ::close_all_menus);

    show_menu(menu);
    self thread menu_control(menu);
}


locate_zone_teleport()
{
    self endon("disconnect");
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items))
    {
        selected_item = self.menu_current.items[self.menu_current.selected];
        if (isDefined(selected_item.zone_origin))
        {
            self setOrigin(selected_item.zone_origin);
            self iPrintLnBold(scripts\zm\lang\lang::tr("ma_26", self));
            self playLocalSound("uin_positive_feedback");
            wait 0.2;
        }
    }
}





open_category_submenu(category)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    
    if (!isDefined(self.tele_cat_sub_page))
        self.tele_cat_sub_page = 0;

    
    cat_points = [];
    cat_point_indices = [];
    for (i = 0; i < self.teleport_count; i++)
    {
        if (isDefined(self.teleport_points[i].category) && self.teleport_points[i].category == category)
        {
            cat_points[cat_points.size] = self.teleport_names[i];
            cat_point_indices[cat_point_indices.size] = i;
        }
    }

    title = "^5" + category + " [" + (self.tele_cat_sub_page + 1) + "]";
    menu = create_menu(title, self);
    menu.parent_menu = "teleport_categories";

    if (cat_points.size > 0)
    {
        items_per_page = 7;
        start_index = self.tele_cat_sub_page * items_per_page;
        end_index = start_index + items_per_page;
        if (end_index > cat_points.size)
            end_index = cat_points.size;
            
        total_pages = int((cat_points.size - 1) / items_per_page) + 1;

        for (i = start_index; i < end_index; i++)
        {
            add_menu_item(menu, cat_points[i], ::category_teleport_handler, cat_point_indices[i], category);
        }

        if (total_pages > 1)
        {
            add_menu_item(menu, "----------------------", ::do_nothing);
            if (self.tele_cat_sub_page > 0)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_4", self), ::navigate_tele_cat_sub_page, -1, category);
            if (end_index < cat_points.size)
                add_menu_item(menu, scripts\zm\lang\lang::tr("ms_5", self), ::navigate_tele_cat_sub_page, 1, category);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_79", self), ::menu_go_back);
    }

    add_menu_item(menu, "----------------------", ::menu_go_back);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_76", self), ::menu_add_existing_to_category, category);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_77", self), ::menu_remove_from_category, category);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_49", self), ::menu_delete_category, category);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_teleport_menu);

    show_menu(menu);
    self thread menu_control(menu);
}


category_teleport_handler(index, category)
{
    self thread teleport_to_point_index(index);
    wait 0.2;
    self thread open_category_submenu(category);
}

menu_add_existing_to_category(category)
{
    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr1("ma_81", category, self);
    menu = create_menu(title, self);
    menu.parent_menu = "category_" + category;

    found = false;
    for (i = 0; i < self.teleport_count; i++)
    {
        point = self.teleport_points[i];
        if (!isDefined(point.category) || point.category == "")
        {
            add_menu_item(menu, self.teleport_names[i], ::action_add_point_to_category, i, category);
            found = true;
        }
    }

    if (!found)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_80", self), ::menu_go_back);
    }
    
    add_menu_item(menu, "Volver", ::menu_go_back);
    
    show_menu(menu);
    self thread menu_control(menu);
}


action_add_point_to_category(index, category)
{
    point_name = self.teleport_names[index];
    scripts\zm\sqllocal::update_point_category_persistent(self, point_name, category);
    self.teleport_points[index].category = category;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("ma_27", category, self));
    
    wait 0.2;
    self thread menu_add_existing_to_category(category);
}

menu_remove_from_category(category)
{
    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr1("ma_82", category, self);
    menu = create_menu(title, self);
    menu.parent_menu = "category_" + category;

    found = false;
    for (i = 0; i < self.teleport_count; i++)
    {
        point = self.teleport_points[i];
        if (isDefined(point.category) && point.category == category)
        {
            add_menu_item(menu, self.teleport_names[i], ::action_remove_point_from_category, i, category);
            found = true;
        }
    }

    add_menu_item(menu, "Volver", ::open_category_submenu, category);

    show_menu(menu);
    self thread menu_control(menu);
}


action_remove_point_from_category(index, category)
{
    point_name = self.teleport_names[index];
    scripts\zm\sqllocal::update_point_category_persistent(self, point_name, "");
    self.teleport_points[index].category = "";
    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("ma_28", category, self));
    
    wait 0.2;
    self thread menu_remove_from_category(category);
}

menu_delete_category(category)
{
    scripts\zm\sqllocal::delete_teleport_category_persistent(self, category);
    
    
    for (i = 0; i < self.teleport_count; i++)
    {
        if (isDefined(self.teleport_points[i].category) && self.teleport_points[i].category == category)
            self.teleport_points[i].category = "";
    }
    
    
    self.teleport_categories = scripts\zm\sqllocal::load_teleport_categories(self);
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_29", self));
    
    wait 0.2;
    self thread open_teleport_menu();
}


teleport_to_point_index(index)
{
    self endon("disconnect");
    
    if (!isDefined(self.teleport_points) || !isDefined(self.teleport_points[index]))
        return;
        
    point = self.teleport_points[index];
    name = self.teleport_names[index];
    
    self setOrigin(point.origin);
    self setPlayerAngles(point.angles);
    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("ma_30", name, self));
        
    self playLocalSound("uin_positive_feedback");
}

get_map_zones(map_name)
{
    zones = [];
    switch(map_name)
    {
        case "zm_transit":
        case "transit":
            zones[0] = spawnStruct(); zones[0].name = "Bus Depot"; zones[0].origin = (-7108, 4680, -65);
            zones[1] = spawnStruct(); zones[1].name = "Bus Depot Prison"; zones[1].origin = (-6165, 3893, 119);
            zones[2] = spawnStruct(); zones[2].name = "Tunnel"; zones[2].origin = (-11475, -2321, 200);
            zones[3] = spawnStruct(); zones[3].name = "Dinner"; zones[3].origin = (-5010, -7189, -57);
            zones[4] = spawnStruct(); zones[4].name = "Farm"; zones[4].origin = (6987, -5692, -50);
            zones[5] = spawnStruct(); zones[5].name = "Nach der Toten"; zones[5].origin = (13781, -1013, -185);
            zones[6] = spawnStruct(); zones[6].name = "Pylon"; zones[6].origin = (7480, -474, -190);
            zones[7] = spawnStruct(); zones[7].name = "Engine"; zones[7].origin = (11129, 7896, -570);
            zones[8] = spawnStruct(); zones[8].name = "Forest House"; zones[8].origin = (5138, 6892, -23);
            zones[9] = spawnStruct(); zones[9].name = "Town"; zones[9].origin = (1241, -120, -50);
            zones[10] = spawnStruct(); zones[10].name = "Town Ninepins"; zones[10].origin = (2237, -1404, -49);
            zones[11] = spawnStruct(); zones[11].name = "Town Apartment"; zones[11].origin = (2329, 238, 88.125);
            zones[12] = spawnStruct(); zones[12].name = "Packer Punch"; zones[12].origin = (1946, -183, -303);
            break;

        case "zm_prison":
        case "prison":
            zones[0] = spawnStruct(); zones[0].name = "Start Room"; zones[0].origin = (1226, 10597, 1336);
            zones[1] = spawnStruct(); zones[1].name = "Start Room Prison"; zones[1].origin = (1711, 10323, 1336);
            zones[2] = spawnStruct(); zones[2].name = "Prison Roof"; zones[2].origin = (952, 9414, 1704);
            zones[3] = spawnStruct(); zones[3].name = "Prison Spiral Staircase"; zones[3].origin = (-21, 7879, -127);
            zones[4] = spawnStruct(); zones[4].name = "Spiral Staircase Center"; zones[4].origin = (414, 8436, 832);
            zones[5] = spawnStruct(); zones[5].name = "Harbor"; zones[5].origin = (-425, 5418, -71);
            zones[6] = spawnStruct(); zones[6].name = "Harbor Tower"; zones[6].origin = (-39, 5572, 593);
            zones[7] = spawnStruct(); zones[7].name = "Bars on the Harbor"; zones[7].origin = (-678, 6983, 240);
            zones[8] = spawnStruct(); zones[8].name = "Dog Point 1"; zones[8].origin = (826.87, 9672.88, 1443.13);
            zones[9] = spawnStruct(); zones[9].name = "Dog Point 2"; zones[9].origin = (3731.16, 9705.97, 1532.84);
            zones[10] = spawnStruct(); zones[10].name = "Dog Point 3"; zones[10].origin = (49.1354, 6093.95, 19.5609);
            break;

        case "zm_nuked":
        case "nuketown":
        case "nuked":
            zones[0] = spawnStruct(); zones[0].name = "Bus"; zones[0].origin = (-125, 350, -49);
            zones[1] = spawnStruct(); zones[1].name = "Green House"; zones[1].origin = (-623, 417, -56);
            zones[2] = spawnStruct(); zones[2].name = "Green House Office"; zones[2].origin = (-623, 417, 80);
            zones[3] = spawnStruct(); zones[3].name = "Green House Prison"; zones[3].origin = (-800, 850, 73);
            zones[4] = spawnStruct(); zones[4].name = "Green House Garden"; zones[4].origin = (-1557, 387, -64);
            zones[5] = spawnStruct(); zones[5].name = "Green House Garage"; zones[5].origin = (-910, 178, -56);
            zones[6] = spawnStruct(); zones[6].name = "Yellow House"; zones[6].origin = (729, 208, -56);
            zones[7] = spawnStruct(); zones[7].name = "Yellow House Office"; zones[7].origin = (729, 208, 80);
            zones[8] = spawnStruct(); zones[8].name = "Yellow House Garage"; zones[8].origin = (783, 615, -56.8);
            zones[9] = spawnStruct(); zones[9].name = "Yellow House Garage Roof"; zones[9].origin = (926, 638, 110);
            zones[10] = spawnStruct(); zones[10].name = "Yellow House Garden"; zones[10].origin = (1585, 389, -63);
            zones[11] = spawnStruct(); zones[11].name = "Yellow House Perk"; zones[11].origin = (1203, 1051, -80);
            zones[12] = spawnStruct(); zones[12].name = "Nuketown Prison"; zones[12].origin = (375, -359, -60);
            zones[13] = spawnStruct(); zones[13].name = "Nuketown Out of Map"; zones[13].origin = (52, -866, -57);
            zones[14] = spawnStruct(); zones[14].name = "Black Hole Out of Map"; zones[14].origin = (2143, 2326, -887);
            break;

        case "zm_highrise":
        case "highrise":
            zones[0] = spawnStruct(); zones[0].name = "Spawn Area"; zones[0].origin = (1464.25, 1377.69, 3397.46);
            zones[1] = spawnStruct(); zones[1].name = "Slide"; zones[1].origin = (2084.26, 2573.54, 3050.59);
            zones[2] = spawnStruct(); zones[2].name = "Broken Elevator"; zones[2].origin = (3700.51, 2173.41, 2575.47);
            zones[3] = spawnStruct(); zones[3].name = "Red Room"; zones[3].origin = (3176.08, 1426.12, 1298.53);
            zones[4] = spawnStruct(); zones[4].name = "Bank/Power"; zones[4].origin = (2614.06, 30.8681, 1296.13);
            zones[5] = spawnStruct(); zones[5].name = "Roof"; zones[5].origin = (1965.23, 151.344, 2880.13);
            zones[6] = spawnStruct(); zones[6].name = "Mainroom"; zones[6].origin = (2067.99, 1385.92, 3040.13);
            break;

        case "zm_buried":
        case "buried":
            zones[0] = spawnStruct(); zones[0].name = "Spawn Area"; zones[0].origin = (-2689.08, -761.858, 1360.13);
            zones[1] = spawnStruct(); zones[1].name = "Underspawn Area"; zones[1].origin = (-957.409, -351.905, 288.125);
            zones[2] = spawnStruct(); zones[2].name = "Bank House"; zones[2].origin = (2614.06, 30.8681, 1296.13);
            zones[3] = spawnStruct(); zones[3].name = "Leroy Cell"; zones[3].origin = (-1081.72, 830.04, 8.125);
            zones[4] = spawnStruct(); zones[4].name = "Bar Saloon"; zones[4].origin = (790.854, -1433.25, 56.125);
            zones[5] = spawnStruct(); zones[5].name = "Middle Maze"; zones[5].origin = (4920.74, 454.216, 4.125);
            zones[6] = spawnStruct(); zones[6].name = "Power"; zones[6].origin = (710.08, -591.387, 143.443);
            break;

        case "zm_tomb":
        case "tomb":
            zones[0] = spawnStruct(); zones[0].name = "Pack a punch"; zones[0].origin = (-199.079, -11.0947, 320.125);
            zones[1] = spawnStruct(); zones[1].name = "Room with Staffs"; zones[1].origin = (6.8478, -13.7044, -751.875);
            zones[2] = spawnStruct(); zones[2].name = "Tank"; zones[2].origin = (160.635, -2755.65, 43.5474);
            zones[3] = spawnStruct(); zones[3].name = "Tank Second spot"; zones[3].origin = (-86.3847, 4654.54, -288.052);
            zones[4] = spawnStruct(); zones[4].name = "No Mans land"; zones[4].origin = (-760.179, 1121.94, 119.175);
            zones[5] = spawnStruct(); zones[5].name = "Inside Church"; zones[5].origin = (459.258, -2644.85, 365.342);
            zones[6] = spawnStruct(); zones[6].name = "Generator 1"; zones[6].origin = (2170.5, 4660.37, -299.875);
            zones[7] = spawnStruct(); zones[7].name = "Generator 2"; zones[7].origin = (-356.707, 3579.11, -291.875);
            zones[8] = spawnStruct(); zones[8].name = "Generator 3"; zones[8].origin = (518.721, 2500.87, -121.875);
            zones[9] = spawnStruct(); zones[9].name = "Generator 4"; zones[9].origin = (2372.42, 101.088, 120.125);
            zones[10] = spawnStruct(); zones[10].name = "Generator 5"; zones[10].origin = (-2493.36, 178.245, 236.625);
            zones[11] = spawnStruct(); zones[11].name = "Generator 6"; zones[11].origin = (952.098, -3554.39, 306.125);
            zones[12] = spawnStruct(); zones[12].name = "Crazy place lightning"; zones[12].origin = (9621.84, -6989.4, -345.875);
            zones[13] = spawnStruct(); zones[13].name = "Crazy place ice"; zones[13].origin = (11242.1, -7033.06, -345.875);
            zones[14] = spawnStruct(); zones[14].name = "Crazy place air"; zones[14].origin = (11285.9, -8679.08, -407.875);
            zones[15] = spawnStruct(); zones[15].name = "Crazy place fire"; zones[15].origin = (9429.59, -8560.03, -397.875);
            zones[16] = spawnStruct(); zones[16].name = "Mule kick"; zones[16].origin = (-3.33877, -405.654, -493.875);
            zones[17] = spawnStruct(); zones[17].name = "Juggernog"; zones[17].origin = (2329.01, -176.799, 139.125);
            zones[18] = spawnStruct(); zones[18].name = "Quick revive"; zones[18].origin = (2359.2, 5039.69, -303.875);
            zones[19] = spawnStruct(); zones[19].name = "Speed cola"; zones[19].origin = (890.851, 3223.45, -171.024);
            zones[20] = spawnStruct(); zones[20].name = "Stamin-up"; zones[20].origin = (-2399.83, 3.22381, 233.342);
            break;
    }
    return zones;
}

navigate_locate_zone_page(direction)
{
    self.tele_zone_page += direction;
    self thread open_locate_zone_menu();
}

navigate_tele_cat_page(direction)
{
    self.tele_cat_page += direction;
    self thread open_teleport_categories_menu();
}

navigate_tele_cat_sub_page(direction, category)
{
    self.tele_cat_sub_page += direction;
    self thread open_category_submenu(category);
}

navigate_tele_global_page(direction)
{
    self.tele_global_page += direction;
    self thread teleport_select_point_menu();
}

navigate_tele_list_page(direction)
{
    self.tele_list_page += direction;
    self thread teleport_list_points_menu();
}


navigate_tele_del_page(direction)
{
    self.tele_del_page += direction;
    self thread teleport_delete_point_menu();
}

// ── PUBLIC PLAYER MENU (SIN DEV) ─────────────────────────────────────────────
open_public_player_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(self.perk_unlimite_active)) self.perk_unlimite_active = false;
    if (!isDefined(self.TPP)) self.TPP = false;
    if (!isDefined(self.show_coords)) self.show_coords = false;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_52", self), self);
    menu.parent_menu = "main";

    tpp_st = self.TPP ? "ON" : "OFF";
    tpp_ang = isDefined(self.hd_tpp_angle) ? self.hd_tpp_angle : 0;
    fov_val = isDefined(self.hd_fov_val) ? self.hd_fov_val : 65;
    coords_st = self.show_coords ? "ON" : "OFF";
    perk_st = self.perk_unlimite_active ? "ON" : "OFF";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m21", self) + tpp_st,       scripts\zm\funciones\funciones_player::ThirdPerson);
    add_menu_item(menu, scripts\zm\lang\lang::tr("fp_74", self) + tpp_ang,  scripts\zm\funciones\funciones_player::cycle_third_person_angle);
    add_menu_item(menu, "FOV: ^5" + fov_val,                 scripts\zm\funciones\funciones_player::cycle_fov);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m64", self) + coords_st,scripts\zm\funciones\funciones_core::toggle_coords);
    add_menu_item(menu, "Perk Unlimited: " + perk_st,        scripts\zm\funciones\funciones_player::toggle_perk_unlimite);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),      ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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

// ── CO-OP TARGET ACTIONS ─────────────────────────────────────────────────────
open_coop_actions_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_53", self), self);
    menu.parent_menu = "player";

    coop_lbl = self scripts\zm\funciones\funciones_player::_get_coop_target_label(self.langLEN);
    add_menu_item(menu, coop_lbl, scripts\zm\funciones\funciones_player::cycle_coop_target);

    mapname = toLower(getDvar("mapname"));
    has_shield = (mapname == "zm_transit" || mapname == "zm_prison" || mapname == "zm_tomb");
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m65", self),        scripts\zm\funciones\funciones_player::coop_toggle_godmode);
    add_menu_item(menu, "Score",                       ::open_score_editor_menu, true);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m66", self), scripts\zm\funciones\funciones_player::coop_give_all_perks);
    if (has_shield)
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m67", self), scripts\zm\funciones\funciones_player::repair_riot_shield);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m68", self),         scripts\zm\funciones\funciones_player::coop_tp_to_me);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m69", self),        scripts\zm\funciones\funciones_player::coop_go_to_target);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),      ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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

// ── CHALLENGES ───────────────────────────────────────────────────────────────
open_challenges_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_54", self), self);
    menu.parent_menu = "zombie";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m70", self),  ::start_challenge_preset, 0);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m71", self),    ::start_challenge_preset, 1);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m72", self), ::start_challenge_preset, 2);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m73", self),               scripts\zm\funciones\funciones_zombies::stop_challenge);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),      ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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

start_challenge_preset(idx)
{
    if (idx == 0)      self scripts\zm\funciones\funciones_zombies::start_kill_challenge(15, 60, 2500);
    else if (idx == 1) self scripts\zm\funciones\funciones_zombies::start_kill_challenge(35, 75, 6000);
    else               self scripts\zm\funciones\funciones_zombies::start_kill_challenge(70, 90, 15000);
}

// ── PRESET SKYBASES ──────────────────────────────────────────────────────────
open_skybases_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu("SKYBASES", self);
    menu.parent_menu = "map_tools";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m74", self),  scripts\zm\funciones\funciones_world::teleport_to_skybase, 0);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m75", self),   scripts\zm\funciones\funciones_world::teleport_to_skybase, 1);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m76", self),  scripts\zm\funciones\funciones_world::teleport_to_skybase, 2);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m77", self), scripts\zm\funciones\funciones_world::return_from_skybase);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),      ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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

// ── BOX SITES (VISIT / MOVE) ─────────────────────────────────────────────────
open_box_sites_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("ma_55", self), self);
    menu.parent_menu = "mystery_box";

    if (isDefined(level.chests) && level.chests.size > 0)
    {
        for (i = 0; i < level.chests.size; i++)
        {
            c = level.chests[i];
            if (!isDefined(c))
                continue;
            is_active = (!isDefined(c.hidden) || !c.hidden);
            tag = is_active ? scripts\zm\lang\lang::tr("ma_box_active_tag", self) : "";
            add_menu_item(menu, scripts\zm\lang\lang::tr("ma_box_goto_site", self) + (i + 1) + tag, scripts\zm\funciones\funciones_world::teleport_to_box_site, i);
            add_menu_item(menu, scripts\zm\lang\lang::tr("ma_box_move_site", self) + (i + 1), scripts\zm\funciones\funciones_world::move_box_to_site, i);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("ma_56", self), ::do_nothing);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);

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

// ── SCORE EDITOR (MAX 1,000,000) ─────────────────────────────────────────────
open_score_editor_menu(is_coop)
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(self.hd_score_amount))
        self.hd_score_amount = 10000;

    self.hd_score_is_coop = isDefined(is_coop) && is_coop;
    if (self.hd_score_is_coop)
    {
        target_p = self scripts\zm\funciones\funciones_player::_get_coop_target();
        cur_score = (isDefined(target_p) && isDefined(target_p.score)) ? target_p.score : 0;
    }
    else
    {
        cur_score = isDefined(self.score) ? self.score : 0;
    }
    amt = self.hd_score_amount;

    menu = create_menu("SCORE", self);
    menu.parent_menu = self.hd_score_is_coop ? "coop_actions" : "player_abilities";

    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m78", self) + amt + ")",   ::_score_editor_apply_add);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m79", self) + amt + ")",::_score_editor_apply_set);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m80", self) + cur_score,      ::do_nothing);
    add_menu_item(menu, "+1,000",                            ::_score_editor_adj, 1000);
    add_menu_item(menu, "-1,000",                            ::_score_editor_adj, -1000);
    add_menu_item(menu, "+10,000",                           ::_score_editor_adj, 10000);
    add_menu_item(menu, "-10,000",                           ::_score_editor_adj, -10000);
    add_menu_item(menu, "+100,000",                          ::_score_editor_adj, 100000);
    add_menu_item(menu, "-100,000",                          ::_score_editor_adj, -100000);
    add_menu_item(menu, "Max (1,000,000)",                   ::_score_editor_set, 1000000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_m81", self),                     ::_score_editor_set, 0);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),                            ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self),                       ::close_all_menus);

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

_score_editor_target()
{
    if (isDefined(self.hd_score_is_coop) && self.hd_score_is_coop)
        return self scripts\zm\funciones\funciones_player::_get_coop_target();
    return self;
}

_score_editor_adj(delta)
{
    self scripts\zm\funciones\funciones_player::adjust_custom_score_amount(delta);
    self thread open_score_editor_menu(self.hd_score_is_coop);
}

_score_editor_set(val)
{
    self scripts\zm\funciones\funciones_player::set_custom_score_amount(val);
    if (val == 0)
        self scripts\zm\funciones\funciones_player::apply_set_custom_score(_score_editor_target());
    self thread open_score_editor_menu(self.hd_score_is_coop);
}

_score_editor_apply_add()
{
    self scripts\zm\funciones\funciones_player::apply_add_custom_score(_score_editor_target());
    self thread open_score_editor_menu(self.hd_score_is_coop);
}

_score_editor_apply_set()
{
    self scripts\zm\funciones\funciones_player::apply_set_custom_score(_score_editor_target());
    self thread open_score_editor_menu(self.hd_score_is_coop);
}

teleport_to_selected_point()
{
    self endon("disconnect");

    if (isDefined(self.menu_current) && isDefined(self.menu_current.items))
    {
        selected_item = self.menu_current.items[self.menu_current.selected];

        if (isDefined(selected_item.teleport_index))
        {
            index = selected_item.teleport_index;
            self teleport_to_point(index);
        }
    }
}

