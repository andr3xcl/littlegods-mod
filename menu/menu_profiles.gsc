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

open_custom_dev_categories_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_44", self);
    menu = create_menu(title, self);
    menu.parent_menu = "developer";
    
    
    categories = scripts\zm\sqllocal::load_custom_dev_categories(self);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_45", self), ::prompt_create_custom_dev_category);
    
    if (categories.size > 0)
    {
        add_menu_item(menu, "----------------------", ::do_nothing);
        foreach (cat in categories)
        {
            add_menu_item(menu, "^5[CAT] ^7" + cat, ::open_custom_dev_submenu, cat);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_46", self), ::do_nothing);
    }
    
    add_menu_item(menu, "----------------------", ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    
    show_menu(menu);
    self thread menu_control(menu);
}

prompt_create_custom_dev_category()
{
    self endon("disconnect");
    self thread close_all_menus();
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_1", self));
        
    self.is_typing_dev_cat = true;
    self thread watch_dev_cat_chat();
}

watch_dev_cat_chat()
{
    self endon("disconnect");
    self endon("stop_typing_dev_cat");

    while (isDefined(self.is_typing_dev_cat) && self.is_typing_dev_cat)
    {
        level waittill("say", message, player);
        if (player != self)
            continue;
        if (!isDefined(message) || message == "")
            continue;

        message = scripts\zm\sqllocal::trim_string(message);
        if (message == "")
            continue;

        if (toLower(message) == "!cancel" || toLower(message) == "cancel")
        {
            self.is_typing_dev_cat = false;
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_2", self));
            wait 0.3;
            self thread open_custom_dev_categories_menu();
            return;
        }

        success = scripts\zm\sqllocal::save_custom_dev_category(self, message);
        if (success)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_3", message, self));
        }
        else
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_4", self));
        }

        self.is_typing_dev_cat = false;
        wait 0.5;
        self thread open_custom_dev_categories_menu();
        return;
    }
}

open_custom_dev_submenu(category)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    
    self.adding_to_cat = undefined;
    
    title = "^5" + category;
    menu = create_menu(title, self);
    menu.parent_menu = "custom_dev_categories";
    
    items = scripts\zm\sqllocal::load_custom_dev_items(self, category);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_47", self), ::start_navigation_selection, category);
    
    if (items.size > 0)
    {
        add_menu_item(menu, "----------------------", ::do_nothing);
        foreach (key in items)
        {
            reg = level.func_registry[key];
            if (isDefined(reg))
            {
                name = scripts\zm\lang\lang::tr("reg_" + key, self);
                add_menu_item(menu, name, reg.func);
            }
            else if (isSubStr(key, "WPN|"))
            {
                weapon_name = getSubStr(key, 4);
                display_name = get_weapon_display_name(weapon_name);
                add_menu_item(menu, display_name, ::give_specific_weapon_menu, weapon_name);
            }
        }
    }
    
    add_menu_item(menu, "----------------------", ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_48", self), ::open_delete_items_submenu, category);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_49", self), ::delete_custom_dev_category, category);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_custom_dev_categories_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

add_item_to_custom_category(category, key)
{
    success = scripts\zm\sqllocal::save_custom_dev_item(self, category, key);
    
    if (success)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_5", self));
    }
    else
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_6", self));
    }
    
    wait 0.2;
    self thread open_custom_dev_submenu(category);
}

open_delete_items_submenu(category)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr1("mp_136", category, self);
    menu = create_menu(title, self);
    menu.parent_menu = "custom_dev_submenu_" + category;

    items = scripts\zm\sqllocal::load_custom_dev_items(self, category);

    if (items.size > 0)
    {
        foreach (key in items)
        {
            reg = level.func_registry[key];
            if (isDefined(reg))
            {
                name = scripts\zm\lang\lang::tr("reg_" + key, self);
                add_menu_item(menu, "^1[DEL] ^7" + name, ::delete_item_from_custom_category, category, key);
            }
            else if (isSubStr(key, "WPN|"))
            {
                weapon_name = getSubStr(key, 4);
                display_name = get_weapon_display_name(weapon_name);
                add_menu_item(menu, "^1[DEL] ^7" + display_name, ::delete_item_from_custom_category, category, key);
            }
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_50", self), ::do_nothing);
    }

    add_menu_item(menu, "----------------------", ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_custom_dev_submenu, category);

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

delete_item_from_custom_category(category, key)
{
    scripts\zm\sqllocal::remove_custom_dev_item_persistent(self, category, key);
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_7", self));
    
    wait 0.2;
    self thread open_delete_items_submenu(category);
}

delete_custom_dev_category(category)
{
    scripts\zm\sqllocal::delete_custom_dev_category_persistent(self, category);
    self iPrintLnBold(scripts\zm\lang\lang::tr("ma_29", self));
    
    wait 0.2;
    self thread open_custom_dev_categories_menu();
}

get_registry_key_by_func(func)
{
    keys = getArrayKeys(level.func_registry);
    foreach (key in keys)
    {
        if (level.func_registry[key].func == func)
            return key;
    }
    return undefined;
}

start_navigation_selection(category)
{
    self.adding_to_cat = category;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_8", self));
        
    self thread open_developer_menu();
}

add_item_to_custom_category_from_nav(category, key)
{
    
    if (key == "give_weapon")
    {
        if (isDefined(self.menu_current) && isDefined(self.menu_current.items[self.menu_current.selected]))
        {
            weapon_name = self.menu_current.items[self.menu_current.selected].weapon_name;
            if (isDefined(weapon_name))
            {
                key = "WPN|" + weapon_name;
            }
        }
    }
    
    success = scripts\zm\sqllocal::save_custom_dev_item(self, category, key);
    
    if (success)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_9", category, self));
    }
    
    self.adding_to_cat = undefined;
    wait 0.5;
    self thread open_custom_dev_submenu(category);
}

cancel_nav_selection()
{
    category = self.adding_to_cat;
    self.adding_to_cat = undefined;
    
    if (isDefined(category))
        self thread open_custom_dev_submenu(category);
    else
        self thread open_developer_menu();
}

open_startup_profile_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_51", self);
    menu = create_menu(title, self);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_52", self), ::load_default_startup);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_53", self), ::open_load_profiles_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_54", self), ::open_main_menu, true);
    
    show_menu(menu);
    self thread menu_control(menu);
}

load_default_startup()
{
    self notify("destroy_current_menu");
    wait 0.1;

    scripts\zm\sqllocal::load_menu_config(self);
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_10", self));
    
    
    if (isDefined(self.menu_style_index) && isDefined(level.apply_menu_style_func))
        self thread [[level.apply_menu_style_func]](self.menu_style_index);
        
    self thread open_main_menu(true);
}

open_manage_profiles_menu(from_account)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    
    if (isDefined(from_account) && from_account)
    {
        self thread open_load_profiles_menu_from_account();
        return;
    }
    
    title = scripts\zm\lang\lang::tr("mp_55", self);
    menu = create_menu(title, self);
    menu.parent_menu = "account";
    
    profiles = scripts\zm\sqllocal::get_player_profiles(self);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_56", self), ::prompt_create_profile, -1);
    
    if (profiles.size > 0)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_57", self), ::open_load_profiles_menu);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_58", self), ::open_delete_profile_menu);
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_59", self), ::do_nothing);
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_account_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

open_load_profiles_menu_from_account()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_60", self);
    menu = create_menu(title, self);
    menu.parent_menu = "account";
    
    profiles = scripts\zm\sqllocal::get_player_profiles(self);
    
    if (profiles.size > 0)
    {
        foreach (p in profiles)
        {
            add_menu_item(menu, p, ::load_profile_action, p);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_42", self), ::do_nothing);
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    
    show_menu(menu);
    self thread menu_control(menu);
}

open_load_profiles_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_61", self);
    menu = create_menu(title, self);
    
    
    if (isDefined(self.profile_prompted) && self.profile_prompted)
        menu.parent_menu = "manage_profiles";
    else
        menu.parent_menu = "startup_profile";
    
    profiles = scripts\zm\sqllocal::get_player_profiles(self);
    
    if (profiles.size > 0)
    {
        foreach (p in profiles)
        {
            add_menu_item(menu, p, ::load_profile_action, p);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_42", self), ::do_nothing);
    }
    
    if (menu.parent_menu == "startup_profile")
        add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_startup_profile_menu);
    else
        add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_manage_profiles_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

load_profile_action(profile_name)
{
    self notify("destroy_current_menu");
    wait 0.1;

    success = scripts\zm\sqllocal::load_menu_profile(self, profile_name);
    if (success)
    {
        
        self.current_profile_name = profile_name;
        
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_11", profile_name, self));
        
        
        if (isDefined(self.menu_style_index) && isDefined(level.apply_menu_style_func))
            self thread [[level.apply_menu_style_func]](self.menu_style_index);
    }
    wait 0.5;
    self thread open_main_menu(true);
}

open_delete_profile_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_62", self);
    menu = create_menu(title, self);
    menu.parent_menu = "manage_profiles";
    
    profiles = scripts\zm\sqllocal::get_player_profiles(self);
    
    if (profiles.size > 0)
    {
        foreach (p in profiles)
        {
            add_menu_item(menu, "^1[ELIMINAR] ^7" + p, ::delete_profile_action, p);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_42", self), ::do_nothing);
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_manage_profiles_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

delete_profile_action(profile_name)
{
    success = scripts\zm\sqllocal::delete_menu_profile(self, profile_name);
    if (success)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_12", profile_name, self));
    }
    wait 0.5;
    self thread open_delete_profile_menu();
}






open_match_profiles_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = "CONFIG.GODS";
    menu = create_menu(title, self);
    menu.parent_menu = "developer";
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_63", self), ::prompt_create_match_config);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_64", self), ::open_load_match_configs_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_65", self), ::open_missions_hub_menu, "");
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    
    show_menu(menu);
    self thread menu_control(menu);
}

prompt_create_match_config()
{
    self notify("destroy_current_menu");
    wait 0.1;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_13", self));
    
    self.is_typing_match_cfg = true;
    self thread watch_match_config_name_chat();
}

