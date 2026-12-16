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



toggle_godmode()
{
    
    if(isDefined(self.is_toggling_godmode))
    {
        wait 0.1;
        return;
    }
    
    self.is_toggling_godmode = true;
    
    
    self.godmode_enabled = !self.godmode_enabled;
    
    if(self.godmode_enabled)
    {
        
        self enableInvulnerability();
        
        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_1", self));
            
        
        
    }
    else
    {
        
        self disableInvulnerability();
        
        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_2", self));
            
        
        self notify("godmode_off");
    }
    
    
    if(isDefined(self.menu_current))
    {
        for(i = 0; i < self.menu_current.items.size; i++)
        {
            if(self.menu_current.items[i].func == ::toggle_godmode)
            {
                status = self.godmode_enabled ? "ON" : "OFF";
                
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_58", status, self));
                    
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_toggling_godmode = undefined;
}


show_godmode_indicator()
{
    self endon("disconnect");
    self endon("godmode_off");
    
    
    indicator = newClientHudElem(self);
    indicator.alignX = "center";
    indicator.alignY = "bottom";
    indicator.horzAlign = "center";
    indicator.vertAlign = "bottom";
    indicator.x = 0;
    indicator.y = -50;
    indicator.fontScale = 1.2;
    indicator.color = (1, 0.8, 0);
    indicator.alpha = 0.8;
    indicator.hidewheninmenu = 1;
    
    
    indicator setTextUnlimited(scripts\zm\lang\lang::tr("fp_59", self));
    
    
    while(true)
    {
        
        for(i = 8; i > 3; i--)
        {
            indicator.alpha = i * 0.1;
            wait 0.1;
        }
        
        for(i = 3; i < 8; i++)
        {
            indicator.alpha = i * 0.1;
            wait 0.1;
        }
        
        wait 0.5;
    }
}

toggle_perk_unlimite(menu)
{
    self endon("disconnect");
    
    
    if (isDefined(self.is_toggling_perk_unlimite))
    {
        wait 0.1;
        return;
    }
    
    self.is_toggling_perk_unlimite = true;
    
    
    if (!isDefined(self.perk_unlimite_active))
        self.perk_unlimite_active = false;
    
    self.perk_unlimite_active = !self.perk_unlimite_active;
    
    
    self playLocalSound("uin_alert_closewindow");
    
    
    if (self.perk_unlimite_active)
    {
        
        level.is_unlimited_perks = true;
        level.perk_purchase_limit = 9;
        
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_3", self));
    }
    else
    {
        
        level.is_unlimited_perks = false;
        level.perk_purchase_limit = 4;
        
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_4", self));
    }
    
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (isDefined(self.menu_current.items[i].func) && self.menu_current.items[i].func == scripts\zm\funciones\funciones_player::toggle_perk_unlimite)
            {
                status = self.perk_unlimite_active ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited("Perk Unlimited: " + status);
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_toggling_perk_unlimite = undefined;
}
ThirdPerson()
{
    self endon("disconnect");
    
    
    if (isDefined(self.is_toggling_thirdperson))
    {
        wait 0.1;
        return;
    }
    
    self.is_toggling_thirdperson = true;
    
    
    if (!isDefined(self.TPP))
        self.TPP = false;
    
    
    self.TPP = !self.TPP;
    
    
    self playLocalSound("uin_alert_closewindow");
    
    
    if (self.TPP)
    {
        
        self setclientthirdperson(1);
        
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_5", self));
    }
    else
    {
        
        self setclientthirdperson(0);
        
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_6", self));
    }
    
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (isDefined(self.menu_current.items[i].func) && self.menu_current.items[i].func == scripts\zm\funciones\funciones_player::ThirdPerson)
            {
                status = self.TPP ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_60", status, self));
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_toggling_thirdperson = undefined;
}


apply_perk_unlimited_saved()
{
    self endon("disconnect");
    
    
    if (isDefined(self.perk_unlimite_active) && self.perk_unlimite_active)
    {
        
        level.is_unlimited_perks = true;
        level.perk_purchase_limit = 9;
        
        
        
    }
}


apply_third_person_saved()
{
    self endon("disconnect");
    
    
    if (isDefined(self.TPP) && self.TPP)
    {
        
        self setclientthirdperson(1);
        
        
        
    }
}


give_10k_points()
{
    self endon("disconnect");

    if (isDefined(self.is_giving_points))
    {
        wait 0.1;
        return;
    }

    self.is_giving_points = true;
    self _add_score_clamped(10000);
    self playLocalSound("uin_alert_popup");

    self iPrintlnBold(scripts\zm\lang\lang::tr("fp_7", self));

    wait 0.5;
    self.is_giving_points = undefined;
}

_add_score_clamped(amount)
{
    if (!isDefined(self.score))
        self.score = 0;

    target = self.score + amount;
    if (target > 1000000)
        target = 1000000;
    if (target < 0)
        target = 0;

    delta = target - self.score;
    if (delta > 0)
        self maps\mp\zombies\_zm_score::add_to_player_score(delta);
    else
        self.score = target;
}

adjust_custom_score_amount(delta)
{
    if (!isDefined(self.hd_score_amount))
        self.hd_score_amount = 10000;

    self.hd_score_amount += delta;
    if (self.hd_score_amount < 0)
        self.hd_score_amount = 0;
    if (self.hd_score_amount > 1000000)
        self.hd_score_amount = 1000000;
}

set_custom_score_amount(val)
{
    if (val < 0) val = 0;
    if (val > 1000000) val = 1000000;
    self.hd_score_amount = val;
}

apply_add_custom_score(target_player)
{
    if (!isDefined(self.hd_score_amount))
        self.hd_score_amount = 10000;

    p = isDefined(target_player) ? target_player : self;
    p _add_score_clamped(self.hd_score_amount);
    self playLocalSound("uin_alert_popup");

    who = (p != self) ? (" ^7(" + p.name + ")") : "";
    self iPrintLnBold("^2+" + self.hd_score_amount + " ^7Score" + who + " (Total: ^5" + p.score + "^7)");
}

apply_set_custom_score(target_player)
{
    if (!isDefined(self.hd_score_amount))
        self.hd_score_amount = 10000;

    val = self.hd_score_amount;
    if (val < 0) val = 0;
    if (val > 1000000) val = 1000000;

    p = isDefined(target_player) ? target_player : self;
    p.score = val;
    self playLocalSound("uin_alert_popup");

    who = (p != self) ? (" ^7(" + p.name + ")") : "";
    self iPrintLnBold(scripts\zm\lang\lang::tr2("fp_8", p.score, who, self));
}



toggle_speed()
{
    self endon("disconnect");

    
    if (isDefined(self.is_toggling_speed))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_speed = true;

    
    if (!isDefined(self.speed_boost_enabled))
        self.speed_boost_enabled = false;

    self.speed_boost_enabled = !self.speed_boost_enabled;

    if (self.speed_boost_enabled)
    {
        
        self setMoveSpeedScale(2.0);

        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_9", self));
    }
    else
    {
        
        self setMoveSpeedScale(1.0);

        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_10", self));
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (isDefined(self.menu_current.items[i].func) && self.menu_current.items[i].func == ::toggle_speed)
            {
                status = self.speed_boost_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited("Velocidad x2: " + status);
                break;
            }
        }
    }

    wait 0.2;
    self.is_toggling_speed = undefined;
}


init_teleport_system()
{
    if (!isDefined(self.saved_positions))
    {
        self.saved_positions = [];
        self.position_count = 0;
    }
}


save_position_with_name(name)
{
    self endon("disconnect");

    
    self init_teleport_system();

    
    if (!isDefined(name) || name == "" || name == " ")
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_11", self));

        self playLocalSound("menu_error");
        return;
    }

    
    for (i = 0; i < self.position_count; i++)
    {
        if (isDefined(self.saved_positions[i]) && self.saved_positions[i].name == name)
        {
            self iPrintlnBold(scripts\zm\lang\lang::tr1("fp_12", name, self));

            self playLocalSound("menu_error");
            return;
        }
    }

    
    position_data = spawnStruct();
    position_data.name = name;
    position_data.origin = self.origin;
    position_data.angles = self getPlayerAngles();

    
    self.saved_positions[self.position_count] = position_data;
    self.position_count++;

    
    self playLocalSound("uin_alert_popup");

    
    self iPrintlnBold(scripts\zm\lang\lang::tr1("fp_13", name, self));

    wait 0.1;
}


teleport_to_position(name)
{
    self endon("disconnect");

    
    self init_teleport_system();

    
    found = false;
    for (i = 0; i < self.position_count; i++)
    {
        if (isDefined(self.saved_positions[i]) && self.saved_positions[i].name == name)
        {
            
            self setOrigin(self.saved_positions[i].origin);
            self setPlayerAngles(self.saved_positions[i].angles);

            
            self playLocalSound("uin_positive_feedback");

            
            self iPrintlnBold(scripts\zm\lang\lang::tr1("fp_14", name, self));

            found = true;
            wait 0.1;
            break;
        }
    }

    if (!found)
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr1("fp_15", name, self));

        self playLocalSound("menu_error");
    }
}


delete_position(name)
{
    self endon("disconnect");

    
    self init_teleport_system();

    
    found = false;
    for (i = 0; i < self.position_count; i++)
    {
        if (isDefined(self.saved_positions[i]) && self.saved_positions[i].name == name)
        {
            
            for (j = i; j < self.position_count - 1; j++)
            {
                self.saved_positions[j] = self.saved_positions[j + 1];
            }
            self.saved_positions[self.position_count - 1] = undefined;
            self.position_count--;

            
            self playLocalSound("uin_alert_popup");

            
            self iPrintlnBold(scripts\zm\lang\lang::tr1("fp_16", name, self));

            found = true;
            wait 0.1;
            break;
        }
    }

    if (!found)
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr1("fp_15", name, self));

        self playLocalSound("menu_error");
    }
}


