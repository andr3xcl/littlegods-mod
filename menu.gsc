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

init()
{
    scripts\zm\zm_stats_tracker::init_stats_tracker();
    level thread onPlayerConnect();
    
    
    level thread init_styles();
    level thread scripts\zm\style\style_transparecy::init();
    level thread scripts\zm\style\style_shaders_menu::init();
    
    
    level thread init_selector_styles();
    level thread scripts\zm\chat::init();
    
    
    
    
    
    level thread init_edge_animations();
    
    
    level thread init_font_positions();
    level thread init_font_animations();
    level thread init_menu_sounds();
    level thread init_legacy_mods_performance();
    
    
    level thread init_functions();
    
    scripts\zm\lang\lang::init();
    level thread init_strings();
    level thread init_function_registry();
    
    level.player_out_of_playable_area_monitor = 0;
}


init_styles()
{
    
    scripts\zm\style\style_menu::init();
}


init_selector_styles()
{
    
    scripts\zm\style\style_selector::init();
}


init_edge_animations()
{
    
    scripts\zm\style\style_edge_animation::init();
}


init_font_positions()
{
    
    scripts\zm\style\style_font_position::init();
}


init_font_animations()
{
    
    scripts\zm\style\style_font_animation::init();
}


init_menu_sounds()
{
    
    scripts\zm\playsound::init();
}


init_legacy_mods_performance()
{
    
    scripts\zm\legacy_mods_performance::init();
}


init_functions()
{
    
    scripts\zm\funciones\funciones_core::init();
}


save_position_with_name(name)
{
    self scripts\zm\funciones\funciones_player::save_position_with_name(name);
}


teleport_to_position(name)
{
    self scripts\zm\funciones\funciones_player::teleport_to_position(name);
}


delete_position(name)
{
    self scripts\zm\funciones\funciones_player::delete_position(name);
}


list_saved_positions()
{
    self scripts\zm\funciones\funciones_player::list_saved_positions();
}


onPlayerConnect()
{
    for (;;)
    {
        level waittill("connected", player);
        player thread onPlayerSpawned();
    }
}