watch_match_config_name_chat()
{
    self endon("disconnect");
    self endon("stop_typing_match_cfg");

    while (isDefined(self.is_typing_match_cfg) && self.is_typing_match_cfg)
    {
        level waittill("say", message, player);
        if (player != self) continue;
        if (!isDefined(message) || message == "") continue;

        message = scripts\zm\sqllocal::trim_string(message);
        if (message == "") continue;

        if (toLower(message) == "!cancel" || toLower(message) == "cancel")
        {
            self.is_typing_match_cfg = false;
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_2", self));
            wait 0.3;
            self thread open_match_profiles_menu();
            return;
        }

        self.temp_config = spawnStruct();
        self.temp_config.maxhealth = 100;
        self.temp_config.score = 500;
        self.temp_config.box_cost = 950;
        self.temp_config.config_name_ref = message;

        success = scripts\zm\sqllocal::save_match_config(self, message, self.temp_config);
        self.is_typing_match_cfg = false;

        if (success)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_14", message, self));
            wait 0.5;
            self thread open_match_config_editor(message, true);
        }
        else
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_15", self));
            wait 0.5;
            self thread open_match_profiles_menu();
        }
        return;
    }
}

open_load_match_configs_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_66", self);
    menu = create_menu(title, self);
    menu.parent_menu = "match_profiles";
    
    configs = scripts\zm\sqllocal::get_player_match_configs(self);
    if (configs.size == 0)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_67", self), ::open_match_profiles_menu);
    }
    else
    {
        foreach (cfg in configs)
        {
            if (cfg != "")
            {
                display_name = cfg;
                if (isDefined(self.current_match_config_name) && self.current_match_config_name == cfg)
                {
                    display_name = "^2[SELEC] ^7" + display_name;
                }
                add_menu_item(menu, display_name, ::open_match_config_editor, cfg);
            }
        }
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_68", self), ::open_delete_match_config_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    
    show_menu(menu);
    self thread menu_control(menu);
}

open_match_config_editor(config_name, skip_load)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.15;

    if (!isDefined(skip_load) || !skip_load)
    {
        scripts\zm\sqllocal::load_match_config(self, config_name, false);
        if (isDefined(self.temp_config))
            self.temp_config.config_name_ref = config_name;
    }

    if (!isDefined(self.temp_config))
        self.temp_config = spawnStruct();

    t = self.temp_config;
    if (!isDefined(t.maxhealth) || t.maxhealth < 1) t.maxhealth = isDefined(self.maxhealth) ? self.maxhealth : 100;
    if (!isDefined(t.score))     t.score     = isDefined(self.score) ? self.score : 500;
    if (!isDefined(t.box_cost))  t.box_cost  = isDefined(self.box_cost) ? self.box_cost : 950;
    if (!isDefined(t.start_round) || t.start_round < 1) t.start_round = 1;
    if (!isDefined(t.cfg_godmode)) t.cfg_godmode = false;
    if (!isDefined(t.cfg_unlimited_ammo)) t.cfg_unlimited_ammo = false;
    if (!isDefined(t.cfg_perk_unlimited)) t.cfg_perk_unlimited = false;
    if (!isDefined(t.cfg_speed_x2)) t.cfg_speed_x2 = false;
    if (!isDefined(t.cfg_timescale_idx)) t.cfg_timescale_idx = 0;
    if (!isDefined(t.cfg_zombie_speed_idx)) t.cfg_zombie_speed_idx = 0;
    if (!isDefined(t.cfg_zombie_limit_idx)) t.cfg_zombie_limit_idx = 0;
    if (!isDefined(t.cfg_zombie_delay_idx)) t.cfg_zombie_delay_idx = 0;
    if (!isDefined(t.cfg_power_on)) t.cfg_power_on = false;
    if (!isDefined(t.cfg_doors_open)) t.cfg_doors_open = false;
    if (!isDefined(t.cfg_debris_open)) t.cfg_debris_open = false;
    if (!isDefined(t.cfg_bots_count)) t.cfg_bots_count = 0;
    if (!isDefined(t.cfg_bots_godmode)) t.cfg_bots_godmode = false;
    if (!isDefined(t.cfg_bots_ai)) t.cfg_bots_ai = true;
    if (!isDefined(t.cfg_fov)) t.cfg_fov = 65;
    if (!isDefined(t.cfg_third_person)) t.cfg_third_person = false;
    if (!isDefined(t.cfg_tpp_angle)) t.cfg_tpp_angle = 0;
    if (!isDefined(t.cfg_fog_disable)) t.cfg_fog_disable = false;
    if (!isDefined(t.cfg_visionset_idx)) t.cfg_visionset_idx = 5;
    t.config_name_ref = config_name;

    title = "EDITOR: " + config_name;
    menu = create_menu(title, self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_69", self), ::open_match_config_player_cat, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_70", self), ::open_match_config_loadout_cat, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_71", self), ::open_match_config_modes_cat, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_72", self), ::open_match_config_zombies_cat, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_73", self), ::open_match_config_map_cat, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_65", self), ::open_missions_hub_menu, config_name);

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_74", self), ::save_match_config_action, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_75", self), ::apply_match_config_action, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_load_match_configs_menu);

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


open_match_config_health_menu(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    t = self.temp_config;
    if (!isDefined(t.maxhealth) || t.maxhealth < 1) t.maxhealth = 100;

    title = scripts\zm\lang\lang::tr1("mp_76", t.maxhealth, self);
    menu = create_menu(title, self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_hp_p50", self),    ::adjust_match_config_health, config_name, 50);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_hp_p100", self),   ::adjust_match_config_health, config_name, 100);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_hp_p500", self),   ::adjust_match_config_health, config_name, 500);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_hp_p1000", self),  ::adjust_match_config_health, config_name, 1000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_hp_m50", self),    ::adjust_match_config_health, config_name, -50);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_hp_m100", self),   ::adjust_match_config_health, config_name, -100);
    add_menu_item(menu, "Preset: 100 (Normal)",        ::set_match_config_health_preset, config_name, 100);
    add_menu_item(menu, "Preset: 250 (Juggernog)",     ::set_match_config_health_preset, config_name, 250);
    add_menu_item(menu, "Preset: 500",                 ::set_match_config_health_preset, config_name, 500);
    add_menu_item(menu, "Preset: 1000",                ::set_match_config_health_preset, config_name, 1000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_type_chat", self), ::prompt_match_config_numeric, config_name, "max_health", t.maxhealth);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_player_cat, config_name);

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


adjust_match_config_health(config_name, delta)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    if (!isDefined(self.temp_config.maxhealth) || self.temp_config.maxhealth < 1)
        self.temp_config.maxhealth = 100;

    new_val = self.temp_config.maxhealth + delta;
    if (new_val < 50) new_val = 50;
    self.temp_config.maxhealth = new_val;

    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_76", new_val, self));
}


set_match_config_health_preset(config_name, val)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    if (val < 50) val = 50;
    self.temp_config.maxhealth = val;

    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_76", val, self));
}

open_match_config_score_menu(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    t = self.temp_config;
    if (!isDefined(t.score) || t.score < 0) t.score = 500;
    if (t.score > 1000000) t.score = 1000000;

    title = scripts\zm\lang\lang::tr1("mp_77", t.score, self);
    menu = create_menu(title, self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_sc_p500", self),   ::adjust_match_config_score, config_name, 500);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_sc_p1000", self),  ::adjust_match_config_score, config_name, 1000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_sc_p5000", self),  ::adjust_match_config_score, config_name, 5000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_sc_p50000", self), ::adjust_match_config_score, config_name, 50000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_sc_m500", self),   ::adjust_match_config_score, config_name, -500);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_sc_m5000", self),  ::adjust_match_config_score, config_name, -5000);
    add_menu_item(menu, "Preset: 500 (Normal)",            ::set_match_config_score_preset, config_name, 500);
    add_menu_item(menu, "Preset: 5000",                    ::set_match_config_score_preset, config_name, 5000);
    add_menu_item(menu, "Preset: 25000",                   ::set_match_config_score_preset, config_name, 25000);
    add_menu_item(menu, "Preset: 1000000 (Max)",           ::set_match_config_score_preset, config_name, 1000000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_type_chat", self), ::prompt_match_config_numeric, config_name, "starting_score", t.score);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_player_cat, config_name);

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

adjust_match_config_score(config_name, delta)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    if (!isDefined(self.temp_config.score) || self.temp_config.score < 0)
        self.temp_config.score = 500;

    new_val = self.temp_config.score + delta;
    if (new_val < 0) new_val = 0;
    if (new_val > 1000000) new_val = 1000000;
    self.temp_config.score = new_val;

    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_77", new_val, self));
}

set_match_config_score_preset(config_name, val)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    if (val < 0) val = 0;
    if (val > 1000000) val = 1000000;
    self.temp_config.score = val;

    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_77", val, self));
}

open_match_config_box_cost_menu(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    t = self.temp_config;
    if (!isDefined(t.box_cost) || t.box_cost < 0) t.box_cost = 950;
    if (t.box_cost > 10000) t.box_cost = 10000;

    title = scripts\zm\lang\lang::tr1("mp_78", t.box_cost, self);
    menu = create_menu(title, self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_bc_p100", self),  ::adjust_match_config_box_cost, config_name, 100);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_bc_p500", self),  ::adjust_match_config_box_cost, config_name, 500);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_bc_p1000", self), ::adjust_match_config_box_cost, config_name, 1000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_bc_m100", self),  ::adjust_match_config_box_cost, config_name, -100);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_bc_m500", self),  ::adjust_match_config_box_cost, config_name, -500);
    add_menu_item(menu, "Preset: 10 (Fire Sale)",          ::set_match_config_box_cost_preset, config_name, 10);
    add_menu_item(menu, "Preset: 500",                     ::set_match_config_box_cost_preset, config_name, 500);
    add_menu_item(menu, "Preset: 950 (Normal)",            ::set_match_config_box_cost_preset, config_name, 950);
    add_menu_item(menu, "Preset: 10000 (Max)",             ::set_match_config_box_cost_preset, config_name, 10000);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_type_chat", self), ::prompt_match_config_numeric, config_name, "box_cost", t.box_cost);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_player_cat, config_name);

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

