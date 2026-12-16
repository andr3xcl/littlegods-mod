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

init()
{
    level thread onPlayerConnect();
}


onPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);
        player thread onPlayerSpawned();
    }
}


onPlayerSpawned()
{
    self endon("disconnect");
    
    for(;;)
    {
        self waittill("spawned_player");


        if(!isDefined(self.godmode_enabled))
        {
            self.godmode_enabled = false;
        }

        
        self thread scripts\zm\menu::monitor_sv_cheats_activation();

    }
}




vectorLerp(start, end, frac)
{
    return ((start[0] + (end[0] - start[0]) * frac),
            (start[1] + (end[1] - start[1]) * frac),
            (start[2] + (end[2] - start[2]) * frac));
}




toggle_photo_mode()
{
    self endon("disconnect");
    
    if (isDefined(self.is_toggling_photo_mode))
    {
        wait 0.1;
        return;
    }
    
    self.is_toggling_photo_mode = true;
    
    if (!isDefined(self.is_photo_mode))
        self.is_photo_mode = false;
        
    self.is_photo_mode = !self.is_photo_mode;
    
    
    self playLocalSound("uin_alert_closewindow");
    
    if (self.is_photo_mode)
    {
        
        self setClientUIVisibilityFlag("hud_visible", 0);
        
        self setClientDvar("cg_drawGun", 0);
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fc_1", self));
    }
    else
    {
        
        self setClientUIVisibilityFlag("hud_visible", 1);
        
        self setClientDvar("cg_drawGun", 1);
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fc_2", self));
    }
    
    wait 0.2;
    self.is_toggling_photo_mode = undefined;
}


toggle_coords()
{
    self endon("disconnect");
    
    if (isDefined(self.is_toggling_coords))
    {
        wait 0.1;
        return;
    }
    
    self.is_toggling_coords = true;
    
    if (!isDefined(self.show_coords))
        self.show_coords = false;
        
    self.show_coords = !self.show_coords;
    
    self playLocalSound("uin_alert_closewindow");
    
    if (self.show_coords)
    {
        self thread monitor_coords();
        self iPrintlnBold(scripts\zm\lang\lang::tr("fc_3", self));
    }
    else
    {
        self notify("stop_monitor_coords");
        self destroy_coords_hud();
        self iPrintlnBold(scripts\zm\lang\lang::tr("fc_4", self));
    }
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (isDefined(self.menu_current.items[i].func) && self.menu_current.items[i].func == scripts\zm\funciones\funciones_core::toggle_coords)
            {
                status = self.show_coords ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fc_7", status, self));
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_toggling_coords = undefined;
}


monitor_coords()
{
    self endon("disconnect");
    self endon("stop_monitor_coords");
    
    self destroy_coords_hud();
    self create_coords_hud();
    
    for (;;)
    {
        origin = self.origin;
        self.coords_hud_x setValue(int(origin[0]));
        self.coords_hud_y setValue(int(origin[1]));
        self.coords_hud_z setValue(int(origin[2]));
        wait 0.05;
    }
}


create_coords_hud()
{
    self.coords_hud_x = self createFontString("default", 1.2);
    self.coords_hud_x setPoint("BOTTOM", "BOTTOM", -60, -20);
    self.coords_hud_x.label = &"X: ";
    self.coords_hud_x.alpha = 1;
    self.coords_hud_x.color = (1, 1, 1);
    self.coords_hud_x.sort = 1;
    self.coords_hud_x.hideWhenInMenu = true;

    self.coords_hud_y = self createFontString("default", 1.2);
    self.coords_hud_y setPoint("BOTTOM", "BOTTOM", 0, -20);
    self.coords_hud_y.label = &"Y: ";
    self.coords_hud_y.alpha = 1;
    self.coords_hud_y.color = (1, 1, 1);
    self.coords_hud_y.sort = 1;
    self.coords_hud_y.hideWhenInMenu = true;

    self.coords_hud_z = self createFontString("default", 1.2);
    self.coords_hud_z setPoint("BOTTOM", "BOTTOM", 60, -20);
    self.coords_hud_z.label = &"Z: ";
    self.coords_hud_z.alpha = 1;
    self.coords_hud_z.color = (1, 1, 1);
    self.coords_hud_z.sort = 1;
    self.coords_hud_z.hideWhenInMenu = true;
}


destroy_coords_hud()
{
    if (isDefined(self.coords_hud_x)) self.coords_hud_x destroy();
    if (isDefined(self.coords_hud_y)) self.coords_hud_y destroy();
    if (isDefined(self.coords_hud_z)) self.coords_hud_z destroy();
}


apply_show_coords_saved()
{
    self endon("disconnect");
    if (isDefined(self.show_coords) && self.show_coords)
    {
        self thread monitor_coords();
    }
}


// ============================================================
// HELPER: Refresh current menu item text by function pointer
// ============================================================
_refresh_menu_item_label(func_ptr, new_label)
{
    if (!isDefined(self.menu_current) || !isDefined(self.menu_current.items))
        return;
    for (i = 0; i < self.menu_current.items.size; i++)
    {
        if (isDefined(self.menu_current.items[i].func) && self.menu_current.items[i].func == func_ptr)
            self.menu_current.items[i].item setTextUnlimited(new_label);
    }
}

// ============================================================
// TIMESCALE SLIDER — cycle game speed (1.0 -> 1.5 -> 2.0 -> 0.5 -> 0.25)
// ============================================================
cycle_timescale()
{
    self endon("disconnect");

    if (!isDefined(self.timescale_index))
        self.timescale_index = 0; // default = 1.0

    scales = [];
    scales[0] = 1.0;
    scales[1] = 1.5;
    scales[2] = 2.0;
    scales[3] = 0.5;
    scales[4] = 0.25;

    self.timescale_index = (self.timescale_index + 1) % scales.size;
    val = scales[self.timescale_index];

    setDvar("timescale", val);
    self.timescale_value = val;

    label = "x" + val;
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fc_5", label, self));

    lbl_menu = scripts\zm\lang\lang::tr1("fc_8", label, self);
    self _refresh_menu_item_label(::cycle_timescale, lbl_menu);
}

reset_timescale()
{
    setDvar("timescale", 1.0);
    self.timescale_index = 0;
    self.timescale_value = 1.0;
    self iPrintLnBold(scripts\zm\lang\lang::tr("fc_6", self));
}