list_saved_positions()
{
    self endon("disconnect");

    
    self init_teleport_system();

    if (self.position_count == 0)
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_17", self));

        return;
    }

    self iPrintlnBold(scripts\zm\lang\lang::tr("fp_18", self));

    wait 0.05;

    for (i = 0; i < self.position_count; i++)
    {
        if (isDefined(self.saved_positions[i]))
        {
            self iPrintln(scripts\zm\lang\lang::tr2("fp_19", (i + 1), self.saved_positions[i].name, self));

            wait 0.05;
        }
    }

    self iPrintln(scripts\zm\lang\lang::tr("fp_20", self));

    wait 0.05;
}


save_position()
{
    
    timestamp = getTime();
    default_name = "Posicion_" + timestamp;
    self save_position_with_name(default_name);
}

teleport_to_saved()
{
    
    self init_teleport_system();

    if (self.position_count > 0 && isDefined(self.saved_positions[0]))
    {
        self setOrigin(self.saved_positions[0].origin);
        self setPlayerAngles(self.saved_positions[0].angles);

        self playLocalSound("uin_positive_feedback");

        self iPrintlnBold(scripts\zm\lang\lang::tr1("fp_14", self.saved_positions[0].name, self));
    }
    else
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_17", self));

        self playLocalSound("menu_error");
    }
}






