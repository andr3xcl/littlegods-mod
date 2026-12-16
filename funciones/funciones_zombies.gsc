#include maps\mp\gametypes_zm\_hud_util;
#include maps\mp\zombies\_zm_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm_hud_util;
#include maps\mp\zombies_zm;
#include maps\mp\zombies_zm_utility;
#include maps\mp\zombies_zm_weapons;
#include maps\mp\zombies\_zm_weapons;
#include maps\mp\zombies_zm_stats;
#include maps\mp\gametypes_zm_hud_message;
#include maps\mp\zombies_zm_powerups;
#include maps\mp\zombies_zm_perks;
#include maps\mp\zombies_zm_audio;
#include maps\mp\zombies_zm_score;
#include maps\mp\gametypes_globallogic_spawn;
#include maps\mp\gametypes_spectating;
#include maps\mp_tacticalinsertion;
#include maps\mp_challenges;
#include maps\mp\gametypes_globallogic;
#include maps\mp\gametypes_globallogic_ui;
#include maps\mp\_utility;
#include maps\mp\gametypes_persistence;
#include maps\mp\zombies\_zm;
#include maps\mp\zombies\_zm_powerups;
#include maps\mp\gametypes_zm\spawnlogic;
#include maps\mp\gametypes_zm\_hostmigration;



advance_round()
{
    
    if(isDefined(self.is_changing_round))
    {
        wait 0.1;
        return;
    }
    
    self.is_changing_round = true;
    
    
    if(!self.godmode_enabled)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fz_need_godmode", self));
        self playsound("menu_error");
        
        wait 0.2;
        self.is_changing_round = undefined;
        return;
    }
    
    
    if(!isDefined(self.target_round))
        self.target_round = level.round_number;
    
    
    if(self.target_round >= 255)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fz_43", self));
        self playsound("menu_error");
        
        wait 0.2;
        self.is_changing_round = undefined;
        return;
    }
        
    
    self.target_round++;
    
    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_1", self.target_round, self));
    
    
    self update_round_menu_text();
    
    wait 0.2;
    self.is_changing_round = undefined;
}


go_back_round()
{
    
    if(isDefined(self.is_changing_round))
    {
        wait 0.1;
        return;
    }
    
    self.is_changing_round = true;
    
    
    if(!self.godmode_enabled)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fz_need_godmode", self));
        self playsound("menu_error");
        
        wait 0.2;
        self.is_changing_round = undefined;
        return;
    }
    
    
    if(!isDefined(self.target_round))
        self.target_round = level.round_number;
    
    
    if(self.target_round <= 1)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fz_44", self));
        self playsound("menu_error");
        
        wait 0.2;
        self.is_changing_round = undefined;
        return;
    }
    
    
    self.target_round--;
    
    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_1", self.target_round, self));
    
    
    self update_round_menu_text();
    
    wait 0.2;
    self.is_changing_round = undefined;
}


set_round_255()
{
    
    if(isDefined(self.is_changing_round))
    {
        wait 0.1;
        return;
    }
    
    self.is_changing_round = true;
    
    
    if(!self.godmode_enabled)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fz_need_godmode", self));
        self playsound("menu_error");
        
        wait 0.2;
        self.is_changing_round = undefined;
        return;
    }
    
    
    self.target_round = 255;
    
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_2", self));
    
    
    self update_round_menu_text();
    
    wait 0.2;
    self.is_changing_round = undefined;
}


update_round_menu_text()
{
    if(isDefined(self.menu_current))
    {
        for(i = 0; i < self.menu_current.items.size; i++)
        {
            if(self.menu_current.items[i].func == ::apply_round_change)
            {
                
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fz_35", self.target_round, self));
                    
                break;
            }
        }
    }
}


