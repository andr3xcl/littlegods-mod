#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm\_hud_util;
#include maps\mp\zombies\_zm_utility;
#include scripts\zm\sqllocal;
#include scripts\zm\map_location;

/**
 * LittleGods Clean Health Bar
 * Rebuilt from scratch for stability and TOP-CENTER positioning.
 */
init()
{
    level thread on_player_connect();
    maps\mp\zombies\_zm_spawner::register_zombie_damage_callback(::hb_zombie_damage_cb);
    maps\mp\zombies\_zm_spawner::register_zombie_death_event_callback(::hb_zombie_death_cb);
    
    // Apply immediately to players already in the match
    foreach(player in level.players)
    {
        if(isDefined(player) && isPlayer(player))
            player thread start_clean_health_bar();
    }
}

on_player_connect()
{
    for(;;)
    {
        level waittill("connected", player);
        player thread start_clean_health_bar();
    }
}

start_clean_health_bar()
{
    self endon("disconnect");
    self notify("stop_health_bar");
    self endon("stop_health_bar");
    flag_wait("initial_blackscreen_passed");
    
    // Enable healthbar for ALL players by default (no command required)
    if (!isDefined(self.healthbar_enabled))
        self.healthbar_enabled = true;
    if (!isDefined(self.healthbar_zombie_bar_enabled))
        self.healthbar_zombie_bar_enabled = false;
    
    // 1. NUCLEAR CLEANUP: Explicitly destroy all possible HUD variable names
    // Legacy Health Bars
    if(isDefined(self.hb_bar)) self.hb_bar destroyelem();
    if(isDefined(self.hb_zombie_bar)) self.hb_zombie_bar destroyelem();
    if(isDefined(self.health_bar)) self.health_bar destroyelem();
    if(isDefined(self.zombie_health_bar)) self.zombie_health_bar destroyelem();
    if(isDefined(self.hud_zombie_health)) self.hud_zombie_health destroyelem();
    
    // Legacy Shield Bars
    if(isDefined(self.shield_bar)) self.shield_bar destroyelem();
    if(isDefined(self.shield_icon)) self.shield_icon destroy();
    if(isDefined(self.riotshield_bar)) self.riotshield_bar destroyelem();
    
    // Texts and Labels
    if(isDefined(self.hb_text_top)) self.hb_text_top destroy();
    if(isDefined(self.hb_text_bottom)) self.hb_text_bottom destroy();
    if(isDefined(self.hb_zombie_text)) self.hb_zombie_text destroy();
    if(isDefined(self.health_info_top)) self.health_info_top destroy();
    if(isDefined(self.health_info_bottom)) self.health_info_bottom destroy();
    if(isDefined(self.hud_zombie_name_label)) self.hud_zombie_name_label destroy();
    if(isDefined(self.hud_zombie_health_current_label)) self.hud_zombie_health_current_label destroy();
    if(isDefined(self.hud_zombie_health_max_label)) self.hud_zombie_health_max_label destroy();

    // Damage Feedbacks (Hitmarkers)
    if(isDefined(self.hud_damagefeedback)) self.hud_damagefeedback destroy();
    if(isDefined(self.hud_damagefeedback_red)) self.hud_damagefeedback_red destroy();
    
    // Backgrounds and Frames
    if(isDefined(self.barframe)) self.barframe destroy();
    if(isDefined(self.background)) self.background destroy();
    if(isDefined(self.bg)) self.bg destroy();

    // 1.5 Setup dynamic layout variables
    pos = "left";
    if (isDefined(self.healthbar_position))
        pos = self.healthbar_position;

    // Default: LEFT (Bottom-Left of screen)
    alignX = "left";
    alignY = "bottom";
    horzAlign = "left";
    vertAlign = "bottom";
    
    bar_x = 20;
    bar_y = -123;
    
    top_text_x = 20;
    top_text_y = -128; // Attached directly above player bar (bar_y=-123, font~5px above)
    
    z_bar_x = 20;
    z_bar_y = -118; // Directly attached underneath player bar
    
    bottom_text_x = 20;
    bottom_text_y = -104; // Clean spacing below zombie bar to prevent collapse
    
    if (pos == "right")
    {
        alignX = "right";
        alignY = "bottom";
        horzAlign = "right";
        vertAlign = "bottom";
        
        bar_x = -20;
        bar_y = -123;
        
        top_text_x = -20;
        top_text_y = -128; // Attached directly above player bar
        
        z_bar_x = -20;
        z_bar_y = -118; // Directly attached underneath player bar
        
        bottom_text_x = -20;
        bottom_text_y = -104; // Clean spacing below zombie bar to prevent collapse
    }
    else if (pos == "top")
    {
        alignX = "center";
        alignY = "top";
        horzAlign = "center";
        vertAlign = "top";
        
        top_text_x = 0;
        top_text_y = 16;
        
        bar_x = 0;
        bar_y = 32;
        
        z_bar_x = 0;
        z_bar_y = 38;
        
        bottom_text_x = 0;
        bottom_text_y = 46;
    }
    else if (pos == "top_left")
    {
        alignX = "left";
        alignY = "top";
        horzAlign = "left";
        vertAlign = "top";
        
        top_text_x = 20;
        top_text_y = 16;
        
        bar_x = 20;
        bar_y = 32;
        
        z_bar_x = 20;
        z_bar_y = 38;
        
        bottom_text_x = 20;
        bottom_text_y = 46;
    }

    bar_width = 100;
    if (isDefined(self.healthbar_width))
        bar_width = self.healthbar_width;

    bar_height = 4;
    if (isDefined(self.healthbar_height))
        bar_height = self.healthbar_height;

    font_scale = 1.2;
    if (isDefined(self.healthbar_font_scale))
        font_scale = self.healthbar_font_scale;

    shader_alpha = 0;

    // 2. Create Player Progress Bar
    self.hb_bar = self createprimaryprogressbar();
    self.hb_bar.width = bar_width;
    self.hb_bar.height = bar_height;
    
    self.hb_bar.alignX = alignX;
    self.hb_bar.alignY = alignY;
    self.hb_bar.horzAlign = horzAlign;
    self.hb_bar.vertAlign = vertAlign;
    self.hb_bar.x = bar_x;
    self.hb_bar.y = bar_y;
    
    self.hb_bar.bar.alignX = alignX;
    self.hb_bar.bar.alignY = alignY;
    self.hb_bar.bar.horzAlign = horzAlign;
    self.hb_bar.bar.vertAlign = vertAlign;
    self.hb_bar.bar.x = bar_x;
    self.hb_bar.bar.y = bar_y;
    
    if(isDefined(self.hb_bar.barframe))
        self.hb_bar.barframe.alpha = 0;
    
    if(isDefined(self.hb_bar.bg))
        self.hb_bar.bg.alpha = 0;

    if(isDefined(self.hb_bar.background))
        self.hb_bar.background.alpha = 0;
    
    // 2b. Create Zombie Progress Bar (attached directly under player's health bar)
    self.hb_zombie_bar = self createprimaryprogressbar();
    self.hb_zombie_bar.width = bar_width;
    self.hb_zombie_bar.height = bar_height;
    
    self.hb_zombie_bar.alignX = alignX;
    self.hb_zombie_bar.alignY = alignY;
    self.hb_zombie_bar.horzAlign = horzAlign;
    self.hb_zombie_bar.vertAlign = vertAlign;
    self.hb_zombie_bar.x = z_bar_x;
    self.hb_zombie_bar.y = z_bar_y;
    
    self.hb_zombie_bar.bar.alignX = alignX;
    self.hb_zombie_bar.bar.alignY = alignY;
    self.hb_zombie_bar.bar.horzAlign = horzAlign;
    self.hb_zombie_bar.bar.vertAlign = vertAlign;
    self.hb_zombie_bar.bar.x = z_bar_x;
    self.hb_zombie_bar.bar.y = z_bar_y;
    
    if(isDefined(self.hb_zombie_bar.barframe))
        self.hb_zombie_bar.barframe.alpha = 0;
    
    if(isDefined(self.hb_zombie_bar.bg))
        self.hb_zombie_bar.bg.alpha = 0;

    if(isDefined(self.hb_zombie_bar.background))
        self.hb_zombie_bar.background.alpha = 0;
    
    // 3. Create Top Text (Name | Location)
    self.hb_text_top = self createfontstring("Objective", font_scale);
    self.hb_text_top.alignX = alignX;
    self.hb_text_top.alignY = alignY;
    self.hb_text_top.horzAlign = horzAlign;
    self.hb_text_top.vertAlign = vertAlign;
    self.hb_text_top.x = top_text_x;
    self.hb_text_top.y = top_text_y;
    
    // 4. Create Bottom Text (Zombies | Bank | HP / Zombie HP)
    self.hb_text_bottom = self createfontstring("Objective", font_scale);
    self.hb_text_bottom.alignX = alignX;
    self.hb_text_bottom.alignY = alignY;
    self.hb_text_bottom.horzAlign = horzAlign;
    self.hb_text_bottom.vertAlign = vertAlign;
    self.hb_text_bottom.x = bottom_text_x;
    self.hb_text_bottom.y = bottom_text_y;
    
    // Global HUD settings
    self.hb_bar.hidewheninmenu = false;
    self.hb_zombie_bar.hidewheninmenu = false;
    self.hb_text_top.hidewheninmenu = false;
    self.hb_text_bottom.hidewheninmenu = false;
    if(isDefined(self.hb_bar.bar)) self.hb_bar.bar.hidewheninmenu = false;
    if(isDefined(self.hb_bar.bg)) self.hb_bar.bg.hidewheninmenu = false;
    if(isDefined(self.hb_zombie_bar.bar)) self.hb_zombie_bar.bar.hidewheninmenu = false;
    if(isDefined(self.hb_zombie_bar.bg)) self.hb_zombie_bar.bg.hidewheninmenu = false;
    self.hb_zombie_bar.hidewheninscope = true;
    
    // Ensure the bar container backgrounds are invisible
    self.hb_bar.alpha = 0;
    self.hb_zombie_bar.alpha = 0;

    // Start zombie HUD hidden
    self.hb_zombie_bar.bar.alpha = 0;

    self.prev_health_phase = -1;
    self.prev_zombie_active = false;

    while(true)
    {
        // Safety check for Afterlife (Mob of the Dead)
        if (isdefined(self.e_afterlife_corpse))
        {
            self.hb_bar.bar.alpha = 0;
            self.hb_zombie_bar.bar.alpha = 0;
            self.hb_text_top.alpha = 0;
            self.hb_text_bottom.alpha = 0;
            wait 0.1;
            continue;
        }
        
        // Hide everything if the health bar is disabled from menu
        if (!isDefined(self.healthbar_enabled) || !self.healthbar_enabled)
        {
            self.hb_bar.bar.alpha = 0;
            self.hb_zombie_bar.bar.alpha = 0;
            self.hb_text_top.alpha = 0;
            self.hb_text_bottom.alpha = 0;
            wait 0.2;
            continue;
        }

        // Hide everything if custom HUD is toggled off (.hud command)
        if (isDefined(self.custom_hud_hidden) && self.custom_hud_hidden)
        {
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.bar)) self.hb_bar.bar.alpha = 0;
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.barframe)) self.hb_bar.barframe.alpha = 0;
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.bg)) self.hb_bar.bg.alpha = 0;
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.background)) self.hb_bar.background.alpha = 0;

            if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bar)) self.hb_zombie_bar.bar.alpha = 0;
            if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.barframe)) self.hb_zombie_bar.barframe.alpha = 0;
            if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bg)) self.hb_zombie_bar.bg.alpha = 0;
            if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.background)) self.hb_zombie_bar.background.alpha = 0;

            if (isDefined(self.hb_text_top)) self.hb_text_top.alpha = 0;
            if (isDefined(self.hb_text_bottom)) self.hb_text_bottom.alpha = 0;
            wait 0.2;
            continue;
        }

        self.hb_bar.bar.alpha = 1;
        self.hb_text_top.alpha = 1;
        self.hb_text_bottom.alpha = 1;

        // --- Data Collection ---
        display_health = (isDefined(self.health) && isAlive(self)) ? self.health : 0;
        if(self maps\mp\zombies\_zm_laststand::player_is_in_laststand()) display_health = 0;
        
        zombie_count = 0;
        if(isDefined(get_round_enemy_array()))
            zombie_count = get_round_enemy_array().size + level.zombie_total;
            
        bank_balance = get_bank_balance(self);
        current_zone = self get_current_zone();
        zone_display = get_clean_zone_name(current_zone);
        
        // --- Update Progress Bar ---
        percent = display_health / self.maxhealth;
        if(percent > 1) percent = 1;
        if(percent < 0) percent = 0;
        
        self.hb_bar updatebar(percent);
        
        // Color Logic
        hp_color = (0, 1, 0.5); // Green-ish
        if(display_health <= 30) hp_color = (1, 0, 0); // Red
        else if(display_health <= 70) hp_color = (1, 1, 0); // Yellow
        
        self.hb_bar.bar.color = hp_color;
        
        // --- Zombie Bar & Alternating Text Logic ---
        zombie_active = false;
        if (is_true(self.healthbar_zombie_bar_enabled))
        {
            if (isDefined(self.targetZombie) && isAlive(self.targetZombie))
            {
                if (isDefined(self.last_zombie_hit_time) && (GetTime() - self.last_zombie_hit_time) < 4000)
                {
                    zombie_active = true;
                }
            }
        }
        
        health_phase = 0;
        if (zombie_active)
        {
            z_health = self.targetZombie.health;
            if (z_health < 0) z_health = 0;
            z_max_health = self.targetZombie.maxhealth;
            
            z_percent = z_health / z_max_health;
            if (z_percent > 1) z_percent = 1;
            if (z_percent < 0) z_percent = 0;
            
            self.hb_zombie_bar updatebar(z_percent);
            self.hb_zombie_bar.bar.color = (1, 0.2, 0.2); // Red bar for target zombie
            if (!isDefined(self.custom_hud_hidden) || !self.custom_hud_hidden)
                self.hb_zombie_bar.bar.alpha = 1;
            else
                self.hb_zombie_bar.bar.alpha = 0;
            
            // Degradado verde → amarillo → rojo segun % de vida del zombie
            z_color = "^2"; // verde (salud alta)
            if (z_percent < 0.33)
                z_color = "^1"; // rojo (salud critica)
            else if (z_percent < 0.66)
                z_color = "^3"; // amarillo (salud media)
            
            // Zombies = blanco | current health = degradado | max health = siempre verde
            bottom_str = "^7Zombies " + zombie_count + " ^7| " + z_color + z_health + " ^7/ ^2" + z_max_health;
        }
        else
        {
            self.hb_zombie_bar.bar.alpha = 0;
            self.hb_zombie_bar updatebar(0);
            // Modo normal / barra zombie desactivada: info de zombies, banco y salud del jugador (SIN salud de zombies en texto)
            bottom_str = "^7Zombies ^1" + zombie_count + " ^7| ^3$^8" + bank_balance + " ^7| ^2" + display_health;
        }
        
        // --- Update Texts with Smooth Fade for Alternating Health ---
        top_str = self.name + " ^7| ^8" + zone_display;
        self.hb_text_top setTextUnlimited(top_str);
        
        if (self.prev_health_phase != health_phase || self.prev_zombie_active != zombie_active)
        {
            self.prev_health_phase = health_phase;
            self.prev_zombie_active = zombie_active;

            self.hb_text_bottom fadeOverTime(0.15);
            self.hb_text_bottom.alpha = 0.2;
            wait 0.15;

            self.hb_text_bottom setTextUnlimited(bottom_str);
            if (!isDefined(self.custom_hud_hidden) || !self.custom_hud_hidden)
            {
                self.hb_text_bottom fadeOverTime(0.15);
                self.hb_text_bottom.alpha = 1;
            }
            else
            {
                self.hb_text_bottom.alpha = 0;
            }
        }
        else
        {
            self.hb_text_bottom setTextUnlimited(bottom_str);
        }
        
        wait 0.2;
    }
}