toggle_unlimited_ammo()
{
    
    if(isDefined(self.is_toggling_ammo))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_ammo = true;

    
    if(!isDefined(self.unlimited_ammo))
        self.unlimited_ammo = false;

    self.unlimited_ammo = !self.unlimited_ammo;

    if(self.unlimited_ammo)
    {
        
        self thread unlimited_ammo_monitor();

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_21", self));

        
        if (isDefined(self.menu_current))
        {
            for (i = 0; i < self.menu_current.items.size; i++)
            {
                if (self.menu_current.items[i].func == ::toggle_unlimited_ammo)
                {
                    status = self.unlimited_ammo ? "ON" : "OFF";
                    self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_61", status, self));
                }
            }
        }
    }
    else
    {
        
        self notify("stop_unlimited_ammo");

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_22", self));

        
        if (isDefined(self.menu_current))
        {
            for (i = 0; i < self.menu_current.items.size; i++)
            {
                if (self.menu_current.items[i].func == ::toggle_unlimited_ammo)
                {
                    status = self.unlimited_ammo ? "ON" : "OFF";
                    self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_61", status, self));
                }
            }
        }
    }


    self.is_toggling_ammo = undefined;
}


unlimited_ammo_monitor()
{
    self endon("disconnect");
    self endon("stop_unlimited_ammo");

    while(true)
    {
        wait 0.1;

        if(!isDefined(self) || !isAlive(self))
            continue;

        
        current_weapon = self getCurrentWeapon();
        if(isDefined(current_weapon) && current_weapon != "none")
        {
            self setWeaponAmmoClip(current_weapon, weaponClipSize(current_weapon));
            self giveMaxAmmo(current_weapon);
        }

        
        weapons = self getWeaponsList();
        foreach(weapon in weapons)
        {
            if(isDefined(weapon) && weapon != "none")
            {
                
                is_grenade = false;
                grenade_types = [];
                grenade_types[0] = "frag_grenade_zm";
                grenade_types[1] = "sticky_grenade_zm";
                grenade_types[2] = "cymbal_monkey_zm";
                grenade_types[3] = "emp_grenade_zm";
                grenade_types[4] = "claymore_zm";

                foreach(grenade in grenade_types)
                {
                    if(weapon == grenade)
                    {
                        is_grenade = true;
                        break;
                    }
                }

                
                if(is_grenade)
                {
                    self giveMaxAmmo(weapon);
                }
            }
        }

        
        self setWeaponAmmoClip("frag_grenade_zm", 4);
        self setWeaponAmmoClip("sticky_grenade_zm", 4);

        
        self setWeaponAmmoClip("cymbal_monkey_zm", 4);
        self setWeaponAmmoClip("emp_grenade_zm", 4);
    }
}






toggle_ufo_mode()
{
    
    if(isDefined(self.is_toggling_ufo))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_ufo = true;

    
    if(!isDefined(self.ufo_enabled))
        self.ufo_enabled = false;

    self.ufo_enabled = !self.ufo_enabled;

    if(self.ufo_enabled)
    {
        
        if(isDefined(self.forge_enabled) && self.forge_enabled)
        {
            self.forge_enabled = false;
            self notify("stop_forge_mode");

            self iPrintLn(scripts\zm\lang\lang::tr("fp_23", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == ::toggle_forge_mode)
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

            self iPrintLn(scripts\zm\lang\lang::tr("fp_24", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == ::toggle_aimbot)
                    {
                        self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("fp_63", self));
                        break;
                    }
                }
            }
        }

        
        self thread ufo_mode_monitor();

        
        if(!self.godmode_enabled)
        {
            self enableInvulnerability();
            self.ufo_godmode_activated = true; 
        }

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_ufo_on", self));
    }
    else
    {
        
        self notify("stop_ufo_mode");

        
        if(isDefined(self.ufo_object))
        {
            self.ufo_object delete();
            self.ufo_object = undefined;
        }

        
        if(isDefined(self.fly_enabled) && self.fly_enabled)
        {
            self unlink();
            self.fly_enabled = false;
        }

        
        if(isDefined(self.ufo_godmode_activated) && self.ufo_godmode_activated && !self.godmode_enabled)
        {
            self disableInvulnerability();
            self.ufo_godmode_activated = undefined;
        }

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_26", self));
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_ufo_mode)
            {
                status = self.ufo_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_64", status, self));
            }
        }
    }

    
    wait 0.5;
    self.is_toggling_ufo = undefined;
}


ufo_mode_monitor()
{
    self endon("disconnect");
    self endon("stop_ufo_mode");

    
    if(!isDefined(self.ufo_object))
    {
        self.ufo_object = spawn("script_model", self.origin);
        self.ufo_object setModel("tag_origin");
    }

    
    self playerLinkTo(self.ufo_object);
    self.fly_enabled = true;

    
    if(!self.godmode_enabled && !isDefined(self.ufo_godmode_activated))
    {
        self enableInvulnerability();
        self.ufo_godmode_activated = true; 
    }

    self iPrintLn(scripts\zm\lang\lang::tr("fp_27", self));


    while(true)
    {
        
        if(self fragButtonPressed()) 
        {
            fly_origin = self.ufo_object.origin + vectorScale(anglesToForward(self getPlayerAngles()), 20);
            self.ufo_object moveTo(fly_origin, 0.01);
        }
        
        

        wait 0.01;
    }
}