apply_round_change()
{
    
    if(isDefined(self.is_applying_round))
    {
        wait 0.1;
        return;
    }
    
    self.is_applying_round = true;
    
    
    if(!self.godmode_enabled)
    {
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fz_need_godmode", self));
        self playsound("menu_error");
        
        wait 0.2;
        self.is_applying_round = undefined;
        return;
    }
    
    
    if(!isDefined(self.target_round))
    {
        self.target_round = level.round_number;
        
        
        self update_round_menu_text();
        
        wait 0.2;
        self.is_applying_round = undefined;
        return;
    }
    
    
    if(self.target_round == level.round_number)
    {
        
        self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_3", self.target_round, self));
            
        wait 0.2;
        self.is_applying_round = undefined;
        return;
    }
    
    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_4", self.target_round, self));
        
    
    self thread zombiekill();
    level.round_number = self.target_round - 1; 
    
    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_5", self.target_round, self));
    
    
    self playsound("zmb_round_change");
    
    
    self thread show_round_change_message(self.target_round);
    
    wait 0.5;
    self.is_applying_round = undefined;
}


zombiekill()
{
    self endon("end_game");
    zombs = getaiarray("axis");
    

    if(isDefined(zombs))
    {
        for(i = 0; i < zombs.size; i++)
        {
            zombs[i] dodamage(zombs[i].health * 5000, (0, 0, 0), self);
            wait 0.05;
        }

        if(isDefined(self.dopnuke))
            self dopnuke();
    }
}
dopnuke()
{
    self endon( "end_game" );

    foreach ( player in level.players )
    {
        level thread nuke_powerup( self, player.team );
        player powerup_vo( "nuke" );
        zombies = getaiarray( level.zombie_team );
        player.zombie_nuked = arraysort( zombies, self.origin );
        player notify( "nuke_triggered" );
    }
}

show_round_change_message(round_number)
{
    
    round_text = newClientHudElem(self);
    round_text.alignX = "center";
    round_text.alignY = "middle";
    round_text.horzAlign = "center";
    round_text.vertAlign = "middle";
    round_text.x = 0;
    round_text.y = -50;
    round_text.fontScale = 3.0;
    round_text.color = (1, 0.7, 0);
    round_text.alpha = 0;
    round_text.sort = 1001;
    round_text setTextUnlimited("^3RONDA " + round_number);
    
    
    round_text fadeOverTime(0.5);
    round_text.alpha = 1;
    wait 1.5;
    
    
    round_text fadeOverTime(0.5);
    round_text.alpha = 0;
    wait 0.5;
    
    
    round_text destroy();
} 






toggle_zombie_freeze()
{
    
    if(isDefined(self.is_toggling_freeze))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_freeze = true;

    
    if(!isDefined(self.zombies_frozen))
        self.zombies_frozen = false;

    self.zombies_frozen = !self.zombies_frozen;

    zombies = getAIArray("axis");

    if(self.zombies_frozen)
    {
        
        foreach(zombie in zombies)
        {
            if(isDefined(zombie) && isAlive(zombie))
            {
                zombie setVelocity((0, 0, 0)); 
                zombie.ignoreall = true; 
            }
        }

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_6", self));

        
        if (isDefined(self.menu_current))
        {
            for (i = 0; i < self.menu_current.items.size; i++)
            {
                if (self.menu_current.items[i].func == ::toggle_zombie_freeze)
                {
                    status = self.zombies_frozen ? "ON" : "OFF";
                    self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fz_36", status, self));
                }
            }
        }
    }
    else
    {
        
        foreach(zombie in zombies)
        {
            if(isDefined(zombie) && isAlive(zombie))
            {
                zombie.ignoreall = false; 
            }
        }

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_7", self));

        
        if (isDefined(self.menu_current))
        {
            for (i = 0; i < self.menu_current.items.size; i++)
            {
                if (self.menu_current.items[i].func == ::toggle_zombie_freeze)
                {
                    status = self.zombies_frozen ? "ON" : "OFF";
                    self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fz_36", status, self));
                }
            }
        }
    }


    self.is_toggling_freeze = undefined;
}


kill_all_zombies()
{
    
    if(isDefined(self.is_toggling_kill))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_kill = true;

    zombies = getAIArray("axis");
    killed_count = 0;

    foreach(zombie in zombies)
    {
        if(isDefined(zombie) && isAlive(zombie))
        {
            zombie doDamage(zombie.health + 999, zombie.origin);
            killed_count++;
        }
    }

    
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_8", killed_count, self));

    self.is_toggling_kill = undefined;
}