/**
 * Helper to get zone name without relying on complex external scripts
 */
get_clean_zone_name(zone_id)
{
    if(!isDefined(zone_id) || zone_id == "") return "Unknown Area";
    
    // Try to get a friendly name from map_location if available
    name = scripts\zm\map_location::get_zone_display_name(zone_id);
    if(isDefined(name) && name != "") return name;
    
    return zone_id;
}

/**
 * Compatibility Wrappers for external scripts (online_manager.gsc, etc.)
 */
fetch_healthbar_config()
{
    self thread start_clean_health_bar();
}

restore_healthbar()
{
    self thread start_clean_health_bar();
}

bar_funtion_and_toogle(dummy)
{
    self thread start_clean_health_bar();
}

/**
 * Control directo de visibilidad para el comando .hud (instantáneo)
 */
set_healthbar_visibility(visible)
{
    if (!visible)
    {
        if (isDefined(self.hb_bar) && isDefined(self.hb_bar.bar)) self.hb_bar.bar.alpha = 0;
        if (isDefined(self.hb_bar) && isDefined(self.hb_bar.barframe)) self.hb_bar.barframe.alpha = 0;
        if (isDefined(self.hb_bar) && isDefined(self.hb_bar.bg)) self.hb_bar.bg.alpha = 0;
        if (isDefined(self.hb_bar) && isDefined(self.hb_bar.background)) self.hb_bar.background.alpha = 0;

        if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bar)) self.hb_zombie_bar.bar.alpha = 0;
        if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.barframe)) self.hb_zombie_bar.barframe.alpha = 0;
        if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bg)) self.hb_zombie_bar.bg.alpha = 0;
        if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.background)) self.hb_zombie_bar.background.alpha = 0;

        if (isDefined(self.hb_text_top)) self.hb_text_top.alpha = 0;
        if (isDefined(self.hb_text_bottom)) self.hb_text_bottom.alpha = 0;
    }
    else
    {
        if (isDefined(self.healthbar_enabled) && self.healthbar_enabled && !isDefined(self.e_afterlife_corpse))
        {
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.bar)) self.hb_bar.bar.alpha = 1;
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.barframe)) self.hb_bar.barframe.alpha = 0;
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.bg)) self.hb_bar.bg.alpha = 0;
            if (isDefined(self.hb_bar) && isDefined(self.hb_bar.background)) self.hb_bar.background.alpha = 0;

            if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.barframe)) self.hb_zombie_bar.barframe.alpha = 0;
            if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bg)) self.hb_zombie_bar.bg.alpha = 0;
            if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.background)) self.hb_zombie_bar.background.alpha = 0;

            if (isDefined(self.hb_text_top)) self.hb_text_top.alpha = 1;
            if (isDefined(self.hb_text_bottom)) self.hb_text_bottom.alpha = 1;

            if (is_true(self.healthbar_zombie_bar_enabled) && isDefined(self.targetZombie) && isAlive(self.targetZombie) && isDefined(self.last_zombie_hit_time) && (GetTime() - self.last_zombie_hit_time) < 4000)
            {
                if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bar))
                    self.hb_zombie_bar.bar.alpha = 1;
            }
            else
            {
                if (isDefined(self.hb_zombie_bar) && isDefined(self.hb_zombie_bar.bar))
                    self.hb_zombie_bar.bar.alpha = 0;
            }
        }
    }
}

/**
 * Compatibility for chat.gsc missions
 */
get_obj_stat_label(stat)
{
    switch(stat)
    {
        case "kills": return "Kills";
        case "headshots": return "Headshots";
        case "revives": return "Revives";
        case "downs": return "Downs";
        case "distance": return "Distance";
        case "time": return "Time";
        case "rounds": return "Rounds";
        default: return stat;
    }
}

hb_zombie_damage_cb(mod, hit_location, hit_origin, player, amount, weapon, direction_vec, tagName, modelName, partName, dFlags, inflictor, chargeLevel)
{
    if (isDefined(player) && isPlayer(player))
    {
        player.targetZombie = self;
        player.last_zombie_hit_time = GetTime();
    }
    return false;
}

hb_zombie_death_cb(attacker)
{
    if (isDefined(attacker) && isPlayer(attacker))
    {
        attacker.targetZombie = self;
        attacker.last_zombie_hit_time = GetTime();
    }
}