toggle_forge_mode()
{
    if (isDefined(self.is_toggling_forge))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_forge = true;

    if (!isDefined(self.forge_enabled))
        self.forge_enabled = false;

    self.forge_enabled = !self.forge_enabled;

    if (self.forge_enabled)
    {
        
        if(isDefined(self.ufo_enabled) && self.ufo_enabled)
        {
            self.ufo_enabled = false;
            self notify("stop_ufo_mode");

            
            if(isDefined(self.ufo_object))
            {
                self.ufo_object delete();
                self.ufo_object = undefined;
            }

            
            if(isDefined(self.fly_enabled) && self.fly_enabled)
            {
                self unlink();
                self.fly_enabled = false;
            }

            
            if(isDefined(self.ufo_godmode_activated) && self.ufo_godmode_activated && !self.godmode_enabled)
            {
                self disableInvulnerability();
                self.ufo_godmode_activated = undefined;
            }

            self iPrintLn(scripts\zm\lang\lang::tr("fp_28", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == ::toggle_ufo_mode)
                    {
                        self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("fp_65", self));
                        break;
                    }
                }
            }
        }

        
        if(isDefined(self.aimbot_enabled) && self.aimbot_enabled)
        {
            self.aimbot_enabled = false;
            self notify("stop_aimbot");

            self iPrintLn(scripts\zm\lang\lang::tr("fp_29", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == ::toggle_aimbot)
                    {
                        self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("fp_63", self));
                        break;
                    }
                }
            }
        }

        self thread forge_mode_monitor();

        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_30", self));
    }
    else
    {
        self notify("stop_forge_mode");

        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_31", self));
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            item = self.menu_current.items[i];
            if (item.func == ::toggle_forge_mode)
            {
                status = self.forge_enabled ? "ON" : "OFF";
                item.item setTextUnlimited("Forge Mode: " + status);
            }
        }
    }

    self.is_toggling_forge = undefined;
}




forge_mode_monitor()
{
    self endon("disconnect");
    self endon("stop_forge_mode");

    picked_object = undefined;
    smooth_pos = undefined;
    rot_angle = 0;

    while (true)
    {
        
        if (self adsButtonPressed())
        {
            if (!isDefined(picked_object))
            {
                start_pos = self getTagOrigin("j_head");
                end_pos = start_pos + vectorScale(anglesToForward(self getPlayerAngles()), 1000);
                trace = bulletTrace(start_pos, end_pos, true, self);

                if (isDefined(trace["entity"]) && trace["entity"] != self)
                {
                    obj = trace["entity"];

                    if (isDefined(obj) && isDefined(obj.origin))
                    {
                        picked_object = obj;
                        smooth_pos = obj.origin;

                    
                    }
                }
            }

            
            if (isDefined(picked_object) && isDefined(picked_object.origin))
            {
                start_pos = self getTagOrigin("j_head");
                desired_pos = start_pos + vectorScale(anglesToForward(self getPlayerAngles()), 200);
                smooth_pos = scripts\zm\funciones\funciones_core::vectorLerp(smooth_pos, desired_pos, 0.25);
                picked_object.origin = smooth_pos;

                if (isDefined(level._effect["powerup_grabbed"]))
                    playFX(level._effect["powerup_grabbed"], smooth_pos);
            }
        }
        else
        {
            
            if (isDefined(picked_object))
            {
                picked_object = undefined;
                smooth_pos = undefined;

            }
        }

        
        if (self fragButtonPressed() && isDefined(picked_object))
        {
            rot_angle += 15;
            if (rot_angle >= 360)
                rot_angle = 0;

            current_angles = picked_object.angles;
            new_angles = (current_angles[0], current_angles[1] + 15, current_angles[2]);
            picked_object.angles = new_angles;
        }

        wait 0.02;
    }
}


toggle_jetpack()
{
    
    if(isDefined(self.is_toggling_jetpack))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_jetpack = true;

    
    if(!isDefined(self.jetpack_enabled))
        self.jetpack_enabled = false;

    self.jetpack_enabled = !self.jetpack_enabled;

    if(self.jetpack_enabled)
    {
        
        self thread jetpack_monitor();

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_32", self));
    }
    else
    {
        
        self notify("stop_jetpack");

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_33", self));
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_jetpack)
            {
                status = self.jetpack_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_66", status, self));
            }
        }
    }

    self.is_toggling_jetpack = undefined;
}


jetpack_monitor()
{
    self endon("disconnect");
    self endon("stop_jetpack");

    self.jetpack_fuel = 100; 

    while(true)
    {
        if(self jumpButtonPressed() && self.jetpack_fuel > 0 && !self isOnGround())
        {
            
            playFX(level._effect["lght_marker_flare"], self getTagOrigin("J_Ankle_RI"));
            playFX(level._effect["lght_marker_flare"], self getTagOrigin("J_Ankle_LE"));

            
            earthquake(0.15, 0.2, self getTagOrigin("j_spine4"), 50);

            
            if(self getVelocity()[2] < 300)
            {
                self setVelocity(self getVelocity() + (0, 0, 60));
            }

            self.jetpack_fuel--;

            
            if(self.jetpack_fuel % 20 == 0)
            {
                self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_34", self.jetpack_fuel, self));
            }
        }

        
        if(self.jetpack_fuel < 100 && !self jumpButtonPressed())
        {
            self.jetpack_fuel++;
        }

        wait 0.05;
    }
}






