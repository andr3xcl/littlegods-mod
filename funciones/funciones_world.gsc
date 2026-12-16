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





spawn_max_ammo()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop("full_ammo", spawn_pos);

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_1", self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}


spawn_insta_kill()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop("insta_kill", spawn_pos);

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_2", self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}


spawn_carpenter()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup_names = [];
    powerup_names[0] = "carpenter";
    powerup_names[1] = "free_perk";
    powerup_names[2] = "bonus_points";
    spawned = false;

    for (i = 0; i < powerup_names.size; i++)
    {
        powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop(powerup_names[i], spawn_pos);
        if (isDefined(powerup))
        {
            spawned = true;
            break;
        }
        wait 0.05;
    }

    
    if (!spawned)
    {
        
        level thread maps\mp\zombies\_zm_powerups::powerup_drop(spawn_pos);
    }

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_3", self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}


spawn_double_points()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop("double_points", spawn_pos);

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_4", self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}


spawn_fire_sale()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop("fire_sale", spawn_pos);

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_5", self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}


spawn_nuke()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop("nuke", spawn_pos);

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_6", self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}


spawn_zombie_blood()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop("zombie_blood", spawn_pos);

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_7", self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}



spawn_all_powerups()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_all_powerups))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_all_powerups = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    right = AnglesToRight(player_angles);

    
    powerup_types = [];
    powerup_types[0] = "full_ammo";
    powerup_types[1] = "insta_kill";
    powerup_types[2] = "carpenter";
    powerup_types[3] = "double_points";
    powerup_types[4] = "fire_sale";
    powerup_types[5] = "nuke";
    powerup_types[6] = "zombie_blood";

    
    base_pos = self.origin + forward * 150 + (0, 0, 10);

    for (i = 0; i < powerup_types.size; i++)
    {
        
        angle = (i / powerup_types.size) * 360;
        radius = 80;

        offset_x = cos(angle) * radius;
        offset_y = sin(angle) * radius;

        
        height_offset = i * 15;
        if (powerup_types[i] == "nuke")
        {
            height_offset = i * 15 - 20; 
        }

        spawn_pos = base_pos + (offset_x, offset_y, height_offset);

        
        powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop(powerup_types[i], spawn_pos);

        wait 0.1; 
    }

    
    self iPrintlnBold(scripts\zm\lang\lang::tr("fw_8", self));

    
    self playLocalSound("zmb_round_change");

    wait 1.0;
    self.is_spawning_all_powerups = undefined;
}


spawn_random_powerup()
{
    self endon("disconnect");

    
    if (isDefined(self.is_spawning_powerup))
    {
        wait 0.1;
        return;
    }

    self.is_spawning_powerup = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup_types = [];
    powerup_types[0] = "full_ammo";
    powerup_types[1] = "insta_kill";
    powerup_types[2] = "carpenter";
    powerup_types[3] = "double_points";
    powerup_types[4] = "fire_sale";
    powerup_types[5] = "nuke";
    powerup_types[6] = "zombie_blood";

    
    random_index = randomInt(powerup_types.size);
    selected_powerup = powerup_types[random_index];

    
    if (selected_powerup == "carpenter")
    {
        carpenter_names = [];
        carpenter_names[0] = "carpenter";
        carpenter_names[1] = "free_perk";
        carpenter_names[2] = "bonus_points";
        for (i = 0; i < carpenter_names.size; i++)
        {
            powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop(carpenter_names[i], spawn_pos);
            if (isDefined(powerup))
                break;
            wait 0.05;
        }
    }
    else
    {
        
        powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop(selected_powerup, spawn_pos);
    }

    
    powerup_names = [];
    powerup_names["full_ammo"] = "Max Ammo";
    powerup_names["insta_kill"] = "Insta Kill";
    powerup_names["carpenter"] = "Carpenter";
    powerup_names["double_points"] = "Double Points";
    powerup_names["fire_sale"] = "Fire Sale";
    powerup_names["nuke"] = "Nuke";
    powerup_names["zombie_blood"] = "Zombie Blood";

    
    powerup_name = powerup_names[selected_powerup];
    self iPrintlnBold(scripts\zm\lang\lang::tr1("fw_9", powerup_name, self));

    
    self playLocalSound("uin_positive_feedback");

    wait 0.5;
    self.is_spawning_powerup = undefined;
}