Fr3ZzZoM()
{
    self endon("disconnect");
    level endon("end_game");
    
    if(isDefined(self.is_toggling_freeze))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_freeze = true;

    if(self.Fr3ZzZoM == false)
    {
        self iPrintlnBold("Freeze Zombies [^2ON^7]");
        setdvar("g_ai", "0");
        self.Fr3ZzZoM = true;
    }
    else
    {
        self iPrintlnBold("Freeze Zombies [^1OFF^7]");
        setdvar("g_ai", "1");
        self.Fr3ZzZoM = false;
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::Fr3ZzZoM)
            {
                status = self.Fr3ZzZoM ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fz_36", status, self));
            }
        }
    }

    self.is_toggling_freeze = undefined;
}



toggle_teleport_zombies()
{
    
    if(isDefined(self.is_toggling_teleport))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_teleport = true;

    if(!isDefined(self.teleport_zombies_enabled) || self.teleport_zombies_enabled == false)
    {
        
        if(isDefined(self.forge_enabled) && self.forge_enabled)
        {
            self.forge_enabled = false;
            self notify("stop_forge_mode");

            self iPrintLnBold(scripts\zm\lang\lang::tr("fz_9", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == scripts\zm\funciones\funciones_player::toggle_forge_mode)
                    {
                        self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("fp_62", self));
                        break;
                    }
                }
            }
        }

        
        if(isDefined(self.aimbot_enabled) && self.aimbot_enabled)
        {
            self.aimbot_enabled = false;
            self notify("stop_aimbot");

            self iPrintLnBold(scripts\zm\lang\lang::tr("fz_10", self));
        }

        self.teleport_zombies_enabled = true;
        self iPrintlnBold("Teleport Zombies To Crosshairs [^2ON^7]");
        self thread teleport_zombies_monitor();
    }
    else
    {
        self.teleport_zombies_enabled = false;
        self iPrintlnBold("Teleport Zombies To Crosshairs [^1OFF^7]");
        self notify("teleport_zombies_off");
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_teleport_zombies)
            {
                status = self.teleport_zombies_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fz_37", status, self));
            }
        }
    }

    self.is_toggling_teleport = undefined;
}

teleport_zombies_monitor()
{
    self endon("disconnect");
    self endon("teleport_zombies_off");

    for(;;)
    {
        self waittill("weapon_fired");

        zombs = getAiSpeciesArray("axis", "all");
        eye = self getEye();
        vec = anglesToForward(self getPlayerAngles());
        end = (vec[0] * 100000000, vec[1] * 100000000, vec[2] * 100000000);
        teleport_loc = bulletTrace(eye, end, 0, self)["position"];

        for(i = 0; i < zombs.size; i++)
        {
            zombs[i] forceTeleport(teleport_loc);
            if(isDefined(zombs[i].reset_attack_spot))
            {
                zombs[i] maps\mp\zombies\_zm_spawner::reset_attack_spot();
            }
        }
        wait 0.05;
    }
}


toggle_disable_zombies()
{
    
    if(isDefined(self.is_toggling_disable))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_disable = true;

    if(!isDefined(self.disable_zombies_enabled) || self.disable_zombies_enabled == false)
    {
        self.disable_zombies_enabled = true;
        self thread disable_zombies_monitor();
        self iPrintlnBold("Disable Zombies [^2ON^7]");
    }
    else
    {
        self.disable_zombies_enabled = false;
        self iPrintlnBold("Disable Zombies [^1OFF^7]");
        level notify("enable_zombies");
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_disable_zombies)
            {
                status = self.disable_zombies_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fz_38", status, self));
            }
        }
    }

    self.is_toggling_disable = undefined;
}

disable_zombies_monitor()
{
    level endon("enable_zombies");

    while(isDefined(self.disable_zombies_enabled) && self.disable_zombies_enabled)
    {
        zombs = getAiArray("axis");
        level.zombie_total = 0;

        if(isDefined(zombs))
        {
            for(i = 0; i < zombs.size; i++)
            {
                zombs[i] doDamage(zombs[i].health * 5000, (0, 0, 0), self);
                wait 0.05;
            }
        }

        wait 0.1;
    }
}