onPlayerSpawned()
{
    self endon("disconnect");
    
    for (;;)
    {
        self waittill("spawned_player");
        flag_wait("initial_blackscreen_passed");
        
        if (!isDefined(level.player_init_status))
            level.player_init_status = [];
            
        player_guid = self getGuid();
        
        if (!isDefined(level.player_init_status[player_guid]))
        {
            self.match_config_prompted = undefined;
            self.profile_prompted = undefined;
            self.current_profile_name = undefined;
            
            self.menu_style_index = 5;
            self.selector_style_index = 14;
            self.edge_animation_style_index = 0;
            self.font_position_index = 0;
            self.font_animation_index = 0;
            self.transparency_index = 5;
            self.background_shader_index = -1;
            self.header_shader_index = -1;
            self.selection_shader_index = -1;
            self.menu_glow_enabled = false;
            
            self.dev_password = "admin";
            
            level.player_init_status[player_guid] = true;
        }
    
    
        if (!isDefined(self.menu_open))
        {
            self.menu_open = false;
            self.night_mode_enabled = false;
            self.night_mode_filter = 0;
            self.night_mode_darkness = 4.5; 
            self.fog_enabled = false; 
            self.healthbar_enabled = false; 
            self.healthbar_position = "left"; 
            self.healthbar_zombie_bar_enabled = false;

            
            self.godmode_enabled = false;

            
            self.developer_mode_unlocked = false;
            
            
            self thread watch_password_chat();

        
        if (!isDefined(level.topround_initialized))
        {
            level.topround_initialized = true;
            level thread TopRound();
        }

            
            self.langLEN = 0;
            
            
            self.menu_style_index = 5; 

            
            self.menu_position = 0; 

            
            self.selector_style_index = 14; 
            self.edge_animation_style_index = 0; 
            
            if (!isDefined(self.menu_glow_enabled))
                self.menu_glow_enabled = false;

            
            if (!isDefined(self.menu_style_index))
                self.menu_style_index = 5; 

            if (!isDefined(self.transparency_index))
                self.transparency_index = 5; 
            
            if (!isDefined(self.background_shader_index))
                self.background_shader_index = -1; 
                
            if (!isDefined(self.header_shader_index))
                self.header_shader_index = -1;
                
            if (!isDefined(self.selection_shader_index))
                self.selection_shader_index = -1;

           
            
            setdvar("g_ai", "1"); 
            self.Fr3ZzZoM = false;

            
            
            

            

            
            if(!isDefined(self.menu_select_button_index))
                self.menu_select_button_index = 0; 
            if(!isDefined(self.menu_down_button_index))
                self.menu_down_button_index = 0; 
            if(!isDefined(self.menu_up_button_index))
                self.menu_up_button_index = 0; 
            if(!isDefined(self.menu_cancel_button_index))
                self.menu_cancel_button_index = 1;

            if (!isDefined(self.dev_password))
                self.dev_password = "admin";

            self thread menu_listener();
            
            self iPrintLn(scripts\zm\lang\lang::tr("menu_welcome_hint", self));

            
            self thread scripts\zm\funciones\funciones_player::init_teleport_system();
        }

        
        
        self.healthbar_enabled = false;
        if (!isDefined(self.healthbar_position)) self.healthbar_position = "left";
        if (!isDefined(self.healthbar_width)) self.healthbar_width = 100;
        if (!isDefined(self.healthbar_height)) self.healthbar_height = 4;
        if (!isDefined(self.healthbar_shader)) self.healthbar_shader = false;
        if (!isDefined(self.healthbar_font_scale)) self.healthbar_font_scale = 1.2;

        
        if (self.godmode_enabled)
        {
            self notify("godmode_off");
            self disableInvulnerability();
            self.godmode_enabled = false;
        }

        
        
        
        
        
        if (isDefined(self.menu_style_index) && self.menu_style_index >= 0)
        {
            if (isDefined(level.apply_menu_style_func))
            {
                self thread [[level.apply_menu_style_func]](self.menu_style_index);
            }
        }

        if (isDefined(self.transparency_index) && isDefined(level.apply_transparency_func))
        {
            self thread [[level.apply_transparency_func]](self.transparency_index);
        }

        
        if (self.healthbar_enabled) 
        {
            
            if (!isDefined(self.health_bar))
            {
                if (self.healthbar_position == "left")
                    functions = 2;
                else if (self.healthbar_position == "top_left")
                    functions = 3;
                else
                    functions = 1; 
                self thread bar_funtion_and_toogle(functions);
            }
        }
    }
}

open_main_menu(is_returning)
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;
    
    
    
    if (!isDefined(self.language_defined))
    {
        scripts\zm\sqllocal::load_initial_identity(self);
        
        
        self.menu_style_index = 5;
        self.selector_style_index = 14;
        self.edge_animation_style_index = 0;
        self.font_position_index = 0;
        self.font_animation_index = 0;
        self.transparency_index = 5;
        self.background_shader_index = -1;
        self.header_shader_index = -1;
        self.selection_shader_index = -1;
        self.menu_glow_enabled = false;
        self.custom_menu_width = undefined;
        self.custom_menu_margin_x = undefined;
        self.custom_menu_margin_y = undefined;
        self.custom_menu_item_height = undefined;
        self.custom_menu_header_height = undefined;
    }
    
    
    
    if (!isDefined(self.language_defined) || !self.language_defined)
    {
         
         
         self thread open_language_selection_menu();
         return;
    }

    
    if (!isDefined(self.match_config_prompted) && (!isDefined(is_returning) || !is_returning))
    {
        self.match_config_prompted = true; 
        
        match_configs = scripts\zm\sqllocal::get_player_match_configs(self);
        if (match_configs.size > 0)
        {
            self thread open_startup_match_config_menu();
            return;
        }
    }

    
    if (!isDefined(self.profile_prompted) && (!isDefined(is_returning) || !is_returning))
    {
        self.profile_prompted = true; 
        
        profiles = scripts\zm\sqllocal::get_player_profiles(self);
        if (profiles.size > 0)
        {
            self thread open_startup_profile_menu();
            return;
        }
    }

    
    if (!isDefined(is_returning) || !is_returning)
    {
        scripts\zm\playsound::play_menu_open_sound(self);
    }

    if(!isDefined(self.font_animation_index))
        self.font_animation_index = 5;
    
    
    title = scripts\zm\lang\lang::tr("menu_title_mods", self);
    menu = create_menu(title, self);
    menu.is_main_menu = true; 
    
    
    borders_active = (self.edge_animation_style_index > 0);
    healthbar_active = self.healthbar_enabled;
    legacy_mods_active = are_legacy_mods_active();
    
    
    has_cfg_missions = (isDefined(self.current_match_config_name) && self.current_match_config_name != "" && isDefined(self.hd_loaded_missions) && self.hd_loaded_missions.size > 0);

    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_mods_littlegods", self), ::open_mods_littlegods_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_player", self), ::open_public_player_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_map", self), ::open_map_menu);
    if (has_cfg_missions)
        add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_missions", self), ::open_main_missions_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_developer", self), ::open_developer_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_credits", self), ::open_credits_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_account", self), ::open_account_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);
    
    if (isDefined(self.transparency_index))
    {
        menu = scripts\zm\style\style_transparecy::apply_transparency(menu, self.transparency_index);
    }
    
    menu = scripts\zm\style\style_shaders_menu::apply_menu_shaders(menu);
    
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