open_all_doors()
{
    setdvar("zombie_unlock_all", 1);
    wait 0.5;
    self iPrintlnBold("Open all the doors ^2Success");

    triggers = strTok("zombie_doors|zombie_door|zombie_airlock_buy|zombie_debris|flag_blocker|window_shutter|zombie_trap", "|");

    for(a = 0; a < triggers.size; a++)
    {
        trigger = getEntArray(triggers[a], "targetname");
        for(b = 0; b < trigger.size; b++)
        {
            trigger[b] notify("trigger");
        }
    }
}






spawn_box_at_player()
{
    self endon("disconnect");

    if (!isDefined(level._zombiemode_box_locations) || level._zombiemode_box_locations.size <= 0)
    {
        self iPrintlnBold("^1No hay ubicaciones de caja en este mapa.");
        return;
    }

    if (!isDefined(level.chests) || level.chests.size <= 0)
    {
        self iPrintlnBold("^1No hay caja activa actualmente.");
        return;
    }

    chest = level.chests[0];

    
    closest_index = -1;
    closest_distance = 999999;

    for (i = 0; i < level._zombiemode_box_locations.size; i++)
    {
        loc = level._zombiemode_box_locations[i];
        if (isDefined(loc) && isDefined(loc.origin))
        {
            dist = distance(self.origin, loc.origin);
            if (dist < closest_distance)
            {
                closest_distance = dist;
                closest_index = i;
            }
        }
    }

    if (closest_index == -1)
    {
        self iPrintlnBold("^1No se encontró estructura cercana.");
        return;
    }

    
    level.chest_index = closest_index;

    
    target = level._zombiemode_box_locations[closest_index];

    
    if (isDefined(chest.move_to_new_location))
    {
        chest thread [[chest.move_to_new_location]]();
        self iPrintlnBold("^2Moviendo caja misteriosa a estructura cercana...");
    }
    else
    {
        
        chest.origin = target.origin;
        chest.angles = target.angles;
        self iPrintlnBold("^2Caja movida manualmente a la estructura cercana.");
    }

    self playLocalSound("uin_positive_feedback");
}


teleport_to_active_box()
{
    self endon("disconnect");

    if (isDefined(self.is_teleporting_to_box))
    {
        wait 0.1;
        return;
    }

    self.is_teleporting_to_box = true;

    
    closest_box = undefined;
    closest_distance = 999999;

    if (isDefined(level.chests) && level.chests.size > 0)
    {
        foreach(chest in level.chests)
        {
            if (isDefined(chest) && isDefined(chest.origin) && isDefined(chest.chest_box))
            {
                
                distance = distance(self.origin, chest.origin);
                if (distance < closest_distance)
                {
                    closest_distance = distance;
                    closest_box = chest;
                }
            }
        }
    }

    if (isDefined(closest_box))
    {
        box_angles = isDefined(closest_box.angles) ? closest_box.angles : (0, 0, 0);
        self _teleport_safe_front(closest_box.origin, box_angles, 72);

        self iPrintlnBold(scripts\zm\lang\lang::tr("fw_10", self));

        self playLocalSound("uin_positive_feedback");
    }
    else
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fw_11", self));

        self playLocalSound("menu_error");
    }

    wait 0.5;
    self.is_teleporting_to_box = undefined;
}

change_box_price(new_price)
{
    self endon("disconnect");

    if (isDefined(self.is_changing_price))
    {
        wait 0.1;
        return;
    }

    self.is_changing_price = true;

    if (!isDefined(new_price) || new_price < 0)
        new_price = 950; 

    
    level.zombie_treasure_chest_cost = new_price;

    if (isDefined(level.chests))
    {
        foreach(chest in level.chests)
        {
            if (isDefined(chest))
                chest.zombie_cost = new_price;
        }
    }

    self iPrintlnBold(scripts\zm\lang\lang::tr1("fw_12", new_price, self));

    self playLocalSound("uin_positive_feedback");

    wait 0.2;
    self.is_changing_price = undefined;
}