// ============================================================
// HELPER: Get aimed living zombie via cone + sight check
// ============================================================
_get_aimed_zombie()
{
    zombies = getAIArray("axis");
    if (!isDefined(zombies) || zombies.size == 0)
        return undefined;

    eye = self getEye();
    fwd = anglesToForward(self getPlayerAngles());
    best_zombie = undefined;
    best_score = 0.88; // ~28 degree cone tolerance

    for (i = 0; i < zombies.size; i++)
    {
        z = zombies[i];
        if (!isDefined(z) || !isAlive(z))
            continue;

        target_pos = z getTagOrigin("j_spine4");
        if (!isDefined(target_pos))
            target_pos = z.origin + (0, 0, 40);

        dir = vectorNormalize(target_pos - eye);
        dot = vectorDot(fwd, dir);

        if (dot > best_score && sightTracePassed(eye, target_pos, false, self))
        {
            best_score = dot;
            best_zombie = z;
        }
    }

    return best_zombie;
}

// ============================================================
// ZOMBIE SPEED SLIDER — Normal -> Sprint -> Super Sprint -> Walk
// ============================================================
cycle_zombie_speed()
{
    self endon("disconnect");

    if (!isDefined(self.zombie_speed_index))
        self.zombie_speed_index = 0; // default = run (Normal)

    cycles = [];
    cycles[0] = "run";
    cycles[1] = "sprint";
    cycles[2] = "super_sprint";
    cycles[3] = "walk";

    labels    = [];
    labels[0] = "Normal";
    labels[1] = "Sprint";
    labels[2] = "Super Sprint";
    labels[3] = "Caminar";

    labels_en    = [];
    labels_en[0] = "Normal";
    labels_en[1] = "Sprint";
    labels_en[2] = "Super Sprint";
    labels_en[3] = "Walk";

    self.zombie_speed_index = (self.zombie_speed_index + 1) % cycles.size;
    cycle = cycles[self.zombie_speed_index];
    lbl = scripts\zm\lang\lang::tr("zspeed_" + self.zombie_speed_index, self);

    level.zombie_move_speed = cycle;
    level.hd_zombie_speed_override = cycle;

    zombies = getaiarray("axis");
    for (i = 0; i < zombies.size; i++)
    {
        if (isDefined(zombies[i]) && isAlive(zombies[i]))
        {
            zombies[i] maps\mp\zombies\_zm_utility::set_zombie_run_cycle(cycle);
            zombies[i].hd_speed_applied = cycle;
        }
    }

    if (!isDefined(level.hd_zombie_speed_watcher))
    {
        level.hd_zombie_speed_watcher = true;
        level thread _zombie_speed_watch();
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_11", lbl, self));

    lbl_menu = scripts\zm\lang\lang::tr1("fz_39", lbl, self);
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_zombie_speed, lbl_menu);
}

_zombie_speed_watch()
{
    level endon("end_game");
    for (;;)
    {
        if (isDefined(level.hd_zombie_speed_override))
        {
            zombies = getaiarray("axis");
            for (i = 0; i < zombies.size; i++)
            {
                if (isDefined(zombies[i]) && isAlive(zombies[i]) && (!isDefined(zombies[i].hd_speed_applied) || zombies[i].hd_speed_applied != level.hd_zombie_speed_override))
                {
                    zombies[i] maps\mp\zombies\_zm_utility::set_zombie_run_cycle(level.hd_zombie_speed_override);
                    zombies[i].hd_speed_applied = level.hd_zombie_speed_override;
                }
            }
        }
        wait 1.0;
    }
}

// ============================================================
// ZOMBIE AI LIMIT — 24 -> 32 -> 48 -> 64 -> 12 -> 6
// ============================================================
cycle_zombie_ai_limit()
{
    self endon("disconnect");

    if (!isDefined(self.zombie_ai_limit_index))
        self.zombie_ai_limit_index = 0;

    limits = [];
    limits[0] = 24;
    limits[1] = 32;
    limits[2] = 48;
    limits[3] = 64;
    limits[4] = 12;
    limits[5] = 6;

    self.zombie_ai_limit_index = (self.zombie_ai_limit_index + 1) % limits.size;
    val = limits[self.zombie_ai_limit_index];

    level.zombie_ai_limit = val;
    if (isDefined(level.zombie_actor_limit))
        level.zombie_actor_limit = val + 8;

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_12", val, self));

    lbl_menu = scripts\zm\lang\lang::tr1("fz_40", val, self);
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_zombie_ai_limit, lbl_menu);
}