adjust_match_config_box_cost(config_name, delta)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    if (!isDefined(self.temp_config.box_cost) || self.temp_config.box_cost < 0)
        self.temp_config.box_cost = 950;

    new_val = self.temp_config.box_cost + delta;
    if (new_val < 0) new_val = 0;
    if (new_val > 10000) new_val = 10000;
    self.temp_config.box_cost = new_val;

    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_78", new_val, self));
}

set_match_config_box_cost_preset(config_name, val)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    if (val < 0) val = 0;
    if (val > 10000) val = 10000;
    self.temp_config.box_cost = val;

    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_78", val, self));
}

open_match_config_player_cat(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    t = self.temp_config;
    ts_scales = [];
    ts_scales[0] = 1.0; ts_scales[1] = 1.5; ts_scales[2] = 2.0; ts_scales[3] = 0.5; ts_scales[4] = 0.25;
    ts_idx = isDefined(t.cfg_timescale_idx) ? t.cfg_timescale_idx : 0;
    ts_lbl = "x" + ts_scales[ts_idx];
    spd_lbl = (isDefined(t.cfg_speed_x2) && t.cfg_speed_x2) ? "ON" : "OFF";
    fov_val = isDefined(t.cfg_fov) ? t.cfg_fov : 65;
    tpp_lbl = (isDefined(t.cfg_third_person) && t.cfg_third_person) ? "ON" : "OFF";
    ang_val = isDefined(t.cfg_tpp_angle) ? t.cfg_tpp_angle : 0;
    fog_lbl = (isDefined(t.cfg_fog_disable) && t.cfg_fog_disable) ? (scripts\zm\lang\lang::tr("mp_79", self)) : "Normal";
    vs_names = array("Zombie Blood", "Afterlife", "Turned", "Who's Who", "Audio Log", "Normal");
    vs_idx = isDefined(t.cfg_visionset_idx) ? t.cfg_visionset_idx : 5;
    if (vs_idx < 0 || vs_idx >= vs_names.size) vs_idx = 5;

    menu = create_menu(scripts\zm\lang\lang::tr("mp_80", self), self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_137", t.maxhealth, self), ::open_match_config_health_menu, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_138", t.score, self), ::open_match_config_score_menu, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_139", t.box_cost, self), ::open_match_config_box_cost_menu, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_140", spd_lbl, self), ::toggle_match_config_bool, config_name, "cfg_speed_x2", "player");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("fc_8", ts_lbl, self), ::cycle_match_config_timescale, config_name);
    add_menu_item(menu, "FOV: ^5" + fov_val, ::cycle_match_config_fov, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("fp_60", tpp_lbl, self), ::toggle_match_config_bool, config_name, "cfg_third_person", "player");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_141", ang_val, self), ::cycle_match_config_tpp_angle, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_142", fog_lbl, self), ::toggle_match_config_bool, config_name, "cfg_fog_disable", "player");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("fw_33", vs_names[vs_idx], self), ::cycle_match_config_visionset, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_editor, config_name, true);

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

open_match_config_loadout_cat(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    t = self.temp_config;
    weapon_display = (isDefined(t.start_weapon) && t.start_weapon != "") ? get_weapon_display_name(t.start_weapon) : "Default";
    if (isDefined(t.start_weapon) && t.start_weapon != "" && isDefined(t.start_weapon_upgraded) && t.start_weapon_upgraded)
        weapon_display += " (UP)";

    perks_count = (isDefined(t.start_perks) && t.start_perks != "") ? strTok(t.start_perks, ",").size : 0;
    perks_status = (perks_count > 0) ? "(" + perks_count + ")" : "None";
    pu_lbl = (isDefined(t.cfg_perk_unlimited) && t.cfg_perk_unlimited) ? "ON" : "OFF";

    menu = create_menu(scripts\zm\lang\lang::tr("mp_81", self), self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_143", weapon_display, self), ::select_match_start_weapon, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_144", perks_status, self), ::open_match_config_perks_menu, config_name);
    add_menu_item(menu, "Perk Unlimited: " + pu_lbl, ::toggle_match_config_bool, config_name, "cfg_perk_unlimited", "loadout");
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_editor, config_name, true);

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

open_match_config_modes_cat(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    t = self.temp_config;
    gm_lbl = (isDefined(t.cfg_godmode) && t.cfg_godmode) ? "ON" : "OFF";
    ammo_lbl = (isDefined(t.cfg_unlimited_ammo) && t.cfg_unlimited_ammo) ? "ON" : "OFF";
    bots_cnt = isDefined(t.cfg_bots_count) ? t.cfg_bots_count : 0;
    bots_gm_lbl = (isDefined(t.cfg_bots_godmode) && t.cfg_bots_godmode) ? "ON" : "OFF";
    bots_ai_lbl = (!isDefined(t.cfg_bots_ai) || t.cfg_bots_ai) ? "ON" : "OFF";

    menu = create_menu(scripts\zm\lang\lang::tr("mp_82", self), self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, "God Mode: " + gm_lbl, ::toggle_match_config_bool, config_name, "cfg_godmode", "modes");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_145", ammo_lbl, self), ::toggle_match_config_bool, config_name, "cfg_unlimited_ammo", "modes");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_146", bots_cnt, self), ::cycle_match_config_bots, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_147", bots_ai_lbl, self), ::toggle_match_config_bool, config_name, "cfg_bots_ai", "modes");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_148", bots_gm_lbl, self), ::toggle_match_config_bool, config_name, "cfg_bots_godmode", "modes");
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_editor, config_name, true);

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

open_match_config_zombies_cat(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    t = self.temp_config;
    rnd = isDefined(t.start_round) ? t.start_round : 1;

    spd_names = [];
    spd_names[0] = "Default"; spd_names[1] = "Normal"; spd_names[2] = "Sprint"; spd_names[3] = "SuperSprint"; spd_names[4] = "Walk";
    spd_idx = isDefined(t.cfg_zombie_speed_idx) ? t.cfg_zombie_speed_idx : 0;

    lim_names = [];
    lim_names[0] = "Default"; lim_names[1] = "6"; lim_names[2] = "12"; lim_names[3] = "24"; lim_names[4] = "32"; lim_names[5] = "48"; lim_names[6] = "64";
    lim_idx = isDefined(t.cfg_zombie_limit_idx) ? t.cfg_zombie_limit_idx : 0;

    del_names = [];
    del_names[0] = "Default"; del_names[1] = "2.0s"; del_names[2] = "1.0s"; del_names[3] = "0.5s"; del_names[4] = "0.1s"; del_names[5] = "5.0s"; del_names[6] = "10.0s";
    del_idx = isDefined(t.cfg_zombie_delay_idx) ? t.cfg_zombie_delay_idx : 0;

    menu = create_menu(scripts\zm\lang\lang::tr("mp_83", self), self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_149", rnd, self), ::open_match_config_round_menu, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("fz_39", spd_names[spd_idx], self), ::cycle_match_config_zombie_speed, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_150", lim_names[lim_idx], self), ::cycle_match_config_zombie_limit, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_151", del_names[del_idx], self), ::cycle_match_config_zombie_delay, config_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_editor, config_name, true);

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

open_match_config_map_cat(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    t = self.temp_config;
    pw_lbl = (isDefined(t.cfg_power_on) && t.cfg_power_on) ? "ON" : "OFF";
    dr_lbl = (isDefined(t.cfg_doors_open) && t.cfg_doors_open) ? "ON" : "OFF";
    db_lbl = (isDefined(t.cfg_debris_open) && t.cfg_debris_open) ? "ON" : "OFF";

    menu = create_menu(scripts\zm\lang\lang::tr("mp_84", self), self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_152", pw_lbl, self), ::toggle_match_config_bool, config_name, "cfg_power_on", "map");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_153", dr_lbl, self), ::toggle_match_config_bool, config_name, "cfg_doors_open", "map");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_154", db_lbl, self), ::toggle_match_config_bool, config_name, "cfg_debris_open", "map");
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_editor, config_name, true);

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