toggle_aimbot()
{
    
    if(isDefined(self.is_toggling_aimbot))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_aimbot = true;

    
    if(!isDefined(self.aimbot_enabled))
        self.aimbot_enabled = false;

    self.aimbot_enabled = !self.aimbot_enabled;

    if(self.aimbot_enabled)
    {
        
        if(isDefined(self.teleport_zombies_enabled) && self.teleport_zombies_enabled)
        {
            self.teleport_zombies_enabled = false;
            self notify("teleport_zombies_off");

            self iPrintLnBold(scripts\zm\lang\lang::tr("fp_35", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == scripts\zm\funciones\funciones_zombies::toggle_teleport_zombies)
                    {
                        self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("fp_67", self));
                        break;
                    }
                }
            }
        }

        
        if(isDefined(self.ufo_enabled) && self.ufo_enabled)
        {
            self.ufo_enabled = false;
            self notify("stop_ufo_mode");

            
            if(isDefined(self.ufo_object))
            {
                self.ufo_object delete();
                self.ufo_object = undefined;
            }

            
            if(isDefined(self.fly_enabled) && self.fly_enabled)
            {
                self unlink();
                self.fly_enabled = false;
            }

            
            if(isDefined(self.ufo_godmode_activated) && self.ufo_godmode_activated && !self.godmode_enabled)
            {
                self disableInvulnerability();
                self.ufo_godmode_activated = undefined;
            }

            self iPrintLnBold(scripts\zm\lang\lang::tr("fp_36", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == ::toggle_ufo_mode)
                    {
                        self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("fp_65", self));
                        break;
                    }
                }
            }
        }

        
        if(isDefined(self.forge_enabled) && self.forge_enabled)
        {
            self.forge_enabled = false;
            self notify("stop_forge_mode");

            self iPrintLnBold(scripts\zm\lang\lang::tr("fp_37", self));

            
            if (isDefined(self.menu_current))
            {
                for (i = 0; i < self.menu_current.items.size; i++)
                {
                    if (self.menu_current.items[i].func == ::toggle_forge_mode)
                    {
                        self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("fp_62", self));
                        break;
                    }
                }
            }
        }

        
        self thread aimbot_monitor();

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_38", self));
    }
    else
    {
        
        self notify("stop_aimbot");

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_39", self));
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_aimbot)
            {
                status = self.aimbot_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_68", status, self));
            }
        }
    }

    self.is_toggling_aimbot = undefined;
}


aimbot_monitor()
{
    self endon("disconnect");
    self endon("stop_aimbot");

    while(true)
    {
        if(self adsButtonPressed())
        {
            
            zombies = getAIArray("axis");
            closest_zombie = undefined;
            closest_distance = 999999;

            foreach(zombie in zombies)
            {
                if(isDefined(zombie) && isAlive(zombie))
                {
                    distance = distance(self.origin, zombie.origin);
                    if(distance < closest_distance)
                    {
                        closest_distance = distance;
                        closest_zombie = zombie;
                    }
                }
            }

            
            if(isDefined(closest_zombie))
            {
                head_pos = closest_zombie getTagOrigin("j_head");
                angles = vectorToAngles(head_pos - self getTagOrigin("j_head"));
                self setPlayerAngles(angles);

                
                if(isDefined(self.aimbot_auto_fire) && self.aimbot_auto_fire)
                {
                    magicBullet(self getCurrentWeapon(), self getTagOrigin("j_head"), head_pos, self);
                }
            }
        }

        wait 0.05;
    }
}


toggle_artillery()
{
    
    if(isDefined(self.is_toggling_artillery))
    {
        wait 0.1;
        return;
    }

    self.is_toggling_artillery = true;

    
    if(!isDefined(self.artillery_enabled))
        self.artillery_enabled = false;

    self.artillery_enabled = !self.artillery_enabled;

    if(self.artillery_enabled)
    {
        
        self thread artillery_monitor();

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_40", self));
    }
    else
    {
        
        self notify("stop_artillery");

        
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_41", self));
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_artillery)
            {
                status = self.artillery_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_69", status, self));
            }
        }
    }

    self.is_toggling_artillery = undefined;
}


artillery_monitor()
{
    self endon("disconnect");
    self endon("stop_artillery");

    while(true)
    {
        
        x = randomIntRange(-2000, 2000);
        y = randomIntRange(-2000, 2000);
        z = randomIntRange(1100, 1200);

        target_pos = (x, y, z);

        
        playFX(loadFX("explosions/fx_default_explosion"), target_pos);
        playFX(level._effect["def_explosion"], target_pos);

        
        radiusDamage(target_pos, 500, 1000, 300, self);

        
        playSoundAtPosition("evt_nuke_flash", target_pos);

        
        earthquake(2.5, 2, target_pos, 300);

        wait 0.01; 
    }
}






clone_player()
{
    self iprintln("Clone ^2Spawned!");
    self ClonePlayer(9999);
}



toggle_auto_revive()
{
    if(!isDefined(level.auto_revive_enabled) || level.auto_revive_enabled == false)
    {
        level.auto_revive_enabled = true;
        self thread auto_revive_monitor();
        self iPrintln("Auto Revive [^2ON^7]");
    }
    else
    {
        level.auto_revive_enabled = false;
        self iPrintln("Auto Revive [^1OFF^7]");
        self notify("auto_revive_off");
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_auto_revive)
            {
                status = level.auto_revive_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_70", status, self));
            }
        }
    }
}

auto_revive_monitor()
{
    self endon("disconnect");
    self endon("auto_revive_off");

    for(;;)
    {
        self thread revive_all_players();
        wait 0.05;
    }
}