increase_box_price()
{
    self endon("disconnect");

    if (isDefined(self.is_adjusting_price))
    {
        wait 0.1;
        return;
    }

    self.is_adjusting_price = true;

    current_price = 950;
    if (isDefined(level.zombie_treasure_chest_cost))
        current_price = level.zombie_treasure_chest_cost;

    
    if (!isDefined(self.box_price_change_amount))
        self.box_price_change_amount = 50;

    new_price = current_price + self.box_price_change_amount;
    if (new_price > 10000)
        new_price = 10000; 


    self change_box_price(new_price);

    
    self thread update_mystery_box_menu_display();

    wait 0.2;
    self.is_adjusting_price = undefined;
}

decrease_box_price()
{
    self endon("disconnect");

    if (isDefined(self.is_adjusting_price))
    {
        wait 0.1;
        return;
    }

    self.is_adjusting_price = true;

    current_price = 950;
    if (isDefined(level.zombie_treasure_chest_cost))
        current_price = level.zombie_treasure_chest_cost;

    
    if (!isDefined(self.box_price_change_amount))
        self.box_price_change_amount = 50;

    new_price = current_price - self.box_price_change_amount;
    if (new_price < 0)
        new_price = 0; 


    self change_box_price(new_price);

    
    self thread update_mystery_box_menu_display();

    wait 0.2;
    self.is_adjusting_price = undefined;
}

set_box_price_950()
{
    self change_box_price(950);
    self thread update_mystery_box_menu_display();
}

set_box_price_500()
{
    self change_box_price(500);
    self thread update_mystery_box_menu_display();
}

set_box_price_0()
{
    self change_box_price(0);
    self thread update_mystery_box_menu_display();
}

toggle_box_visibility()
{
    self endon("disconnect");

    if (isDefined(self.is_toggling_box_visibility))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_box_visibility = true;

    if (!isDefined(self.box_visible))
        self.box_visible = true;

    self.box_visible = !self.box_visible;

    if (isDefined(level.chests))
    {
        foreach(chest in level.chests)
        {
            if (isDefined(chest))
            {
                if (isDefined(chest.chest_box))
                {
                    if (self.box_visible)
                        chest.chest_box show();
                    else
                        chest.chest_box hide();
                }

                if (isDefined(chest.chest_lid))
                {
                    if (self.box_visible)
                        chest.chest_lid show();
                    else
                        chest.chest_lid hide();
                }
            }
        }
    }

    status = self.box_visible ? "ON" : "OFF";

    self iPrintlnBold(scripts\zm\lang\lang::tr1("fw_13", status, self));

    self playLocalSound("uin_positive_feedback");

    
    self thread update_mystery_box_menu_display();

    wait 0.2;
    self.is_toggling_box_visibility = undefined;
}

move_box_to_location(target_pos, target_angles)
{
    if (!isDefined(level.chests) || level.chests.size == 0)
        return;

    chest = level.chests[0]; 

    if (isDefined(chest))
    {
        
        if (isDefined(chest.chest_box))
        {
            chest.chest_box setOrigin(target_pos);
            chest.chest_box.angles = target_angles;
        }

        if (isDefined(chest.chest_lid))
        {
            chest.chest_lid setOrigin(target_pos + (0, 0, 20));
            chest.chest_lid.angles = target_angles;
        }

        
        chest.origin = target_pos;
        chest.angles = target_angles;

        
        if (isDefined(chest.unitrigger_stub))
        {
            chest.unitrigger_stub.origin = target_pos + (0, 0, 30);
            if (isDefined(chest.unitrigger_stub.trigger))
                chest.unitrigger_stub.trigger.origin = target_pos + (0, 0, 30);
        }

        
        if (isDefined(chest.move_to_new_location))
            chest thread [[chest.move_to_new_location]]();
    }
}

update_mystery_box_menu_display()
{
    if (isDefined(self.is_updating_mystery_box_display))
        return;

    self.is_updating_mystery_box_display = true;
    wait 0.05;

    if (isDefined(self.menu_current))
    {
        current_price = 950;
        if (isDefined(level.zombie_treasure_chest_cost))
            current_price = level.zombie_treasure_chest_cost;

        if (!isDefined(self.box_price_change_amount))
            self.box_price_change_amount = 50;

        if (isDefined(self.menu_current.box_price_item) && isDefined(self.menu_current.box_price_item.item))
        {
            txt = scripts\zm\lang\lang::tr1("fw_32", current_price, self);
            self.menu_current.box_price_item.item setTextUnlimited(txt);
        }

        if (isDefined(self.menu_current.box_step_item) && isDefined(self.menu_current.box_step_item.item))
        {
            txt = scripts\zm\lang\lang::tr1("fw_box_step", self.box_price_change_amount, self);
            self.menu_current.box_step_item.item setTextUnlimited(txt);
        }
    }

    self.is_updating_mystery_box_display = undefined;
}