open_credits_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    
    title = scripts\zm\lang\lang::tr("credits_title", self);
    menu = create_menu(title, self);
    menu.parent_menu = "main"; 
    
    add_menu_item(menu, "^6━━━━━━━━━━━━━━━━━━━━━━", undefined);
    add_menu_item(menu, scripts\zm\lang\lang::tr("credits_dev_by", self), undefined);
    add_menu_item(menu, "^3LittleGods", undefined);
    add_menu_item(menu, "", undefined);
    add_menu_item(menu, "^2Discord:", undefined);
    add_menu_item(menu, "^5dsc.gg/littlegods", undefined);
    add_menu_item(menu, "^6━━━━━━━━━━━━━━━━━━━━━━", undefined);
    add_menu_item(menu, "", undefined);
    add_menu_item(menu, scripts\zm\lang\lang::tr("credits_thanks", self), undefined);
    add_menu_item(menu, "", undefined);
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


open_map_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    
    self notify("destroy_current_menu");
    wait 0.1;


    
    title = scripts\zm\lang\lang::tr("map_title", self);
    menu = create_menu(title, self);
    menu.parent_menu = "main"; 
    
    
    if (!isDefined(self.perk_unlimite_active))
        self.perk_unlimite_active = false;
    
    if (!isDefined(self.TPP))
        self.TPP = false;

    if (!isDefined(self.show_coords))
        self.show_coords = false;

    
    add_menu_item(menu, scripts\zm\lang\lang::tr("map_recent_matches", self), ::open_recent_matches_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("map_save_config", self), ::save_map_configuration);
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








init_strings()
{
    level.strings = [];
    
    level.strings["status_on_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_status_on");
    level.strings["status_off_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_status_off");
    level.strings["status_on_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_status_on");
    level.strings["status_off_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_status_off");
    
    level.strings["fog_on_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_fog_on");
    level.strings["fog_off_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_fog_off");
    level.strings["fog_on_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_fog_on");
    level.strings["fog_off_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_fog_off");
    
    level.strings["tpp_on_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_tpp_on");
    level.strings["tpp_off_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_tpp_off");
    level.strings["tpp_on_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_tpp_on");
    level.strings["tpp_off_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_tpp_off");
    
    level.strings["perk_on_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_perk_on");
    level.strings["perk_off_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_perk_off");
    level.strings["perk_on_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_perk_on");
    level.strings["perk_off_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_perk_off");
    
    level.strings["zname_on_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_zname_on");
    level.strings["zname_off_es"] = scripts\zm\lang\lang::tr_by_code("es", "str_zname_off");
    level.strings["zname_on_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_zname_on");
    level.strings["zname_off_en"] = scripts\zm\lang\lang::tr_by_code("en", "str_zname_off");
}