open_match_config_round_menu(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    t = self.temp_config;
    if (!isDefined(t.start_round) || t.start_round < 1) t.start_round = 1;

    menu = create_menu(scripts\zm\lang\lang::tr1("mp_85", t.start_round, self), self);
    menu.parent_menu = "match_load";

    add_menu_item(menu, "^2+1",  ::adjust_match_config_round, config_name, 1);
    add_menu_item(menu, "^2+5",  ::adjust_match_config_round, config_name, 5);
    add_menu_item(menu, "^2+10", ::adjust_match_config_round, config_name, 10);
    add_menu_item(menu, "^1-1",  ::adjust_match_config_round, config_name, -1);
    add_menu_item(menu, "^1-5",  ::adjust_match_config_round, config_name, -5);
    add_menu_item(menu, "Preset: 1 (Normal)", ::set_match_config_round_preset, config_name, 1);
    add_menu_item(menu, "Preset: 10",         ::set_match_config_round_preset, config_name, 10);
    add_menu_item(menu, "Preset: 20",         ::set_match_config_round_preset, config_name, 20);
    add_menu_item(menu, "Preset: 50",         ::set_match_config_round_preset, config_name, 50);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_86", self), ::prompt_match_config_numeric, config_name, "start_round", t.start_round);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_match_config_zombies_cat, config_name);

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

_mc_update_title(new_title)
{
    if (!isDefined(self.menu_current)) return;
    self.menu_current.title = new_title;
    if (isDefined(self.menu_current.title_text))
        self.menu_current.title_text setTextUnlimited(new_title);
    if (isDefined(self.menu_current.title_shadow))
        self.menu_current.title_shadow setTextUnlimited(new_title);
}

_mc_update_selected_item(new_label)
{
    if (!isDefined(self.menu_current) || !isDefined(self.menu_current.selected)) return;
    idx = self.menu_current.selected;
    if (isDefined(self.menu_current.items[idx]) && isDefined(self.menu_current.items[idx].item))
        self.menu_current.items[idx].item setTextUnlimited(new_label);
}

adjust_match_config_round(config_name, delta)
{
    new_val = self.temp_config.start_round + delta;
    if (new_val < 1) new_val = 1;
    if (new_val > 255) new_val = 255;
    self.temp_config.start_round = new_val;
    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_85", new_val, self));
}

set_match_config_round_preset(config_name, val)
{
    if (val < 1) val = 1;
    if (val > 255) val = 255;
    self.temp_config.start_round = val;
    self _mc_update_title(scripts\zm\lang\lang::tr1("mp_85", val, self));
}

toggle_match_config_bool(config_name, field, cat)
{
    t = self.temp_config;
    new_state = false;
    label = "";

    if (field == "cfg_godmode")
    {
        t.cfg_godmode = !(isDefined(t.cfg_godmode) && t.cfg_godmode);
        new_state = t.cfg_godmode;
        label = "God Mode: " + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_unlimited_ammo")
    {
        t.cfg_unlimited_ammo = !(isDefined(t.cfg_unlimited_ammo) && t.cfg_unlimited_ammo);
        new_state = t.cfg_unlimited_ammo;
        label = (scripts\zm\lang\lang::tr("mp_87", self)) + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_perk_unlimited")
    {
        t.cfg_perk_unlimited = !(isDefined(t.cfg_perk_unlimited) && t.cfg_perk_unlimited);
        new_state = t.cfg_perk_unlimited;
        label = "Perk Unlimited: " + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_speed_x2")
    {
        t.cfg_speed_x2 = !(isDefined(t.cfg_speed_x2) && t.cfg_speed_x2);
        new_state = t.cfg_speed_x2;
        label = (scripts\zm\lang\lang::tr("mp_88", self)) + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_power_on")
    {
        t.cfg_power_on = !(isDefined(t.cfg_power_on) && t.cfg_power_on);
        new_state = t.cfg_power_on;
        label = (scripts\zm\lang\lang::tr("mp_89", self)) + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_doors_open")
    {
        t.cfg_doors_open = !(isDefined(t.cfg_doors_open) && t.cfg_doors_open);
        new_state = t.cfg_doors_open;
        label = (scripts\zm\lang\lang::tr("mp_90", self)) + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_debris_open")
    {
        t.cfg_debris_open = !(isDefined(t.cfg_debris_open) && t.cfg_debris_open);
        new_state = t.cfg_debris_open;
        label = (scripts\zm\lang\lang::tr("mp_91", self)) + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_bots_godmode")
    {
        t.cfg_bots_godmode = !(isDefined(t.cfg_bots_godmode) && t.cfg_bots_godmode);
        new_state = t.cfg_bots_godmode;
        label = (scripts\zm\lang\lang::tr("fb_12", self)) + (new_state ? "ON" : "OFF");
    }
    else if (field == "cfg_bots_ai")
    {
        t.cfg_bots_ai = !(isDefined(t.cfg_bots_ai) && t.cfg_bots_ai);
        new_state = t.cfg_bots_ai;
        label = (scripts\zm\lang\lang::tr("mp_92", self)) + (new_state ? "ON" : "OFF");
    }

    self _mc_update_selected_item(label);
}

cycle_match_config_bots(config_name)
{
    t = self.temp_config;
    if (!isDefined(t.cfg_bots_count)) t.cfg_bots_count = 0;
    t.cfg_bots_count = (t.cfg_bots_count + 1) % 4;
    lbl = (scripts\zm\lang\lang::tr("mp_93", self)) + t.cfg_bots_count;
    self _mc_update_selected_item(lbl);
}

cycle_match_config_timescale(config_name)
{
    t = self.temp_config;
    if (!isDefined(t.cfg_timescale_idx)) t.cfg_timescale_idx = 0;
    t.cfg_timescale_idx = (t.cfg_timescale_idx + 1) % 5;

    ts_scales = [];
    ts_scales[0] = 1.0; ts_scales[1] = 1.5; ts_scales[2] = 2.0; ts_scales[3] = 0.5; ts_scales[4] = 0.25;
    lbl = (scripts\zm\lang\lang::tr("mp_94", self)) + ts_scales[t.cfg_timescale_idx];
    self _mc_update_selected_item(lbl);
}

cycle_match_config_zombie_speed(config_name)
{
    t = self.temp_config;
    if (!isDefined(t.cfg_zombie_speed_idx)) t.cfg_zombie_speed_idx = 0;
    t.cfg_zombie_speed_idx = (t.cfg_zombie_speed_idx + 1) % 5;

    spd_names = [];
    spd_names[0] = "Default"; spd_names[1] = "Normal"; spd_names[2] = "Sprint"; spd_names[3] = "SuperSprint"; spd_names[4] = "Walk";
    lbl = (scripts\zm\lang\lang::tr("mp_95", self)) + spd_names[t.cfg_zombie_speed_idx];
    self _mc_update_selected_item(lbl);
}

cycle_match_config_zombie_limit(config_name)
{
    t = self.temp_config;
    if (!isDefined(t.cfg_zombie_limit_idx)) t.cfg_zombie_limit_idx = 0;
    t.cfg_zombie_limit_idx = (t.cfg_zombie_limit_idx + 1) % 7;

    lim_names = [];
    lim_names[0] = "Default"; lim_names[1] = "6"; lim_names[2] = "12"; lim_names[3] = "24"; lim_names[4] = "32"; lim_names[5] = "48"; lim_names[6] = "64";
    lbl = (scripts\zm\lang\lang::tr("mp_96", self)) + lim_names[t.cfg_zombie_limit_idx];
    self _mc_update_selected_item(lbl);
}

cycle_match_config_zombie_delay(config_name)
{
    t = self.temp_config;
    if (!isDefined(t.cfg_zombie_delay_idx)) t.cfg_zombie_delay_idx = 0;
    t.cfg_zombie_delay_idx = (t.cfg_zombie_delay_idx + 1) % 7;

    del_names = [];
    del_names[0] = "Default"; del_names[1] = "2.0s"; del_names[2] = "1.0s"; del_names[3] = "0.5s"; del_names[4] = "0.1s"; del_names[5] = "5.0s"; del_names[6] = "10.0s";
    lbl = (scripts\zm\lang\lang::tr("mp_97", self)) + del_names[t.cfg_zombie_delay_idx];
    self _mc_update_selected_item(lbl);
}



apply_match_config_action(config_name)
{
    scripts\zm\sqllocal::apply_match_config_from_temp(self);
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_16", self));
}

prompt_match_config_numeric(config_name, setting, current_val)
{
    self notify("destroy_current_menu");
    wait 0.1;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr2("mp_17", setting, current_val, self));
    
    self.is_typing_numeric = true;
    self thread watch_match_config_numeric_chat(config_name, setting);
}

watch_match_config_numeric_chat(config_name, key)
{
    self endon("disconnect");
    self endon("stop_typing_numeric");

    while (isDefined(self.is_typing_numeric) && self.is_typing_numeric)
    {
        level waittill("say", message, player);
        if (player != self) continue;
        if (!isDefined(message) || message == "") continue;

        message = scripts\zm\sqllocal::trim_string(message);
        if (message == "") continue;

        if (toLower(message) == "!cancel" || toLower(message) == "cancel")
        {
            self.is_typing_numeric = false;
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_18", self));
            wait 0.3;
            if (key == "max_health") self thread open_match_config_health_menu(config_name);
            else if (key == "starting_score") self thread open_match_config_score_menu(config_name);
            else if (key == "box_cost") self thread open_match_config_box_cost_menu(config_name);
            else if (key == "start_round") self thread open_match_config_round_menu(config_name);
            else self thread open_match_config_editor(config_name, true);
            return;
        }

        val = int(message);
        if (key == "max_health" && val < 1)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_19", self));
            continue;
        }
        if (val < 0)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_20", self));
            continue;
        }
        if (key == "starting_score" && val > 1000000)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_21", self));
            continue;
        }
        if (key == "box_cost" && val > 10000)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_22", self));
            continue;
        }
        if (key == "start_round" && (val < 1 || val > 255))
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_23", self));
            continue;
        }

        if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
        t = self.temp_config;

        if (key == "max_health")           t.maxhealth = val;
        else if (key == "starting_score")  t.score = val;
        else if (key == "box_cost")        t.box_cost = val;
        else if (key == "wunderfizz_cost") t.wunderfizz_cost = val;
        else if (key == "start_round")     t.start_round = val;

        self.is_typing_numeric = false;
        wait 0.4;
        if (key == "max_health") self thread open_match_config_health_menu(config_name);
        else if (key == "starting_score") self thread open_match_config_score_menu(config_name);
        else if (key == "box_cost") self thread open_match_config_box_cost_menu(config_name);
        else if (key == "start_round") self thread open_match_config_round_menu(config_name);
        else self thread open_match_config_editor(config_name, true);
        return;
    }
}

save_match_config_action(config_name)
{
    success = scripts\zm\sqllocal::save_match_config_from_temp(self, config_name);
    if (success)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_24", self));
    }
}



delete_match_config_action(config_name)
{
    success = scripts\zm\sqllocal::delete_match_config(self, config_name);
    if (success)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_25", config_name, self));
    }
    wait 0.5;
    
    
    configs = scripts\zm\sqllocal::get_player_match_configs(self);
    if (configs.size > 0)
    {
        self thread open_delete_match_config_menu();
    }
    else
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_26", self));
        wait 1;
        self thread open_match_profiles_menu(); 
    }
}

open_startup_match_config_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_98", self);
    menu = create_menu(title, self);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_99", self), ::open_load_match_configs_startup_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_100", self), ::skip_match_config_startup);
    
    show_menu(menu);
    self thread menu_control(menu);
}