// ============================================================
// ZOMBIE SPAWN DELAY — 2.0s -> 1.0s -> 0.5s -> 0.1s -> 5.0s -> 10.0s
// ============================================================
cycle_zombie_spawn_delay()
{
    self endon("disconnect");

    if (!isDefined(self.zombie_spawn_delay_index))
        self.zombie_spawn_delay_index = 0;

    delays = [];
    delays[0] = 2.0;
    delays[1] = 1.0;
    delays[2] = 0.5;
    delays[3] = 0.1;
    delays[4] = 5.0;
    delays[5] = 10.0;

    self.zombie_spawn_delay_index = (self.zombie_spawn_delay_index + 1) % delays.size;
    val = delays[self.zombie_spawn_delay_index];

    if (isDefined(level.zombie_vars))
        level.zombie_vars["zombie_spawn_delay"] = val;

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_13", val, self));

    lbl_menu = scripts\zm\lang\lang::tr1("fz_41", val, self);
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_zombie_spawn_delay, lbl_menu);
}

// ============================================================
// FREEZE / DAMAGE / HEAL / MARK INDIVIDUAL ZOMBIE
// ============================================================
freeze_aimed_zombie()
{
    self endon("disconnect");

    if (!isDefined(self.frozen_zombie_list))
        self.frozen_zombie_list = [];

    target = self _get_aimed_zombie();
    if (!isDefined(target))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_14", self));
        return;
    }

    if (isDefined(target.hd_frozen) && target.hd_frozen)
    {
        target notify("hd_thaw");
        target.hd_frozen = false;
        target.ignoreall = false;
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_15", self));
        return;
    }

    target.hd_frozen = true;
    target.ignoreall = true;
    target setGoalPos(target.origin);
    target thread _hold_zombie_frozen();
    self.frozen_zombie_list[self.frozen_zombie_list.size] = target;

    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_16", self));
}

_hold_zombie_frozen()
{
    self endon("death");
    self endon("hd_thaw");
    pos = self.origin;
    for (;;)
    {
        self.ignoreall = true;
        self setGoalPos(pos);
        self setOrigin(pos);
        wait 0.05;
    }
}

thaw_all_frozen_zombies()
{
    self endon("disconnect");

    if (!isDefined(self.frozen_zombie_list) || self.frozen_zombie_list.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_17", self));
        return;
    }

    count = 0;
    for (i = 0; i < self.frozen_zombie_list.size; i++)
    {
        z = self.frozen_zombie_list[i];
        if (isDefined(z) && isAlive(z) && isDefined(z.hd_frozen) && z.hd_frozen)
        {
            z notify("hd_thaw");
            z.hd_frozen = false;
            z.ignoreall = false;
            count++;
        }
    }
    self.frozen_zombie_list = [];

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_18", count, self));
}

damage_aimed_zombie()
{
    self endon("disconnect");
    target = self _get_aimed_zombie();
    if (!isDefined(target))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_14", self));
        return;
    }

    dmg = int(target.health / 2);
    if (dmg < 150) dmg = 150;
    target doDamage(dmg, target.origin, self, self, "MOD_RIFLE_BULLET");
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_19", dmg, self));
}

// ============================================================
// MARK / INSPECT AIMED ZOMBIE
// ============================================================
mark_aimed_zombie()
{
    self endon("disconnect");

    target = self _get_aimed_zombie();
    if (!isDefined(target))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_14", self));
        return;
    }

    self notify("zombie_unmarked");
    self.marked_zombie = target;

    if (!isDefined(self.marked_zombie_hud))
    {
        self.marked_zombie_hud = self createFontString("default", 1.3);
        self.marked_zombie_hud setPoint("TOP", "TOP", 0, 35);
        self.marked_zombie_hud.alpha = 1;
        self.marked_zombie_hud.color = (1, 0.3, 0.3);
        self.marked_zombie_hud.sort = 10;
        self.marked_zombie_hud.hideWhenInMenu = false;
    }

    self thread _marked_zombie_tick();

    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_20", self));
}