revive_all_players()
{
    self endon("auto_revive_off");

    foreach(player in level.players)
    {
        if(isDefined(player.revivetrigger))
        {
            player.revivetrigger setinvisibletoall();
            player notify("revive_trigger");
            player.revivetrigger delete();
            player reviveplayer();
            player.laststand = undefined;
            player [[level.spawnplayer]]();
        }
    }
}


toggle_gore_mode()
{
    if(!isDefined(self.gore_enabled) || self.gore_enabled == false)
    {
        self.gore_enabled = true;
        self iPrintlnBold("Gore Mode [^2ON^7]");
        self thread gore_effects();
    }
    else
    {
        self.gore_enabled = false;
        self iPrintlnBold("Gore Mode [^1OFF^7]");
        self notify("gore_off");
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_gore_mode)
            {
                status = self.gore_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_71", status, self));
            }
        }
    }
}

gore_effects()
{
    self endon("disconnect");
    self endon("gore_off");

    while(isDefined(self.gore_enabled) && self.gore_enabled)
    {
        foreach(player in level.players)
        {
            player endon("gore_off");
            playFx(level._effect["headshot"], player getTagOrigin("j_head"));
            playFx(level._effect["headshot"], player getTagOrigin("J_neck"));
            playFx(level._effect["headshot"], player getTagOrigin("J_Shoulder_LE"));
            playFx(level._effect["headshot"], player getTagOrigin("J_Shoulder_RI"));
            playFx(level._effect["bloodspurt"], player getTagOrigin("J_Shoulder_LE"));
            playFx(level._effect["bloodspurt"], player getTagOrigin("J_Shoulder_RI"));
            playFx(level._effect["headshot"], player getTagOrigin("J_Ankle_RI"));
            playFx(level._effect["headshot"], player getTagOrigin("J_Ankle_LE"));
            playFx(level._effect["bloodspurt"], player getTagOrigin("J_Ankle_RI"));
            playFx(level._effect["bloodspurt"], player getTagOrigin("J_Ankle_LE"));
            playFx(level._effect["bloodspurt"], player getTagOrigin("J_wrist_RI"));
            playFx(level._effect["bloodspurt"], player getTagOrigin("J_wrist_LE"));
            playFx(level._effect["headshot"], player getTagOrigin("J_SpineLower"));
            wait 0.05;
        }
        wait 1.0; 
    }
}


toggle_super_jump()
{
    if(!isDefined(self.super_jump_enabled) || self.super_jump_enabled == false)
    {
        self.super_jump_enabled = true;
        self thread super_jump_monitor();
        self iPrintlnBold("Super Jump [^2ON^7]");
    }
    else
    {
        self.super_jump_enabled = false;
        self notify("super_jump_off");
        self iPrintlnBold("Super Jump [^1OFF^7]");
    }

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_super_jump)
            {
                status = self.super_jump_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("fp_72", status, self));
                break;
            }
        }
    }
}

super_jump_monitor()
{
    self endon("disconnect");
    self endon("super_jump_off");

    for(;;)
    {
        foreach(player in level.players)
        {
            if(player getVelocity()[2] > 150 && !player isOnGround())
            {
                player setVelocity(player getVelocity() + (0, 0, 38));
            }
        }
        wait 0.001;
    }
}


do_kamikaze()
{
    self iPrintlnBold("Kamikaze send to your ^2position");

    kam = spawn("script_model", self.origin + (5000, 1000, 10000));
    kam setModel("defaultvehicle");
    kam.angles = vectorToAngles((kam.origin) - (self.origin)) - (180, 0, 180);
    kam moveTo(self.origin, 3.5, 2, 1.5);
    kam waittill("movedone");

    earthquake(2.5, 2, kam.origin, 300);
    playFx(level._effect["thunder"], kam.origin);
    playFx(loadFx("explosions/fx_default_explosion"), kam.origin);
    playFx(loadFx("explosions/fx_default_explosion"), kam.origin + (0, 20, 50));

    wait 0.1;
    playFx(loadFx("explosions/fx_default_explosion"), kam.origin);
    playFx(loadFx("explosions/fx_default_explosion"), kam.origin + (0, 20, 50));

    radiusDamage(kam.origin, 500, 1000, 300, self);
    kam delete();
}

toggle_insta_reload(menu)
{
    self endon("disconnect");
    
    if (isDefined(self.is_toggling_insta_reload))
    {
        wait 0.1;
        return;
    }
    
    self.is_toggling_insta_reload = true;
    
    if (!isDefined(self.insta_reload_enabled))
        self.insta_reload_enabled = false;
    
    self.insta_reload_enabled = !self.insta_reload_enabled;
    
    self playLocalSound("uin_alert_closewindow");
    
    if (self.insta_reload_enabled)
    {
        self thread monitor_insta_reload();
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_42", self));
    }
    else
    {
        self notify("stop_insta_reload");
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_43", self));
    }
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (isDefined(self.menu_current.items[i].func) && self.menu_current.items[i].func == ::toggle_insta_reload)
            {
                status = self.insta_reload_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited("Insta-Reload: " + status);
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_toggling_insta_reload = undefined;
}


monitor_insta_reload()
{
    self endon("disconnect");
    self endon("stop_insta_reload");
    
    while (self.insta_reload_enabled)
    {
        current_weapon = self getCurrentWeapon();
        if (isDefined(current_weapon) && current_weapon != "none")
        {
            
            clip_size = weaponClipSize(current_weapon);
            current_clip = self getWeaponAmmoClip(current_weapon);
            
            if (current_clip < clip_size)
            {
                self setWeaponAmmoClip(current_weapon, clip_size);
            }
        }
        wait 0.1;
    }
}


drop_current_weapon()
{
    self endon("disconnect");
    
    current_weapon = self getCurrentWeapon();
    
    if (!isDefined(current_weapon) || current_weapon == "none" || is_offhand_weapon(current_weapon))
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_44", self));
        return;
    }
    
    
    primaries = self getWeaponsListPrimaries();
    if (primaries.size <= 1)
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("fp_45", self));
        return;
    }
    
    self dropItem(current_weapon);
}