open_load_match_configs_startup_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_66", self);
    menu = create_menu(title, self);
    menu.parent_menu = "match_startup";
    
    configs = scripts\zm\sqllocal::get_player_match_configs(self);
    if (configs.size > 0)
    {
        foreach (cfg in configs)
        {
            if (cfg != "")
                add_menu_item(menu, cfg, ::load_match_config_startup_action, cfg);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_101", self), ::do_nothing);
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_startup_match_config_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

load_match_config_startup_action(config_name)
{
    success = scripts\zm\sqllocal::load_match_config(self, config_name);
    if (success)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_27", config_name, self));
    }
    
    self.match_config_prompted = true;
    self thread open_main_menu(false);
}

skip_match_config_startup()
{
    self.match_config_prompted = true;
    self thread open_main_menu(false);
}

open_delete_match_config_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_102", self);
    menu = create_menu(title, self);
    menu.parent_menu = "match_load";
    
    configs = scripts\zm\sqllocal::get_player_match_configs(self);
    foreach (cfg in configs)
    {
        if (cfg != "")
            add_menu_item(menu, cfg, ::delete_match_config_action, cfg);
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_load_match_configs_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

open_account_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_103", self);
    menu = create_menu(title, self);
    menu.parent_menu = "main";
    
    
    name = isDefined(self.name) ? self.name : "Unknown";
    guid = self getGuid();
    
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_155", name, self), ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_156", guid, self), ::do_nothing);
    
    add_menu_item(menu, "----------------------", ::do_nothing);
    
    
    bank_value = scripts\zm\sqllocal::get_bank_balance(self);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_157", bank_value, self), ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_104", self), ::open_bank_menu);
    
    
    current_profile = scripts\zm\lang\lang::tr("mp_105", self);
    if (isDefined(self.current_profile_name) && self.current_profile_name != "")
        current_profile = "^2" + self.current_profile_name;
    
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_158", current_profile, self), ::do_nothing);
    
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_106", self), ::open_manage_profiles_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_107", self), ::open_settings_menu);
    
    add_menu_item(menu, "----------------------", ::do_nothing);
    
    
    lang = scripts\zm\lang\lang::tr("lang_name", self);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_159", lang, self), ::open_language_selection_menu, "account");
    
    add_menu_item(menu, "----------------------", ::do_nothing);
    
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_108", self), ::open_developer_settings_menu);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    
    show_menu(menu);
    self thread menu_control(menu);
}

open_developer_settings_menu()
{
    self endon("disconnect");
    
    
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_109", self);
    menu = create_menu(title, self);
    menu.parent_menu = "account";
    
    
    current_pass = isDefined(self.dev_password) ? self.dev_password : "admin";
    
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_160", current_pass, self), ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_110", self), ::prompt_change_dev_password);
    
    if (isDefined(self.dev_password) && self.dev_password != "admin")
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_111", self), ::disable_dev_password_action);
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_account_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

prompt_change_dev_password()
{
    self endon("disconnect");
    self thread close_all_menus();
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_28", self));
    
    self.is_changing_dev_pass = true;
    self.dev_pass_step = 1; 
}

disable_dev_password_action()
{
    self.dev_password = "admin";
    
    filename = undefined;
    if (isDefined(self.current_profile_name) && self.current_profile_name != "")
        filename = "scriptdata/profiles/" + self getGuid() + "/" + self.current_profile_name + ".txt";
        
    scripts\zm\sqllocal::save_menu_config(self, filename, true); 
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_29", self));
    
    self thread open_developer_settings_menu();
}

watch_dev_password_chat(message)
{
    self endon("disconnect");
    
    if (!isDefined(self.is_changing_dev_pass) || !self.is_changing_dev_pass)
        return;
        
    msg = scripts\zm\sqllocal::trim_string(message);
    
    if (msg == "" || msg == "!cancel")
    {
        self.is_changing_dev_pass = false;
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_30", self));
        wait 0.5;
        self thread open_developer_settings_menu();
        return;
    }
    
    if (self.dev_pass_step == 1)
    {
        self.temp_dev_pass = msg;
        self.dev_pass_step = 2;
        
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_31", self));
    }
    else if (self.dev_pass_step == 2)
    {
        if (msg == self.temp_dev_pass)
        {
            self.dev_password = msg;
            self.is_changing_dev_pass = false;
            self.developer_mode_unlocked = false; 
            
            filename = undefined;
            if (isDefined(self.current_profile_name) && self.current_profile_name != "")
                filename = "scriptdata/profiles/" + self getGuid() + "/" + self.current_profile_name + ".txt";
                
            scripts\zm\sqllocal::save_menu_config(self, filename, true);
            
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_32", self));
            
            wait 0.5;
            self thread open_account_menu(); 
        }
        else
        {
            self.is_changing_dev_pass = false;
            self iPrintLnBold(scripts\zm\lang\lang::tr("mp_33", self));
            
            wait 0.5;
            self thread open_developer_settings_menu();
        }
    }
}

select_match_start_weapon(config_name)
{
    self.selecting_match_start_weapon = true;
    self.match_config_editing_name = config_name;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_34", self));
    
    self thread open_weapons_menu();
}

prompt_match_start_weapon_upgrade(config_name, weapon_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    title = scripts\zm\lang\lang::tr("mp_112", self);
    menu = create_menu(title, self);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_113", self), ::select_match_start_weapon_camo, config_name, weapon_name, true);
    add_menu_item(menu, scripts\zm\lang\lang::tr("no", self), ::select_match_start_weapon_camo, config_name, weapon_name, false);
    
    show_menu(menu);
    self thread menu_control(menu);
}

select_match_start_weapon_camo(config_name, weapon_name, upgraded)
{
    self.selecting_match_start_weapon_camo = true;
    self.temp_config_name = config_name;
    self.temp_config_weapon = weapon_name;
    self.temp_config_upgraded = upgraded;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_35", self));
    
    self thread open_camo_menu();
}

match_config_set_weapon_final(camo_index)
{
    config_name = self.temp_config_name;
    
    
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    self.temp_config.start_weapon = self.temp_config_weapon;
    self.temp_config.start_weapon_upgraded = self.temp_config_upgraded;
    self.temp_config.start_weapon_camo = camo_index;
    
    
    self.temp_config_name = undefined;
    self.temp_config_weapon = undefined;
    self.temp_config_upgraded = undefined;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_36", self));
    
    self thread open_match_config_editor(config_name, true); 
}

open_match_config_perks_menu(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("mp_114", self);
    menu = create_menu(title, self);
    menu.match_config_name = config_name;
    
    
    active_perks = [];
    t = self.temp_config;
    if (isDefined(t) && isDefined(t.start_perks) && t.start_perks != "")
    {
        current_list = strTok(t.start_perks, ",");
        foreach(perk in current_list)
            active_perks[perk] = true;
    }
    
    
    perk_defs = [];
    perk_defs[0] = spawnStruct(); perk_defs[0].key = "specialty_armorvest"; perk_defs[0].name = "Juggernog"; perk_defs[0].check = "level.zombiemode_using_juggernaut_perk";
    perk_defs[1] = spawnStruct(); perk_defs[1].key = "specialty_fastreload"; perk_defs[1].name = "Speed Cola"; perk_defs[1].check = "level.zombiemode_using_sleightofhand_perk";
    perk_defs[2] = spawnStruct(); perk_defs[2].key = "specialty_quickrevive"; perk_defs[2].name = "Quick Revive"; perk_defs[2].check = "level.zombiemode_using_revive_perk";
    perk_defs[3] = spawnStruct(); perk_defs[3].key = "specialty_rof"; perk_defs[3].name = "Double Tap"; perk_defs[3].check = "level.zombiemode_using_doubletap_perk";
    perk_defs[4] = spawnStruct(); perk_defs[4].key = "specialty_longersprint"; perk_defs[4].name = "Stamin-Up"; perk_defs[4].check = "level.zombiemode_using_marathon_perk";
    perk_defs[5] = spawnStruct(); perk_defs[5].key = "specialty_flakjacket"; perk_defs[5].name = "PhD Flopper"; perk_defs[5].check = "level._custom_perks['specialty_flakjacket']"; 
    perk_defs[6] = spawnStruct(); perk_defs[6].key = "specialty_additionalprimaryweapon"; perk_defs[6].name = "Mule Kick"; perk_defs[6].check = "level.zombiemode_using_additionalprimaryweapon_perk";
    perk_defs[7] = spawnStruct(); perk_defs[7].key = "specialty_deadshot"; perk_defs[7].name = "Deadshot"; perk_defs[7].check = "level.zombiemode_using_deadshot_perk";
    perk_defs[8] = spawnStruct(); perk_defs[8].key = "specialty_grenadepulldeath"; perk_defs[8].name = "Electric Cherry"; perk_defs[8].check = "level._custom_perks['specialty_grenadepulldeath']";
    perk_defs[9] = spawnStruct(); perk_defs[9].key = "specialty_scavenger"; perk_defs[9].name = "Tombstone"; perk_defs[9].check = "level.zombiemode_using_tombstone_perk";
    perk_defs[10] = spawnStruct(); perk_defs[10].key = "specialty_finalstand"; perk_defs[10].name = "Who's Who"; perk_defs[10].check = "level.zombiemode_using_chugabud_perk";
    perk_defs[11] = spawnStruct(); perk_defs[11].key = "specialty_nomotionsensor"; perk_defs[11].name = "Vulture Aid"; perk_defs[11].check = "level._custom_perks['specialty_nomotionsensor']";
    
    foreach(def in perk_defs)
    {
        is_available = false;
        
        
        if (def.key == "specialty_armorvest") is_available = (isDefined(level.zombiemode_using_juggernaut_perk) && level.zombiemode_using_juggernaut_perk);
        else if (def.key == "specialty_fastreload") is_available = (isDefined(level.zombiemode_using_sleightofhand_perk) && level.zombiemode_using_sleightofhand_perk);
        else if (def.key == "specialty_quickrevive") is_available = (isDefined(level.zombiemode_using_revive_perk) && level.zombiemode_using_revive_perk);
        else if (def.key == "specialty_rof") is_available = (isDefined(level.zombiemode_using_doubletap_perk) && level.zombiemode_using_doubletap_perk);
        else if (def.key == "specialty_longersprint") is_available = (isDefined(level.zombiemode_using_marathon_perk) && level.zombiemode_using_marathon_perk);
        else if (def.key == "specialty_flakjacket") is_available = (isDefined(level._custom_perks) && isDefined(level._custom_perks["specialty_flakjacket"]) && (level.script != "zm_buried"));
        else if (def.key == "specialty_additionalprimaryweapon") is_available = (isDefined(level.zombiemode_using_additionalprimaryweapon_perk) && level.zombiemode_using_additionalprimaryweapon_perk);
        else if (def.key == "specialty_deadshot") is_available = (isDefined(level.zombiemode_using_deadshot_perk) && level.zombiemode_using_deadshot_perk);
        else if (def.key == "specialty_grenadepulldeath") is_available = (isDefined(level._custom_perks) && isDefined(level._custom_perks["specialty_grenadepulldeath"]));
        else if (def.key == "specialty_scavenger") is_available = (isDefined(level.zombiemode_using_tombstone_perk) && level.zombiemode_using_tombstone_perk);
        else if (def.key == "specialty_finalstand") is_available = (isDefined(level.zombiemode_using_chugabud_perk) && level.zombiemode_using_chugabud_perk);
        else if (def.key == "specialty_nomotionsensor") is_available = (isDefined(level._custom_perks) && isDefined(level._custom_perks["specialty_nomotionsensor"]));
        
        if (is_available)
        {
            status = (isDefined(active_perks[def.key])) ? "^2[ON]" : "^1[OFF]";
            item = add_menu_item(menu, def.name + ": " + status, ::toggle_match_config_perk, def.key);
            item.perk_display_name = def.name;
        }
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_115", self), ::select_all_match_config_perks, true);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_116", self), ::select_all_match_config_perks, false);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_117", self), ::save_match_config_perks, config_name);

    show_menu(menu);
    self thread menu_control(menu);
}