_marked_zombie_tick()
{
    self endon("disconnect");
    self endon("zombie_unmarked");

    for (;;)
    {
        if (!isDefined(self.marked_zombie) || !isAlive(self.marked_zombie))
        {
            if (isDefined(self.marked_zombie_hud)) self.marked_zombie_hud setTextUnlimited("");
            self.marked_zombie = undefined;
            return;
        }
        hp = self.marked_zombie.health;
        maxhp = self.marked_zombie.maxhealth;
        if (!isDefined(maxhp) || maxhp < hp) maxhp = hp;
        dist_m = int(distance(self.origin, self.marked_zombie.origin) / 40);
        label = scripts\zm\lang\lang::tr3("fz_42", hp, maxhp, dist_m, self);
        self.marked_zombie_hud setTextUnlimited(label);
        wait 0.1;
    }
}

clear_marked_zombie()
{
    self endon("disconnect");
    self notify("zombie_unmarked");
    self.marked_zombie = undefined;
    if (isDefined(self.marked_zombie_hud)) self.marked_zombie_hud setTextUnlimited("");
    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_21", self));
}

heal_aimed_zombie()
{
    self endon("disconnect");
    target = self _get_aimed_zombie();
    if (!isDefined(target))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_14", self));
        return;
    }
    maxhp = isDefined(target.maxhealth) ? target.maxhealth : (isDefined(level.zombie_health) ? level.zombie_health : 150);
    if (maxhp < target.health) maxhp = target.health + 500;
    target.health = maxhp;
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_22", maxhp, self));
}

// ============================================================
// CHALLENGES (TIMED COMBAT REWARDS)
// ============================================================
start_kill_challenge(goal_kills, time_sec, reward_pts)
{
    if (isDefined(self.hd_challenge_active) && self.hd_challenge_active)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_23", self));
        return;
    }
    self thread _challenge_runner(goal_kills, time_sec, reward_pts);
}

_challenge_runner(goal_kills, time_sec, reward_pts)
{
    self endon("disconnect");
    self endon("hd_stop_challenge");
    level endon("end_game");

    self.hd_challenge_active = true;
    start_kills = isDefined(self.kills) ? self.kills : 0;

    hud = newClientHudElem(self);
    hud.horzAlign = "center";
    hud.vertAlign = "top";
    hud.alignX = "center";
    hud.alignY = "top";
    hud.x = 0;
    hud.y = 32;
    hud.fontScale = 1.4;
    hud.color = (1, 0.85, 0.2);
    self.hd_challenge_hud = hud;

    rem = time_sec;
    while (rem > 0 && isAlive(self))
    {
        cur_kills = (isDefined(self.kills) ? self.kills : 0) - start_kills;
        if (cur_kills >= goal_kills)
        {
            self.score += reward_pts;
            self playsound("zmb_cha_ching");
            self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_24", reward_pts, self));
            self _cleanup_challenge_hud();
            return;
        }

        hud setText(scripts\zm\lang\lang::tr3("fz_challenge_hud", cur_kills, goal_kills, rem, self));

        wait 1.0;
        rem--;
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_25", self));
    self _cleanup_challenge_hud();
}

_cleanup_challenge_hud()
{
    self.hd_challenge_active = false;
    if (isDefined(self.hd_challenge_hud))
    {
        self.hd_challenge_hud destroy();
        self.hd_challenge_hud = undefined;
    }
}

stop_challenge()
{
    self notify("hd_stop_challenge");
    self _cleanup_challenge_hud();
    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_26", self));
}

// ============================================================
// DOGS CONTROL (SPAWN / CANCEL)
// ============================================================
spawn_hellhound_action()
{
    if (!isDefined(level.dog_spawners) || level.dog_spawners.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_27", self));
        return;
    }

    sp = level.dog_spawners[randomInt(level.dog_spawners.size)];
    fwd = anglesToForward(self getPlayerAngles());
    spawn_pos = self.origin + (fwd[0] * 180, fwd[1] * 180, 10);
    old_org = sp.origin;
    sp.origin = spawn_pos;
    dog = sp spawnActor();
    sp.origin = old_org;

    if (isDefined(dog))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_28", self));
    }
}