is_offhand_weapon(weapon)
{
    
    return (weapon == "frag_grenade_zm" || 
            weapon == "sticky_grenade_zm" || 
            weapon == "claymore_zm" || 
            weapon == "emp_grenade_zm" || 
            weapon == "cymbal_monkey_zm" ||
            weapon == "knife_zm" ||
            weapon == "bowie_knife_zm" ||
            weapon == "tazer_knuckles_zm" );
}

// ============================================================
// NO-TARGET MODE — zombies ignore the player
// ============================================================
toggle_notarget()
{
    self endon("disconnect");

    if (!isDefined(self.notarget_enabled))
        self.notarget_enabled = false;

    self.notarget_enabled = !self.notarget_enabled;

    if (self.notarget_enabled)
    {
        self.ignoreme = true;
        self thread _notarget_watch();
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_46", self));
    }
    else
    {
        self notify("notarget_off");
        self.ignoreme = false;
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_47", self));
    }

    status = self.notarget_enabled ? "ON" : "OFF";
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_notarget, "No-Target: " + status);
}

_notarget_watch()
{
    self endon("disconnect");
    self endon("notarget_off");

    for (;;)
    {
        self.ignoreme = true;
        zombies = getaiarray("axis");
        for (i = 0; i < zombies.size; i++)
        {
            if (isDefined(zombies[i]) && isAlive(zombies[i]) && isDefined(zombies[i].favoriteenemy) && zombies[i].favoriteenemy == self)
                zombies[i].favoriteenemy = undefined;
        }
        wait 0.25;
    }
}

// ============================================================
// FREE CAMERA — invincible detached noclip camera + auto return
// ============================================================
toggle_free_camera()
{
    self endon("disconnect");

    if (!isDefined(self.free_camera_enabled))
        self.free_camera_enabled = false;

    self.free_camera_enabled = !self.free_camera_enabled;

    if (self.free_camera_enabled)
    {
        // Save position to restore on exit
        self.free_cam_saved_origin = self.origin;
        self.free_cam_saved_angles = self getPlayerAngles();

        // Protect player from zombies and damage while in free cam
        if (!isDefined(self.godmode_enabled) || !self.godmode_enabled)
        {
            self enableInvulnerability();
            self.free_cam_temp_god = true;
        }
        if (!isDefined(self.notarget_enabled) || !self.notarget_enabled)
        {
            self.ignoreme = true;
            self.free_cam_temp_notarget = true;
        }

        self disableWeapons();
        self hide();

        self.free_cam_mover = spawn("script_model", self.origin + (0, 0, 40));
        self.free_cam_mover setModel("tag_origin");
        self playerLinkTo(self.free_cam_mover);

        self thread _free_camera_tick();

        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_freecam_on", self));
    }
    else
    {
        self notify("free_camera_off");
        self _cleanup_free_camera();
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_49", self));
    }

    status = self.free_camera_enabled ? "ON" : "OFF";
    lbl_menu = scripts\zm\lang\lang::tr1("fp_73", status, self);
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_free_camera, lbl_menu);
}

_free_camera_tick()
{
    self endon("disconnect");
    self endon("free_camera_off");

    for (;;)
    {
        if (!isDefined(self.free_cam_mover))
            return;

        // Keep protection active
        self.ignoreme = true;
        self enableInvulnerability();

        speed = self sprintButtonPressed() ? 55 : 22;
        dir = anglesToForward(self getPlayerAngles());

        if (self attackButtonPressed() || self fragButtonPressed())
        {
            next_pos = self.free_cam_mover.origin + vectorScale(dir, speed);
            self.free_cam_mover moveTo(next_pos, 0.05);
        }
        else if (self adsButtonPressed())
        {
            next_pos = self.free_cam_mover.origin - vectorScale(dir, speed);
            self.free_cam_mover moveTo(next_pos, 0.05);
        }

        wait 0.05;
    }
}

_cleanup_free_camera()
{
    self unlink();

    if (isDefined(self.free_cam_mover))
    {
        self.free_cam_mover delete();
        self.free_cam_mover = undefined;
    }

    self show();
    self enableWeapons();

    if (isDefined(self.free_cam_saved_origin))
    {
        self setOrigin(self.free_cam_saved_origin);
        self.free_cam_saved_origin = undefined;
    }
    if (isDefined(self.free_cam_saved_angles))
    {
        self setPlayerAngles(self.free_cam_saved_angles);
        self.free_cam_saved_angles = undefined;
    }

    if (isDefined(self.free_cam_temp_god) && self.free_cam_temp_god)
    {
        if (!isDefined(self.godmode_enabled) || !self.godmode_enabled)
            self disableInvulnerability();
        self.free_cam_temp_god = undefined;
    }

    if (isDefined(self.free_cam_temp_notarget) && self.free_cam_temp_notarget)
    {
        if (!isDefined(self.notarget_enabled) || !self.notarget_enabled)
            self.ignoreme = false;
        self.free_cam_temp_notarget = undefined;
    }
}