toggle_match_config_perk(perk_key)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    
    if (isDefined(self.temp_config.start_perks) && self.temp_config.start_perks != "")
        current_list = strTok(self.temp_config.start_perks, ",");
    else
        current_list = [];
        
    found = false;
    new_string = "";
    
    foreach(p in current_list)
    {
        if (p == perk_key) found = true; 
        else new_string = (new_string == "") ? p : (new_string + "," + p);
    }
    
    if (!found) 
        new_string = (new_string == "") ? perk_key : (new_string + "," + perk_key);
    
    self.temp_config.start_perks = new_string;
    is_now_on = !found;
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.selected))
    {
        it = self.menu_current.items[self.menu_current.selected];
        if (isDefined(it) && isDefined(it.item) && isDefined(it.perk_display_name))
            it.item setTextUnlimited(it.perk_display_name + ": " + (is_now_on ? "^2[ON]" : "^1[OFF]"));
    }
}

select_all_match_config_perks(select_state)
{
    if (!isDefined(self.temp_config)) self.temp_config = spawnStruct();
    
    if (select_state)
        self.temp_config.start_perks = "specialty_armorvest,specialty_fastreload,specialty_quickrevive,specialty_rof,specialty_longersprint,specialty_flakjacket,specialty_additionalprimaryweapon,specialty_deadshot,specialty_grenadepulldeath,specialty_scavenger,specialty_finalstand,specialty_nomotionsensor";
    else
        self.temp_config.start_perks = "";
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items))
    {
        status = select_state ? "^2[ON]" : "^1[OFF]";
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            it = self.menu_current.items[i];
            if (isDefined(it) && isDefined(it.perk_display_name) && isDefined(it.item))
                it.item setTextUnlimited(it.perk_display_name + ": " + status);
        }
    }
}

save_match_config_perks(config_name)
{
    self thread open_match_config_loadout_cat(config_name);
}

cycle_match_config_fov(config_name)
{
    t = self.temp_config;
    fovs = array(65, 75, 80, 90, 100, 110, 120);
    cur = isDefined(t.cfg_fov) ? t.cfg_fov : 65;
    idx = 0;
    for (i = 0; i < fovs.size; i++)
    {
        if (fovs[i] == cur) { idx = i; break; }
    }
    t.cfg_fov = fovs[(idx + 1) % fovs.size];
    self _mc_update_selected_item("FOV: ^5" + t.cfg_fov);
}

cycle_match_config_tpp_angle(config_name)
{
    t = self.temp_config;
    angs = array(0, 15, 30, 45, 90, 135, 180, -45, -90);
    cur = isDefined(t.cfg_tpp_angle) ? t.cfg_tpp_angle : 0;
    idx = 0;
    for (i = 0; i < angs.size; i++)
    {
        if (angs[i] == cur) { idx = i; break; }
    }
    t.cfg_tpp_angle = angs[(idx + 1) % angs.size];
    lbl = scripts\zm\lang\lang::tr1("mp_141", t.cfg_tpp_angle, self);
    self _mc_update_selected_item(lbl);
}

cycle_match_config_visionset(config_name)
{
    t = self.temp_config;
    vs_names = array("Zombie Blood", "Afterlife", "Turned", "Who's Who", "Audio Log", "Normal");
    idx = isDefined(t.cfg_visionset_idx) ? t.cfg_visionset_idx : 5;
    idx = (idx + 1) % vs_names.size;
    t.cfg_visionset_idx = idx;
    lbl = scripts\zm\lang\lang::tr1("fw_33", vs_names[idx], self);
    self _mc_update_selected_item(lbl);
}

// ============================================================
// CUSTOM MISSIONS BUILDER & MANAGER (CONFIG.GODS)
// ============================================================
_missions_apply_style(menu)
{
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

open_missions_hub_menu(config_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    if (isDefined(config_name))
        self.hd_editing_mission_cfg = config_name;
    else if (!isDefined(self.hd_editing_mission_cfg))
        self.hd_editing_mission_cfg = "";

    is_cfg = (self.hd_editing_mission_cfg != "");
    cfg_lbl = is_cfg ? (" [" + self.hd_editing_mission_cfg + "]") : "";
    missions = scripts\zm\sqllocal::load_custom_missions(self, self.hd_editing_mission_cfg);
    menu = create_menu(scripts\zm\lang\lang::tr2("mp_missions_title", cfg_lbl, missions.size, self), self);
    menu.parent_menu = is_cfg ? "match_config_editor" : "match_profiles";

    if (is_cfg)
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_import", self), ::open_missions_import_groups_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_create", self),     ::open_mission_editor_menu, -1);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_browse", self),     ::open_missions_groups_menu);
    if (!is_cfg)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_start", self),  ::open_missions_play_menu);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_stop", self),   scripts\zm\funciones\funciones_zombies::stop_custom_mission);
        if (isDefined(self.developer_unlocked) && self.developer_unlocked)
            add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_reset_dev", self), ::_reset_missions_dev_action);
    }
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::_back_from_missions_hub);

    self _missions_apply_style(menu);
}

_back_from_missions_hub()
{
    if (isDefined(self.hd_editing_mission_cfg) && self.hd_editing_mission_cfg != "")
        self thread open_match_config_editor(self.hd_editing_mission_cfg, true);
    else
        self thread open_match_profiles_menu();
}

_mission_exists_in_list(list, m)
{
    if (!isDefined(list) || !isDefined(m))
        return false;
    foreach (item in list)
    {
        if (isDefined(item) && item.group == m.group && item.stat_key == m.stat_key && item.target == m.target)
            return true;
    }
    return false;
}

open_missions_import_groups_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    global_missions = scripts\zm\sqllocal::load_custom_missions(self, "");
    menu = create_menu(scripts\zm\lang\lang::tr("mp_118", self), self);
    menu.parent_menu = "missions_hub";

    groups = [];
    foreach (m in global_missions)
    {
        if (!isDefined(m) || !isDefined(m.group)) continue;
        seen = false;
        foreach (g in groups)
        {
            if (g == m.group) { seen = true; break; }
        }
        if (!seen)
            groups[groups.size] = m.group;
    }

    if (groups.size == 0)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_119", self), ::open_missions_hub_menu);
    }
    else
    {
        foreach (g in groups)
        {
            cnt = 0;
            foreach (m in global_missions)
            {
                if (isDefined(m) && m.group == g) cnt++;
            }
            add_menu_item(menu, g + " ^7(" + cnt + ")", ::open_missions_import_by_group_menu, g);
        }
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_missions_hub_menu);
    self _missions_apply_style(menu);
}

open_missions_import_by_group_menu(group_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    global_missions = scripts\zm\sqllocal::load_custom_missions(self, "");
    cfg_missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);

    menu = create_menu(group_name, self);
    menu.parent_menu = "missions_hub";

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_135", self), ::_import_mission_group_to_cfg, group_name);

    for (i = 0; i < global_missions.size; i++)
    {
        m = global_missions[i];
        if (!isDefined(m) || m.group != group_name)
            continue;
        already = _mission_exists_in_list(cfg_missions, m);
        tag = already ? (scripts\zm\lang\lang::tr("mp_120", self)) : "";
        add_menu_item(menu, "^5+ ^7" + m.stat_lbl + " x" + m.target + " (^3+" + m.reward + "^7)" + tag, ::_import_single_mission_to_cfg, group_name, i);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_missions_import_groups_menu);
    self _missions_apply_style(menu);
}

_import_mission_group_to_cfg(group_name)
{
    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    if (cfg == "")
        return;

    global_missions = scripts\zm\sqllocal::load_custom_missions(self, "");
    cfg_missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);
    added = 0;

    foreach (m in global_missions)
    {
        if (!isDefined(m) || m.group != group_name)
            continue;
        if (!_mission_exists_in_list(cfg_missions, m))
        {
            cfg_missions[cfg_missions.size] = m;
            added++;
        }
    }

    if (added > 0)
    {
        scripts\zm\sqllocal::save_custom_missions(self, cfg_missions, cfg);
        if (isDefined(self.current_match_config_name) && self.current_match_config_name == cfg)
            self.hd_loaded_missions = cfg_missions;
        self iPrintLnBold(scripts\zm\lang\lang::tr2("mp_37", added, group_name, self));
    }
    else
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_38", self));
    }
    self thread open_missions_import_by_group_menu(group_name);
}