cancel_dogs_action()
{
    zombies = getAIArray("axis");
    killed = 0;
    if (isDefined(zombies))
    {
        foreach (z in zombies)
        {
            if (!isDefined(z) || !isAlive(z))
                continue;
            if ((isDefined(z.animname) && z.animname == "zombie_dog") || (isDefined(z.classname) && isSubStr(z.classname, "dog")))
            {
                z doDamage(z.health + 999, z.origin);
                killed++;
            }
        }
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fz_29", killed, self));
}

// ============================================================
// CUSTOM STAT MISSIONS RUNNER (IN-GAME)
// ============================================================
_mission_uid(mission)
{
    grp = isDefined(mission.group) ? mission.group : "General";
    key = isDefined(mission.stat_key) ? mission.stat_key : "kills";
    tgt = isDefined(mission.target) ? mission.target : 1;
    rew = isDefined(mission.reward) ? mission.reward : 0;
    return grp + "|" + key + "|" + tgt + "|" + rew;
}

is_custom_mission_completed(mission)
{
    if (!isDefined(mission) || !isDefined(self.hd_completed_missions))
        return false;
    uid = _mission_uid(mission);
    return (isDefined(self.hd_completed_missions[uid]) && self.hd_completed_missions[uid]);
}

reset_completed_missions()
{
    if (!isDefined(self.developer_unlocked) || !self.developer_unlocked)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_30", self));
        return;
    }
    self.hd_completed_missions = [];
    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_31", self));
}

start_custom_mission(mission)
{
    if (!isDefined(mission) || !isDefined(mission.stat_key))
        return;

    if (self is_custom_mission_completed(mission))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fz_32", self));
        return;
    }

    self notify("hd_stop_custom_mission");
    wait 0.05;
    self thread _custom_mission_runner(mission);
}

_custom_mission_runner(mission)
{
    self endon("disconnect");
    self endon("hd_stop_custom_mission");
    level endon("end_game");

    self.hd_custom_mission_active = true;
    start_val = self scripts\zm\stats_local::get_player_stat(self, mission.stat_key);
    if (!isDefined(start_val))
        start_val = 0;

    if (isDefined(self.hd_mission_hud))
    {
        self.hd_mission_hud destroy();
        self.hd_mission_hud = undefined;
    }

    hud = newClientHudElem(self);
    hud.horzAlign = "center";
    hud.vertAlign = "top";
    hud.alignX = "center";
    hud.alignY = "top";
    hud.x = 0;
    hud.y = 52;
    hud.fontScale = 1.35;
    hud.color = (0.35, 0.9, 1.0);
    self.hd_mission_hud = hud;

    grp = isDefined(mission.group) ? mission.group : "General";
    lbl = isDefined(mission.stat_lbl) ? mission.stat_lbl : mission.stat_key;
    tgt = isDefined(mission.target) && mission.target > 0 ? mission.target : 1;
    rew = isDefined(mission.reward) ? mission.reward : 0;

    for (;;)
    {
        cur_val = self scripts\zm\stats_local::get_player_stat(self, mission.stat_key);
        if (!isDefined(cur_val))
            cur_val = 0;

        progress = cur_val - start_val;
        if (progress < 0)
            progress = 0;

        if (progress >= tgt)
        {
            if (!isDefined(self.hd_completed_missions))
                self.hd_completed_missions = [];
            self.hd_completed_missions[_mission_uid(mission)] = true;

            if (rew > 0)
                self scripts\zm\funciones\funciones_player::_add_score_clamped(rew);
            self playsound("zmb_cha_ching");
            self iPrintLnBold(scripts\zm\lang\lang::tr2("fz_33", grp, rew, self));

            self.hd_custom_mission_active = false;
            if (isDefined(self.hd_mission_hud))
            {
                self.hd_mission_hud destroy();
                self.hd_mission_hud = undefined;
            }
            return;
        }

        hud setText(scripts\zm\lang\lang::tr("fz_mission_prefix", self) + " [" + grp + "]: " + lbl + " " + progress + "/" + tgt + " (+" + rew + ")");

        wait 0.5;
    }
}

stop_custom_mission()
{
    self notify("hd_stop_custom_mission");
    self.hd_custom_mission_active = false;
    if (isDefined(self.hd_mission_hud))
    {
        self.hd_mission_hud destroy();
        self.hd_mission_hud = undefined;
    }
    self iPrintLnBold(scripts\zm\lang\lang::tr("fz_34", self));
}