// ============================================================
// CAMERA / PLAYER EXTRAS (FOV, TPP ANGLE, SHIELD)
// ============================================================
cycle_third_person_angle()
{
    angles = array(0, 30, 45, 90, 135, 180, 270);
    if (!isDefined(self.hd_tpp_angle))
        self.hd_tpp_angle = 0;

    next_idx = 0;
    for (i = 0; i < angles.size; i++)
    {
        if (angles[i] == self.hd_tpp_angle)
        {
            next_idx = (i + 1) % angles.size;
            break;
        }
    }
    self.hd_tpp_angle = angles[next_idx];
    self setClientThirdPersonAngle(self.hd_tpp_angle);

    if (!isDefined(self.TPP) || !self.TPP)
    {
        self.TPP = true;
        self setClientThirdPerson(1);
        self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::ThirdPerson, (scripts\zm\lang\lang::tr("str_tpp_on", self)));
    }

    lbl = (scripts\zm\lang\lang::tr("fp_74", self)) + self.hd_tpp_angle;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_third_person_angle, lbl);
}

apply_player_fov(val)
{
    self.hd_fov_val = val;
    self setClientDvar("cg_fov_default", val);
    self setClientDvar("cg_fov", val);
    self setClientDvar("cg_fovMin", 65);
    self setClientDvar("cg_fovScale", 1);
}

cycle_fov()
{
    fovs = array(65, 75, 80, 90, 100, 110, 120);
    if (!isDefined(self.hd_fov_val))
        self.hd_fov_val = 65;

    next_idx = 0;
    for (i = 0; i < fovs.size; i++)
    {
        if (fovs[i] == self.hd_fov_val)
        {
            next_idx = (i + 1) % fovs.size;
            break;
        }
    }
    self apply_player_fov(fovs[next_idx]);

    lbl = "FOV: ^5" + self.hd_fov_val;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_fov, lbl);
}

repair_riot_shield()
{
    target = self _get_coop_target();
    if (!isDefined(target) || !isAlive(target))
        return;

    shields = array("riotshield_zm", "alcatraz_shield_zm", "t6_wpn_zmb_shield_world");
    repaired = false;
    weaps = target getWeaponsList();
    if (isDefined(weaps))
    {
        foreach (w in weaps)
        {
            if (isSubStr(w, "shield"))
            {
                target.shielddamagetaken = 0;
                target takeWeapon(w);
                target giveWeapon(w);
                repaired = true;
                break;
            }
        }
    }

    if (!repaired)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fp_50", self));
        return;
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_51", target.name, self));
}

// ============================================================
// CO-OP TARGET SELECTOR
// ============================================================
_get_coop_target()
{
    if (isDefined(self.hd_coop_target) && isPlayer(self.hd_coop_target))
        return self.hd_coop_target;
    return self;
}

_get_coop_target_label(lang)
{
    t = self _get_coop_target();
    if (t == self)
        return scripts\zm\lang\lang::tr_lang("fp_coop_me", lang);
    tag = (t isTestClient()) ? "^3[BOT] " : "^5";
    return scripts\zm\lang\lang::tr_lang("fp_coop_prefix", lang) + tag + t.name;
}

cycle_coop_target()
{
    if (!isDefined(level.players) || level.players.size <= 1)
    {
        self.hd_coop_target = self;
        self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_coop_target, self _get_coop_target_label(self.langLEN));
        return;
    }

    cur = self _get_coop_target();
    idx = -1;
    for (i = 0; i < level.players.size; i++)
    {
        if (level.players[i] == cur)
        {
            idx = i;
            break;
        }
    }
    next_i = (idx + 1) % level.players.size;
    self.hd_coop_target = level.players[next_i];
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_coop_target, self _get_coop_target_label(self.langLEN));
}

coop_toggle_godmode()
{
    t = self _get_coop_target();
    if (!isDefined(t))
        return;
    if (!isDefined(t.godmode_enabled))
        t.godmode_enabled = false;
    t.godmode_enabled = !t.godmode_enabled;
    if (t.godmode_enabled)
    {
        t enableInvulnerability();
        self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_52", t.name, self));
    }
    else
    {
        t disableInvulnerability();
        self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_53", t.name, self));
    }
}

coop_give_points()
{
    t = self _get_coop_target();
    if (!isDefined(t))
        return;
    t.score += 10000;
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_54", t.name, self));
}

coop_give_all_perks()
{
    t = self _get_coop_target();
    if (!isDefined(t) || !isAlive(t))
        return;
    perks = array("specialty_armorvest", "specialty_quickrevive", "specialty_fastreload", "specialty_rof", "specialty_longersprint", "specialty_deadshot", "specialty_additionalprimaryweapon");
    foreach (p in perks)
    {
        if (!t hasPerk(p))
            t thread maps\mp\zombies\_zm_perks::give_perk(p);
    }
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_55", t.name, self));
}

coop_tp_to_me()
{
    t = self _get_coop_target();
    if (!isDefined(t) || t == self || !isAlive(t))
        return;
    t setOrigin(self.origin + (randomIntRange(-40, 40), randomIntRange(-40, 40), 5));
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_56", t.name, self));
}

coop_go_to_target()
{
    t = self _get_coop_target();
    if (!isDefined(t) || t == self)
        return;
    self setOrigin(t.origin + (randomIntRange(-40, 40), randomIntRange(-40, 40), 5));
    self iPrintLnBold(scripts\zm\lang\lang::tr1("fp_57", t.name, self));
}