_import_single_mission_to_cfg(group_name, global_idx)
{
    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    if (cfg == "")
        return;

    global_missions = scripts\zm\sqllocal::load_custom_missions(self, "");
    if (global_idx < 0 || global_idx >= global_missions.size)
        return;
    m = global_missions[global_idx];
    cfg_missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);

    if (_mission_exists_in_list(cfg_missions, m))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_39", cfg, self));
    }
    else
    {
        cfg_missions[cfg_missions.size] = m;
        scripts\zm\sqllocal::save_custom_missions(self, cfg_missions, cfg);
        if (isDefined(self.current_match_config_name) && self.current_match_config_name == cfg)
            self.hd_loaded_missions = cfg_missions;
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mp_40", cfg, self));
    }
    self thread open_missions_import_by_group_menu(group_name);
}

_reset_missions_dev_action()
{
    self scripts\zm\funciones\funciones_zombies::reset_completed_missions();
    self thread open_missions_hub_menu(self.hd_editing_mission_cfg);
}

open_missions_groups_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);
    menu = create_menu(scripts\zm\lang\lang::tr("mp_121", self), self);
    menu.parent_menu = "missions_hub";

    groups = [];
    foreach (m in missions)
    {
        if (!isDefined(m) || !isDefined(m.group)) continue;
        seen = false;
        foreach (g in groups)
        {
            if (g == m.group) { seen = true; break; }
        }
        if (!seen)
            groups[groups.size] = m.group;
    }

    if (groups.size == 0)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_122", self), ::open_missions_hub_menu, cfg);
    }
    else
    {
        foreach (g in groups)
            add_menu_item(menu, g, ::open_missions_by_group_menu, g);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_missions_hub_menu, cfg);
    self _missions_apply_style(menu);
}

open_missions_by_group_menu(group_name)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);
    menu = create_menu(group_name, self);
    menu.parent_menu = "missions_groups";

    for (i = 0; i < missions.size; i++)
    {
        m = missions[i];
        if (isDefined(m) && m.group == group_name)
            add_menu_item(menu, m.stat_lbl + " x" + m.target + " (^3+" + m.reward + "^7)", ::open_mission_editor_menu, i);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_missions_groups_menu);
    self _missions_apply_style(menu);
}

open_missions_play_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);
    menu = create_menu(scripts\zm\lang\lang::tr("mp_123", self), self);
    menu.parent_menu = "missions_hub";

    if (missions.size == 0)
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_124", self), ::open_missions_hub_menu, cfg);
    }
    else
    {
        for (i = 0; i < missions.size; i++)
        {
            m = missions[i];
            if (isDefined(m))
            {
                done_tag = (self scripts\zm\funciones\funciones_zombies::is_custom_mission_completed(m))
                    ? (scripts\zm\lang\lang::tr("mp_125", self))
                    : (" ^3(+" + m.reward + ")");
                add_menu_item(menu, "[" + m.group + "] " + m.stat_lbl + " x" + m.target + done_tag, ::_launch_custom_mission_idx, i);
            }
        }
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_missions_hub_menu, cfg);
    self _missions_apply_style(menu);
}

_launch_custom_mission_idx(idx)
{
    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);
    if (idx >= 0 && idx < missions.size)
        self thread scripts\zm\funciones\funciones_zombies::start_custom_mission(missions[idx]);
}

open_main_missions_menu()
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    missions = isDefined(self.hd_loaded_missions) ? self.hd_loaded_missions : [];
    menu = create_menu(scripts\zm\lang\lang::tr("mp_126", self), self);
    menu.parent_menu = "main";

    for (i = 0; i < missions.size; i++)
    {
        m = missions[i];
        if (!isDefined(m)) continue;
        done_tag = (self scripts\zm\funciones\funciones_zombies::is_custom_mission_completed(m))
            ? (scripts\zm\lang\lang::tr("mp_125", self))
            : (" ^3(+" + m.reward + ")");
        add_menu_item(menu, "[" + m.group + "] " + m.stat_lbl + " x" + m.target + done_tag, ::_launch_main_mission_idx, i);
    }

    if (isDefined(self.developer_unlocked) && self.developer_unlocked)
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_127", self), ::_reset_main_missions_dev_action);

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_41", self), ::close_all_menus);
    self _missions_apply_style(menu);
}

_launch_main_mission_idx(idx)
{
    if (isDefined(self.hd_loaded_missions) && idx >= 0 && idx < self.hd_loaded_missions.size)
    {
        self thread scripts\zm\funciones\funciones_zombies::start_custom_mission(self.hd_loaded_missions[idx]);
        self thread open_main_missions_menu();
    }
}

_reset_main_missions_dev_action()
{
    self scripts\zm\funciones\funciones_zombies::reset_completed_missions();
    self thread open_main_missions_menu();
}

open_mission_editor_menu(edit_idx, keep_draft)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    if (!isDefined(keep_draft) || !keep_draft)
    {
        if (edit_idx >= 0)
        {
            cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
            missions = scripts\zm\sqllocal::load_custom_missions(self, cfg);
            if (edit_idx < missions.size)
            {
                src = missions[edit_idx];
                self.hd_mission_draft = spawnStruct();
                self.hd_mission_draft.group    = src.group;
                self.hd_mission_draft.stat_key = src.stat_key;
                self.hd_mission_draft.stat_lbl = src.stat_lbl;
                self.hd_mission_draft.target   = src.target;
                self.hd_mission_draft.reward   = src.reward;
            }
        }
        else
        {
            self.hd_mission_draft = spawnStruct();
            self.hd_mission_draft.group    = "Combate";
            self.hd_mission_draft.stat_key = "kills";
            self.hd_mission_draft.stat_lbl = "Kills";
            self.hd_mission_draft.target   = 25;
            self.hd_mission_draft.reward   = 2500;
        }
    }

    if (!isDefined(self.hd_mission_draft))
    {
        self.hd_mission_draft = spawnStruct();
        self.hd_mission_draft.group    = "Combate";
        self.hd_mission_draft.stat_key = "kills";
        self.hd_mission_draft.stat_lbl = "Kills";
        self.hd_mission_draft.target   = 25;
        self.hd_mission_draft.reward   = 2500;
    }

    d = self.hd_mission_draft;
    title = (edit_idx >= 0) ? (scripts\zm\lang\lang::tr("mp_128", self)) : (scripts\zm\lang\lang::tr("mp_129", self));
    menu = create_menu(title, self);
    menu.parent_menu = "missions_hub";

    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_mis_grp", d.group, self),    ::open_mission_group_picker_menu, edit_idx);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_mis_stat", d.stat_lbl, self), ::_open_mission_stat_direct, edit_idx);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_mis_tgt", d.target, self),    ::open_mission_amount_menu, edit_idx);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mp_mis_rew", d.reward, self),    ::open_mission_reward_menu, edit_idx);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_save", self),              ::_save_mission_draft_action, edit_idx);
    if (edit_idx >= 0)
        add_menu_item(menu, scripts\zm\lang\lang::tr("mp_mis_del", self),           ::_delete_mission_action, edit_idx);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self),                     ::open_missions_hub_menu);

    self _missions_apply_style(menu);
}

_open_mission_stat_direct(edit_idx)
{
    grp = isDefined(self.hd_mission_draft) ? self.hd_mission_draft.group : "General";
    if (grp == "General" || grp == "Combate" || grp == "Supervivencia" || grp == "Caja y PaP" || grp == "Powerups" || grp == "Perks" || grp == "Equipamiento" || grp == "Mapa Especifico")
        self thread open_mission_stat_list_menu(edit_idx, grp);
    else
        self thread open_mission_stat_cat_menu(edit_idx);
}

_save_mission_draft_action(edit_idx)
{
    if (!isDefined(self.hd_mission_draft))
        return;
    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    ok = scripts\zm\sqllocal::save_custom_mission_entry(self, self.hd_mission_draft, edit_idx, cfg);
    if (ok)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_41", self));
    }
    self thread open_missions_hub_menu(cfg);
}

_delete_mission_action(edit_idx)
{
    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    ok = scripts\zm\sqllocal::delete_custom_mission_entry(self, edit_idx, cfg);
    if (ok)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mp_42", self));
    }
    self thread open_missions_hub_menu(cfg);
}

open_mission_group_picker_menu(edit_idx)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("mp_130", self), self);
    menu.parent_menu = "missions_hub";

    presets = array("General", "Combate", "Supervivencia", "Caja y PaP", "Powerups", "Perks", "Equipamiento", "Mapa Especifico", "Personalizado");
    foreach (g in presets)
        add_menu_item(menu, g, ::_set_mission_draft_group, edit_idx, g);

    cfg = isDefined(self.hd_editing_mission_cfg) ? self.hd_editing_mission_cfg : "";
    custom_groups = scripts\zm\sqllocal::load_custom_mission_groups(self, cfg);
    foreach (cg in custom_groups)
        add_menu_item(menu, "^5" + cg, ::_set_mission_draft_group, edit_idx, cg);

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_131", self), ::_prompt_mission_custom_group, edit_idx);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_mission_editor_menu, edit_idx, true);
    self _missions_apply_style(menu);
}

_set_mission_draft_group(edit_idx, grp)
{
    if (isDefined(self.hd_mission_draft))
    {
        self.hd_mission_draft.group = grp;
        rand_stat = _get_random_stat_for_group(grp);
        if (isDefined(rand_stat))
        {
            self.hd_mission_draft.stat_key = rand_stat[0];
            self.hd_mission_draft.stat_lbl = rand_stat[1];
        }
    }
    self thread open_mission_editor_menu(edit_idx, true);
}