box_fire_sale()
{
    self endon("disconnect");

    if (isDefined(self.is_activating_fire_sale))
    {
        wait 0.1;
        return;
    }

    self.is_activating_fire_sale = true;

    
    player_angles = self getPlayerAngles();
    forward = AnglesToForward(player_angles);
    spawn_pos = self.origin + forward * 100 + (0, 0, 10);

    
    powerup = level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop("fire_sale", spawn_pos);

    if (isDefined(powerup))
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fw_14", self));

        self playLocalSound("zmb_fire_sale_activate");
    }
    else
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fw_15", self));

        self playLocalSound("menu_error");
    }

    wait 1.0;
    self.is_activating_fire_sale = undefined;
}

// ============================================================
// ACTIVATE MAP POWER SWITCH
// ============================================================
activate_map_power()
{
    self endon("disconnect");

    triggers = getentarray("use_power_switch", "script_noteworthy");
    activated = false;

    if (triggers.size == 0)
        triggers = getentarray("zombie_button_power", "targetname");

    for (i = 0; i < triggers.size; i++)
    {
        if (isDefined(triggers[i]))
        {
            triggers[i] notify("trigger", self);
            activated = true;
        }
    }

    elec = getentarray("use_elec_switch", "script_noteworthy");
    for (i = 0; i < elec.size; i++)
    {
        if (isDefined(elec[i]))
        {
            elec[i] notify("trigger", self);
            activated = true;
        }
    }

    if (activated)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fw_16", self));
    }
    else
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fw_17", self));
    }
}

// ============================================================
// OPEN ALL DEBRIS (buyable debris only)
// ============================================================
open_all_debris()
{
    self endon("disconnect");

    debris_list = getentarray("zombie_debris", "script_noteworthy");
    if (debris_list.size == 0)
        debris_list = getentarray("zombie_debris", "targetname");

    count = 0;
    for (i = 0; i < debris_list.size; i++)
    {
        if (isDefined(debris_list[i]))
        {
            debris_list[i] notify("trigger", self);
            count++;
        }
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fw_18", count, self));
}

// ============================================================
// VISIONSETS — visual effects toggle
// ============================================================
_visionset_entries()
{
    list = [];
    list[0] = spawnStruct();
    list[0].name = "zm_powerup_zombie_blood_visionset";
    list[1] = spawnStruct();
    list[1].name = "zm_afterlife";
    list[2] = spawnStruct();
    list[2].name = "zm_turned";
    list[3] = spawnStruct();
    list[3].name = "zm_whos_who";
    list[4] = spawnStruct();
    list[4].name = "zm_audio_log";
    list[5] = spawnStruct();
    list[5].name = "default";
    return list;
}

cycle_visionset()
{
    self endon("disconnect");

    list = _visionset_entries();

    if (!isDefined(self.visionset_index))
        self.visionset_index = list.size - 1;

    self.visionset_index = (self.visionset_index + 1) % list.size;
    entry = list[self.visionset_index];

    visionSetNaked(entry.name, 1.0);

    lbl = scripts\zm\lang\lang::tr("vs_lbl_" + self.visionset_index, self);
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fw_19", lbl, self));

    lbl_menu = scripts\zm\lang\lang::tr1("fw_33", lbl, self);
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_visionset, lbl_menu);
}

// ============================================================
// ACTIVATE MAP TRAPS
// ============================================================
activate_trap(trap_type)
{
    self endon("disconnect");

    triggers = getentarray(trap_type, "script_noteworthy");
    activated = false;

    for (i = 0; i < triggers.size; i++)
    {
        if (isDefined(triggers[i]))
        {
            triggers[i] notify("trigger", self);
            activated = true;
        }
    }

    if (activated)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fw_20", self));
    }
    else
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fw_21", self));
    }
}