init_function_registry()
{
    level.func_registry = [];
    
    
    add_to_registry("godmode", "God Mode", "God Mode", scripts\zm\funciones\funciones_player::toggle_godmode);
    add_to_registry("ufo", "Modo UFO", "UFO Mode", scripts\zm\funciones\funciones_player::toggle_ufo_mode);
    add_to_registry("money", "Score", "Score", ::open_score_editor_menu);
    add_to_registry("speed", "Velocidad x2", "Speed x2", scripts\zm\funciones\funciones_player::toggle_speed);
    add_to_registry("jump", "Super Salto", "Super Jump", scripts\zm\funciones\funciones_player::toggle_super_jump);
    add_to_registry("unl_ammo", "Munición Infinita", "Unlimited Ammo", scripts\zm\funciones\funciones_player::toggle_unlimited_ammo);
    add_to_registry("insta_reload", "Insta-Reload", "Insta-Reload", scripts\zm\funciones\funciones_player::toggle_insta_reload);
    add_to_registry("drops", "Soltar Arma", "Drop Weapon", scripts\zm\funciones\funciones_player::drop_current_weapon);
    
    
    add_to_registry("wpn_rand", "Arma Aleatoria", "Random Weapon", ::give_random_weapon_menu);
    add_to_registry("wpn_upg", "Mejorar Arma", "Upgrade Weapon", ::upgrade_current_weapon_menu);
    
    
    add_to_registry("round", "Avanzar Ronda", "Advance Round", scripts\zm\funciones\funciones_zombies::advance_round);
    add_to_registry("round_back", "Retroceder Ronda", "Go Back Round", scripts\zm\funciones\funciones_zombies::go_back_round);
    add_to_registry("round_255", "Round 255", "Round 255", scripts\zm\funciones\funciones_zombies::set_round_255);
    add_to_registry("round_apply", "Aplicar Ronda", "Apply Round", scripts\zm\funciones\funciones_zombies::apply_round_change);
    add_to_registry("killall", "Matar Zombies", "Kill All Zombies", scripts\zm\funciones\funciones_zombies::kill_all_zombies);
    add_to_registry("z_freeze", "Congelar Zombies", "Zombie Freeze", scripts\zm\funciones\funciones_zombies::Fr3ZzZoM);
    add_to_registry("z_teleport", "Teletransportar Zombies", "Teleport Zombies", scripts\zm\funciones\funciones_zombies::toggle_teleport_zombies);
    add_to_registry("z_disable", "Desactivar Zombies", "Disable Zombies", scripts\zm\funciones\funciones_zombies::toggle_disable_zombies);
    add_to_registry("unl_perk", "Perks Infinitos", "Unlimited Perks", scripts\zm\funciones\funciones_player::toggle_perk_unlimite);
    add_to_registry("tpp", "Tercera Persona", "Third Person", scripts\zm\funciones\funciones_player::ThirdPerson);
    add_to_registry("photo", "Modo Foto", "Photo Mode", scripts\zm\funciones\funciones_core::toggle_photo_mode);
    
    
    add_to_registry("ammo", "Munición Máxima", "Max Ammo", scripts\zm\funciones\funciones_world::spawn_max_ammo);
    add_to_registry("powerups", "Todos los Powerups", "All Powerups", scripts\zm\funciones\funciones_world::spawn_all_powerups);
    add_to_registry("powerup_rand", "Powerup Aleatorio", "Random Powerup", scripts\zm\funciones\funciones_world::spawn_random_powerup);
    
    
    add_to_registry("box_inc", "Aumentar Precio Caja", "Increase Box Price", scripts\zm\funciones\funciones_world::increase_box_price);
    add_to_registry("box_dec", "Disminuir Precio Caja", "Decrease Box Price", scripts\zm\funciones\funciones_world::decrease_box_price);
    add_to_registry("box_950", "Caja: 950", "Box: 950", scripts\zm\funciones\funciones_world::set_box_price_950);
    add_to_registry("box_500", "Caja: 500", "Box: 500", scripts\zm\funciones\funciones_world::set_box_price_500);
    add_to_registry("box_0", "Caja: Gratis", "Box: Free", scripts\zm\funciones\funciones_world::set_box_price_0);
    
    
    add_to_registry("give_weapon", "Dar Arma", "Give Weapon", ::give_specific_weapon_menu);
    
    
    add_to_registry("p_insta", "Insta-Kill", "Insta-Kill", scripts\zm\funciones\funciones_world::spawn_insta_kill);
    add_to_registry("p_carp", "Carpintero", "Carpenter", scripts\zm\funciones\funciones_world::spawn_carpenter);
    add_to_registry("p_double", "Doble Puntos", "Double Points", scripts\zm\funciones\funciones_world::spawn_double_points);
    add_to_registry("p_fire", "Fire Sale", "Fire Sale", scripts\zm\funciones\funciones_world::spawn_fire_sale);
    add_to_registry("p_nuke", "Bomba Nuclear", "Nuke", scripts\zm\funciones\funciones_world::spawn_nuke);
    add_to_registry("p_blood", "Sangre Zombie", "Zombie Blood", scripts\zm\funciones\funciones_world::spawn_zombie_blood);
    
    
    add_to_registry("clone", "Clonar Jugador", "Clone Player", scripts\zm\funciones\funciones_player::clone_player);
    add_to_registry("gore", "Modo Gore", "Gore Mode", scripts\zm\funciones\funciones_player::toggle_gore_mode);
    add_to_registry("doors", "Abrir Puertas", "Open Doors", scripts\zm\funciones\funciones_world::open_all_doors);
    add_to_registry("kami", "Kamikaze", "Kamikaze", scripts\zm\funciones\funciones_player::do_kamikaze);
    add_to_registry("forge", "Modo Forge", "Forge Mode", scripts\zm\funciones\funciones_player::toggle_forge_mode);
    add_to_registry("jetpack", "Jetpack", "Jetpack", scripts\zm\funciones\funciones_player::toggle_jetpack);
    
    
    add_to_registry("perk_jug", "Juggernog", "Juggernog", ::give_perk_jugger_menu);
    add_to_registry("perk_speed", "Speed Cola", "Speed Cola", ::give_perk_speed_menu);
    add_to_registry("perk_dt", "Double Tap", "Double Tap", ::give_perk_doubletap_menu);
    add_to_registry("perk_rev", "Quick Revive", "Quick Revive", ::give_perk_revive_menu);
    add_to_registry("perk_stamin", "Stamin-Up", "Stamin-Up", ::give_perk_staminup_menu);
    add_to_registry("perk_mule", "Mule Kick", "Mule Kick", ::give_perk_mule_menu);
    add_to_registry("perk_cherry", "Electric Cherry", "Electric Cherry", ::give_perk_cherry_menu);
    add_to_registry("perk_dead", "Deadshot", "Deadshot", ::give_perk_deadshot_menu);
    add_to_registry("perk_phd", "PhD Flopper", "PhD Flopper", ::give_perk_phd_menu);
    add_to_registry("perk_vultra", "Vulture Aid", "Vulture Aid", ::give_perk_vulture_menu);
    add_to_registry("perk_tomb", "Tombstone", "Tombstone", ::give_perk_tombstone_menu);
    add_to_registry("perk_who", "Who's Who", "Who's Who", ::give_perk_whoswho_menu);
    add_to_registry("perk_all", "Todos los Perks", "All Perks", ::give_all_perks_menu);
    
    
    add_to_registry("staff_fire", "Bastón Fuego", "Fire Staff", ::give_staff_fire);
    add_to_registry("staff_ice", "Bastón Hielo", "Ice Staff", ::give_staff_ice);
    add_to_registry("staff_wind", "Bastón Viento", "Wind Staff", ::give_staff_wind);
    add_to_registry("staff_lite", "Bastón Rayo", "Lightning Staff", ::give_staff_lightning);
    add_to_registry("staff_upg", "Mejorar Bastón", "Upgrade Staff", ::upgrade_current_staff);
}

add_to_registry(key, name_es, name_en, func)
{
    struct = spawnStruct();
    struct.name_es = scripts\zm\lang\lang::tr_by_code("es", "reg_" + key);
    struct.name_en = scripts\zm\lang\lang::tr_by_code("en", "reg_" + key);
    struct.lang_key = "reg_" + key;
    struct.func = func;
    level.func_registry[key] = struct;
}

// ============================================================
// COMPATIBILITY WRAPPERS (for external scripts\zm\menu:: calls)
// ============================================================
close_all_menus()
{
    self scripts\zm\menu\menu_move::close_all_menus();
}

monitor_sv_cheats_activation()
{
    self scripts\zm\menu\menu_actions::monitor_sv_cheats_activation();
}