_get_random_stat_for_group(grp)
{
    keys = [];
    lbls = [];
    if (grp == "General")
    {
        keys = array("kills","downs","deaths","revives","suicides","score","weighted_rounds_played","time_played_total");
        lbls = array("Kills","Downs","Deaths","Revives","Suicides","Score","Weighted Rounds","Time Played");
    }
    else if (grp == "Combate")
    {
        keys = array("headshots","gibs","head_gibs","melee_kills","grenade_kills","total_shots","hits");
        lbls = array("Headshots","Total Gibs","Head Gibs","Melee Kills","Grenade Kills","Total Shots","Hits");
    }
    else if (grp == "Supervivencia")
    {
        keys = array("distance_traveled","doors_purchased","boards","wallbuy_weapons_purchased","ammo_purchased","upgraded_ammo_purchased","power_turnedon","buildables_built","drops");
        lbls = array("Distance Traveled","Doors Purchased","Boards Rebuilt","Wall Buy Weapons","Ammo Purchased","Upgraded Ammo","Power Turned On","Buildables Built","Drops");
    }
    else if (grp == "Caja y PaP")
    {
        keys = array("use_magicbox","grabbed_from_magicbox","use_pap","pap_weapon_grabbed","pap_weapon_not_grabbed");
        lbls = array("Box Used","Box Weapons Taken","PAP Used","PAP Weapons Taken","PAP Weapons Left");
    }
    else if (grp == "Powerups")
    {
        keys = array("nuke_pickedup","insta_kill_pickedup","full_ammo_pickedup","double_points_pickedup","carpenter_pickedup","fire_sale_pickedup","zombie_blood_pickedup");
        lbls = array("Nukes","Insta-Kills","Max Ammo","Double Points","Carpenters","Fire Sales","Zombie Blood");
    }
    else if (grp == "Perks")
    {
        keys = array("perks_drank","specialty_armorvest_drank","specialty_quickrevive_drank","specialty_rof_drank","specialty_fastreload_drank","specialty_flakjacket_drank","specialty_additionalprimaryweapon_drank","specialty_longersprint_drank","specialty_deadshot_drank","specialty_finalstand_drank","specialty_grenadepulldeath_drank","specialty_nomotionsensor_drank");
        lbls = array("Total Perks","Juggernog","Quick Revive","Double Tap","Speed Cola","PhD Flopper","Mule Kick","Stamin-Up","Deadshot","Tombstone/Who's Who","Electric Cherry","Vulture Aid");
    }
    else if (grp == "Equipamiento")
    {
        keys = array("claymores_planted","claymores_pickedup","ballistic_knives_pickedup");
        lbls = array("Claymores Planted","Claymores Picked Up","Ballistic Knives Picked Up");
    }
    else if (grp == "Mapa Especifico")
    {
        keys = array("zdogs_killed","zdog_rounds_finished","avogadro_defeated","screechers_killed","screecher_teleporters_used");
        lbls = array("Hell Hounds Killed","Hell Hound Rounds Won","Avogadros Defeated","Screechers Killed","Screecher Teleporters");
    }
    if (keys.size == 0)
        return undefined;
    idx = randomInt(keys.size);
    result = [];
    result[0] = keys[idx];
    result[1] = lbls[idx];
    return result;
}

_prompt_mission_custom_group(edit_idx)
{
    self notify("destroy_current_menu");
    wait 0.1;
    self iPrintLnBold(scripts\zm\lang\lang::tr("mp_43", self));
    self thread _watch_mission_group_chat(edit_idx);
}

_watch_mission_group_chat(edit_idx)
{
    self endon("disconnect");
    for (;;)
    {
        level waittill("say", message, player);
        if (player != self || !isDefined(message)) continue;
        msg = scripts\zm\sqllocal::trim_string(message);
        if (msg == "") continue;
        if (toLower(msg) != "!cancel" && toLower(msg) != "cancel" && isDefined(self.hd_mission_draft))
        {
            self.hd_mission_draft.group = msg;
            scripts\zm\sqllocal::save_custom_mission_group(self, msg);
        }
        self thread open_mission_editor_menu(edit_idx, true);
        return;
    }
}

open_mission_stat_cat_menu(edit_idx)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(scripts\zm\lang\lang::tr("mp_132", self), self);
    menu.parent_menu = "missions_hub";

    cats = array("General", "Combate", "Supervivencia", "Caja y PaP", "Powerups", "Perks", "Equipamiento", "Mapa Especifico");
    foreach (c in cats)
        add_menu_item(menu, c, ::open_mission_stat_list_menu, edit_idx, c);

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_mission_editor_menu, edit_idx, true);
    self _missions_apply_style(menu);
}

open_mission_stat_list_menu(edit_idx, cat)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    menu = create_menu(cat, self);
    menu.parent_menu = "missions_hub";

    keys = [];
    lbls = [];
    if (cat == "General")
    {
        keys = array("kills", "downs", "deaths", "revives", "suicides", "score", "weighted_rounds_played", "time_played_total");
        lbls = array("Kills", "Downs", "Deaths", "Revives", "Suicides", "Score", "Weighted Rounds", "Time Played");
    }
    else if (cat == "Combate")
    {
        keys = array("headshots", "gibs", "head_gibs", "melee_kills", "grenade_kills", "total_shots", "hits");
        lbls = array("Headshots", "Total Gibs", "Head Gibs", "Melee Kills", "Grenade Kills", "Total Shots", "Hits");
    }
    else if (cat == "Supervivencia")
    {
        keys = array("distance_traveled", "doors_purchased", "boards", "wallbuy_weapons_purchased", "ammo_purchased", "upgraded_ammo_purchased", "power_turnedon", "buildables_built", "drops");
        lbls = array("Distance Traveled", "Doors Purchased", "Boards Rebuilt", "Wall Buy Weapons", "Ammo Purchased", "Upgraded Ammo", "Power Turned On", "Buildables Built", "Drops");
    }
    else if (cat == "Caja y PaP")
    {
        keys = array("use_magicbox", "grabbed_from_magicbox", "use_pap", "pap_weapon_grabbed", "pap_weapon_not_grabbed");
        lbls = array("Box Used", "Box Weapons Taken", "PAP Used", "PAP Weapons Taken", "PAP Weapons Left");
    }
    else if (cat == "Powerups")
    {
        keys = array("nuke_pickedup", "insta_kill_pickedup", "full_ammo_pickedup", "double_points_pickedup", "carpenter_pickedup", "fire_sale_pickedup", "zombie_blood_pickedup");
        lbls = array("Nukes", "Insta-Kills", "Max Ammo", "Double Points", "Carpenters", "Fire Sales", "Zombie Blood");
    }
    else if (cat == "Equipamiento")
    {
        keys = array("claymores_planted", "claymores_pickedup", "ballistic_knives_pickedup");
        lbls = array("Claymores Planted", "Claymores Picked Up", "Ballistic Knives Picked Up");
    }
    else if (cat == "Mapa Especifico")
    {
        keys = array("zdogs_killed", "zdog_rounds_finished", "avogadro_defeated", "screechers_killed", "screecher_teleporters_used");
        lbls = array("Hell Hounds Killed", "Hell Hound Rounds Won", "Avogadros Defeated", "Screechers Killed", "Screecher Teleporters");
    }
    else
    {
        keys = array("perks_drank", "specialty_armorvest_drank", "specialty_quickrevive_drank", "specialty_rof_drank", "specialty_fastreload_drank", "specialty_flakjacket_drank", "specialty_additionalprimaryweapon_drank", "specialty_longersprint_drank", "specialty_deadshot_drank", "specialty_finalstand_drank", "specialty_grenadepulldeath_drank", "specialty_nomotionsensor_drank");
        lbls = array("Total Perks", "Juggernog", "Quick Revive", "Double Tap", "Speed Cola", "PhD Flopper", "Mule Kick", "Stamin-Up", "Deadshot", "Tombstone/Who's Who", "Electric Cherry", "Vulture Aid");
    }

    for (i = 0; i < keys.size; i++)
        add_menu_item(menu, lbls[i], ::_set_mission_draft_stat, edit_idx, keys[i], lbls[i]);

    add_menu_item(menu, scripts\zm\lang\lang::tr("mp_133", self), ::open_mission_stat_cat_menu, edit_idx);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_mission_editor_menu, edit_idx, true);
    self _missions_apply_style(menu);
}

_set_mission_draft_stat(edit_idx, stat_key, stat_lbl)
{
    if (isDefined(self.hd_mission_draft))
    {
        self.hd_mission_draft.stat_key = stat_key;
        self.hd_mission_draft.stat_lbl = stat_lbl;
    }
    self thread open_mission_editor_menu(edit_idx, true);
}

open_mission_amount_menu(edit_idx)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    tgt = isDefined(self.hd_mission_draft) ? self.hd_mission_draft.target : 25;
    menu = create_menu(scripts\zm\lang\lang::tr1("mp_161", tgt, self), self);
    menu.parent_menu = "missions_hub";

    deltas = array(1, 5, 10, 50, 100, 500, 1000, -1, -10, -50, -100);
    foreach (d in deltas)
    {
        lbl = (d > 0) ? ("+" + d) : ("" + d);
        add_menu_item(menu, lbl, ::_adj_mission_draft_amount, edit_idx, d);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_mission_editor_menu, edit_idx, true);
    self _missions_apply_style(menu);
}

_adj_mission_draft_amount(edit_idx, delta)
{
    if (isDefined(self.hd_mission_draft))
    {
        self.hd_mission_draft.target += delta;
        if (self.hd_mission_draft.target < 1)
            self.hd_mission_draft.target = 1;
    }
    self thread open_mission_amount_menu(edit_idx);
}

open_mission_reward_menu(edit_idx)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;

    rew = isDefined(self.hd_mission_draft) ? self.hd_mission_draft.reward : 2500;
    menu = create_menu(scripts\zm\lang\lang::tr1("mp_162", rew, self), self);
    menu.parent_menu = "missions_hub";

    deltas = array(500, 1000, 5000, 10000, 50000, 100000, -500, -1000, -5000, -10000);
    foreach (d in deltas)
    {
        lbl = (d > 0) ? ("+" + d) : ("" + d);
        add_menu_item(menu, lbl, ::_adj_mission_draft_reward, edit_idx, d);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_mission_editor_menu, edit_idx, true);
    self _missions_apply_style(menu);
}

_adj_mission_draft_reward(edit_idx, delta)
{
    if (isDefined(self.hd_mission_draft))
    {
        self.hd_mission_draft.reward += delta;
        if (self.hd_mission_draft.reward < 0)
            self.hd_mission_draft.reward = 0;
        if (self.hd_mission_draft.reward > 1000000)
            self.hd_mission_draft.reward = 1000000;
    }
    self thread open_mission_reward_menu(edit_idx);
}