activate_electric_trap()  { self thread activate_trap("trap_electric"); }
activate_fire_trap()      { self thread activate_trap("trap_fire"); }
activate_rotating_trap()  { self thread activate_trap("trap_rotating"); }

activate_all_traps()
{
    self endon("disconnect");
    self thread activate_electric_trap();
    self thread activate_fire_trap();
    self thread activate_rotating_trap();
    self iPrintLnBold(scripts\zm\lang\lang::tr("fw_22", self));
}

// ============================================================
// POWER-UP SHOWER & FIRE TOOL
// ============================================================
spawn_powerup_shower()
{
    self endon("disconnect");
    level endon("end_game");

    self iPrintLnBold(scripts\zm\lang\lang::tr("fw_23", self));

    types = array("nuke", "insta_kill", "double_points", "full_ammo", "carpenter", "fire_sale");
    for (i = 0; i < 8; i++)
    {
        pos = self.origin + (randomIntRange(-170, 170), randomIntRange(-170, 170), 35);
        pu = types[randomInt(types.size)];
        level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop(pu, pos);
        wait 0.25;
    }
}

toggle_powerup_fire_tool()
{
    if (!isDefined(self.hd_powerup_fire_tool))
        self.hd_powerup_fire_tool = false;

    self.hd_powerup_fire_tool = !self.hd_powerup_fire_tool;
    if (self.hd_powerup_fire_tool)
    {
        self thread _powerup_fire_tool_loop();
        lbl = scripts\zm\lang\lang::tr("fw_34", self);
    }
    else
    {
        self notify("hd_stop_powerup_fire");
        lbl = scripts\zm\lang\lang::tr("fw_35", self);
    }
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_powerup_fire_tool, lbl);
}

_powerup_fire_tool_loop()
{
    self endon("disconnect");
    self endon("hd_stop_powerup_fire");
    level endon("end_game");

    types = array("nuke", "insta_kill", "double_points", "full_ammo", "carpenter", "fire_sale");
    for (;;)
    {
        self waittill("weapon_fired");
        start = self getEye();
        fwd = anglesToForward(self getPlayerAngles());
        end = start + (fwd[0] * 1400, fwd[1] * 1400, fwd[2] * 1400);
        tr = bulletTrace(start, end, false, self);
        pos = tr["position"] + (0, 0, 12);
        pu = types[randomInt(types.size)];
        level thread maps\mp\zombies\_zm_powerups::specific_powerup_drop(pu, pos);
    }
}

// ============================================================
// MYSTERY BOX SITES (VISIT & MOVE)
// ============================================================
_teleport_safe_front(ent_origin, ent_angles, dist)
{
    if (!isDefined(ent_origin))
        return;
    if (!isDefined(ent_angles))
        ent_angles = (0, 0, 0);
    if (!isDefined(dist))
        dist = 72;

    fwd = anglesToForward(ent_angles);
    rgt = anglesToRight(ent_angles);
    dirs = array(fwd, rgt, fwd * -1, rgt * -1);

    chosen_pos = undefined;
    foreach (d in dirs)
    {
        cand = ent_origin + (d[0] * dist, d[1] * dist, 0);
        // Check clear line from machine chest height to candidate spot
        wall_tr = bulletTrace(ent_origin + (0, 0, 42), cand + (0, 0, 42), false, self);
        if (wall_tr["fraction"] < 0.9)
            continue;

        // Snap cleanly to ground below candidate
        floor_tr = bulletTrace(cand + (0, 0, 64), cand - (0, 0, 128), false, self);
        if (floor_tr["fraction"] < 1.0)
        {
            chosen_pos = floor_tr["position"] + (0, 0, 4);
            break;
        }
    }

    if (!isDefined(chosen_pos))
    {
        cand = ent_origin + (fwd[0] * dist, fwd[1] * dist, 0);
        floor_tr = bulletTrace(cand + (0, 0, 64), cand - (0, 0, 128), false, self);
        chosen_pos = (floor_tr["fraction"] < 1.0) ? (floor_tr["position"] + (0, 0, 4)) : (cand + (0, 0, 8));
    }

    self setOrigin(chosen_pos);
    look_ang = vectorToAngles((ent_origin[0] - chosen_pos[0], ent_origin[1] - chosen_pos[1], 0));
    self setPlayerAngles((0, look_ang[1], 0));
}

teleport_to_box_site(idx)
{
    if (!isDefined(level.chests) || !isDefined(level.chests[idx]))
        return;
    c = level.chests[idx];
    pos = isDefined(c.orig_origin) ? c.orig_origin : c.origin;
    ang = isDefined(c.angles) ? c.angles : (0, 0, 0);
    self _teleport_safe_front(pos, ang, 72);
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fw_24", (idx + 1), self));
}

move_box_to_site(idx)
{
    if (!isDefined(level.chests) || !isDefined(level.chests[idx]))
        return;

    if (isDefined(level.chest_index) && level.chest_index == idx && (!isDefined(level.chests[idx].hidden) || !level.chests[idx].hidden))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr1("fw_25", (idx + 1), self));
        return;
    }

    for (i = 0; i < level.chests.size; i++)
    {
        if (!isDefined(level.chests[i]))
            continue;

        if (i != idx)
        {
            if (!isDefined(level.chests[i].hidden) || !level.chests[i].hidden)
            {
                level.chests[i].hidden = 1;
                level.chests[i] thread maps\mp\zombies\_zm_magicbox::hide_chest();
            }
        }
    }

    level.chest_index = idx;
    level.chests[idx].hidden = 0;
    level.chests[idx] thread maps\mp\zombies\_zm_magicbox::show_chest();

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fw_26", (idx + 1), self));

    if (isDefined(self.menu_current) && isDefined(self.menu_current.parent_menu) && self.menu_current.parent_menu == "mystery_box")
        self thread scripts\zm\menu\menu_actions::open_box_sites_menu();
}

// ============================================================
// PRESET SKYBASES
// ============================================================
teleport_to_skybase(preset_idx)
{
    if (!isDefined(self.hd_skybase_return_pos))
    {
        self.hd_skybase_return_pos = self.origin;
        self.hd_skybase_return_ang = self getPlayerAngles();
    }

    offsets = array((0, 0, 950), (650, 650, 1450), (-650, 450, 1950));
    if (preset_idx < 0 || preset_idx >= offsets.size)
        preset_idx = 0;

    base_origin = self.hd_skybase_return_pos + offsets[preset_idx];
    self.hd_skybase_z = base_origin[2];
    self setOrigin(base_origin + (0, 0, 10));
    self thread _skybase_floor_keepalive(base_origin[2]);

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fw_27", (preset_idx + 1), self));
}

_skybase_floor_keepalive(floor_z)
{
    self notify("hd_stop_skybase");
    self endon("hd_stop_skybase");
    self endon("disconnect");
    level endon("end_game");

    for (;;)
    {
        if (isAlive(self) && self.origin[2] < floor_z)
        {
            self setOrigin((self.origin[0], self.origin[1], floor_z + 2));
            self setVelocity((0, 0, 0));
        }
        wait 0.05;
    }
}

return_from_skybase()
{
    self notify("hd_stop_skybase");
    if (!isDefined(self.hd_skybase_return_pos))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fw_28", self));
        return;
    }

    self setOrigin(self.hd_skybase_return_pos);
    if (isDefined(self.hd_skybase_return_ang))
        self setPlayerAngles(self.hd_skybase_return_ang);
    self.hd_skybase_return_pos = undefined;
    self.hd_skybase_return_ang = undefined;

    self iPrintLnBold(scripts\zm\lang\lang::tr("fw_29", self));
}

// ============================================================
// TESSIE / VEHICLE SUPPORT
// ============================================================
_find_tessie_ent()
{
    candidates = array("tessie", "bus", "the_bus", "zm_bus");
    foreach (name in candidates)
    {
        ents = getEntArray(name, "targetname");
        if (isDefined(ents) && ents.size > 0)
            return ents[0];
    }
    if (isDefined(level.the_bus))
        return level.the_bus;
    return undefined;
}

teleport_to_tessie()
{
    ent = _find_tessie_ent();
    if (!isDefined(ent))
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fw_30", self));
        return;
    }
    self setOrigin(ent.origin + (0, 0, 48));
    self iPrintLnBold(scripts\zm\lang\lang::tr("fw_31", self));
}
