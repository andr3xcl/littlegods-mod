



#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm\_hud_util;





init()
{
    
    level.player_health_display = spawnStruct();
    level.zombie_health_display = spawnStruct();
    level.zombie_counter_display = spawnStruct();

    
    level.legacy_display_mode = "littlegods"; 

    
    level.player_health_display.enabled = false;
    level.player_health_display.x = 10;
    level.player_health_display.y = 50;
    level.player_health_display.fontscale = 1.1;
    level.player_health_display.color = (1, 1, 1); 
    level.player_health_display.alpha = 1.0;
    level.player_health_display.label = "Player Health: ";
    level.player_health_display.color_gradient_enabled = false; 

    
    level.zombie_health_display.enabled = false;
    level.zombie_health_display.x = 10;
    level.zombie_health_display.y = 60;
    level.zombie_health_display.fontscale = 1.1;
    level.zombie_health_display.color = (1, 1, 1); 
    level.zombie_health_display.alpha = 1.0;
    level.zombie_health_display.label = "Zombie Health: ";
    level.zombie_health_display.color_gradient_enabled = false; 

    
    level.zombie_counter_display.enabled = false;
    level.zombie_counter_display.x = 10;
    level.zombie_counter_display.y = 70;
    level.zombie_counter_display.fontscale = 1.1;
    level.zombie_counter_display.color = (1, 1, 1); 
    level.zombie_counter_display.alpha = 1.0;
    level.zombie_counter_display.label = "Zombies: ";
}






get_health_color_code(health_percentage)
{
    if (health_percentage >= 75)
        return "^2";
    else if (health_percentage >= 50)
        return "^3";
    else if (health_percentage >= 25)
        return "^3";
    else
        return "^1";
}


switch_legacy_display_mode(new_mode)
{
    if (new_mode != "littlegods" && new_mode != "classic")
        return;

    level.legacy_display_mode = new_mode;

    foreach(player in level.players)
    {
        if (isDefined(player.player_health_hud))
            update_player_health_position(player);

        if (isDefined(player.zombie_health_hud))
            update_zombie_health_position(player);

        if (isDefined(player.zombie_counter_hud))
            update_zombie_counter_position(player);
    }
}

update_player_health_position(player)
{
    if (!isDefined(player.player_health_hud))
        return;

    if (level.legacy_display_mode == "classic")
    {
        player.player_health_hud.x = 200;
        player.player_health_hud.y = 375;
    }
    else
    {
        player.player_health_hud.x = level.player_health_display.x;
        player.player_health_hud.y = level.player_health_display.y;
    }
}

update_zombie_health_position(player)
{
    if (!isDefined(player.zombie_health_hud))
        return;

    if (level.legacy_display_mode == "classic")
    {
        player.zombie_health_hud.x = 365;
        player.zombie_health_hud.y = 375;
    }
    else
    {
        player.zombie_health_hud.x = level.zombie_health_display.x;
        player.zombie_health_hud.y = level.zombie_health_display.y;
    }
}

update_zombie_counter_position(player)
{
    if (!isDefined(player.zombie_counter_hud))
        return;

    if (level.legacy_display_mode == "classic")
    {
        player.zombie_counter_hud.x = 295;
        player.zombie_counter_hud.y = 365;
    }
    else
    {
        player.zombie_counter_hud.x = level.zombie_counter_display.x;
        player.zombie_counter_hud.y = level.zombie_counter_display.y;
    }
}

lmp_toggle_player_health(player)
{
    level.player_health_display.enabled = !level.player_health_display.enabled;
    player notify("player_health_display_disabled");

    if (level.player_health_display.enabled)
    {
        create_player_health_display(player);
        player thread update_player_health_display();
    }
    else
    {
        destroy_player_health_display(player);
    }
}

lmp_toggle_zombie_health(player)
{
    level.zombie_health_display.enabled = !level.zombie_health_display.enabled;
    player notify("zombie_health_display_disabled");

    if (level.zombie_health_display.enabled)
    {
        create_zombie_health_display(player);
        player thread update_zombie_health_display();
    }
    else
    {
        destroy_zombie_health_display(player);
    }
}

lmp_toggle_zombie_counter(player)
{
    level.zombie_counter_display.enabled = !level.zombie_counter_display.enabled;
    player notify("zombie_counter_display_disabled");

    if (level.zombie_counter_display.enabled)
    {
        create_zombie_counter_display(player);
        player thread update_zombie_counter_display();
    }
    else
    {
        destroy_zombie_counter_display(player);
    }
}

_create_legacy_hud(player, cfg, initial_text)
{
    hud = newClientHudElem(player);
    hud.alignX = "left";
    hud.alignY = "top";
    hud.horzAlign = "left";
    hud.vertAlign = "top";
    hud.x = cfg.x;
    hud.y = cfg.y;
    hud.fontscale = cfg.fontscale;
    hud.color = cfg.color;
    hud.alpha = cfg.alpha;
    hud setTextUnlimited(initial_text);
    return hud;
}

create_player_health_display(player)
{
    if (!isDefined(player.player_health_hud))
    {
        player.player_health_hud = _create_legacy_hud(player, level.player_health_display, level.player_health_display.label + "^2" + player.health);
        update_player_health_position(player);
    }
}

create_zombie_health_display(player)
{
    if (!isDefined(player.zombie_health_hud))
    {
        player.zombie_health_hud = _create_legacy_hud(player, level.zombie_health_display, level.zombie_health_display.label + "^50");
        update_zombie_health_position(player);
    }
}

create_zombie_counter_display(player)
{
    if (!isDefined(player.zombie_counter_hud))
    {
        player.zombie_counter_hud = _create_legacy_hud(player, level.zombie_counter_display, level.zombie_counter_display.label + "^1" + get_zombie_count());
        update_zombie_counter_position(player);
    }
}

destroy_player_health_display(player)
{
    if (isDefined(player.player_health_hud))
    {
        player.player_health_hud destroy();
        player.player_health_hud = undefined;
    }
}

destroy_zombie_health_display(player)
{
    if (isDefined(player.zombie_health_hud))
    {
        player.zombie_health_hud destroy();
        player.zombie_health_hud = undefined;
    }
}

destroy_zombie_counter_display(player)
{
    if (isDefined(player.zombie_counter_hud))
    {
        player.zombie_counter_hud destroy();
        player.zombie_counter_hud = undefined;
    }
}

update_player_health_display()
{
    self endon("disconnect");
    self endon("player_health_display_disabled");

    while(level.player_health_display.enabled)
    {
        if (isDefined(self.player_health_hud) && isPlayer(self))
        {
            current_health = self.health;
            max_health = self.maxhealth;
            color_prefix = (level.player_health_display.color_gradient_enabled && max_health > 0)
                ? get_health_color_code((current_health / max_health) * 100)
                : "^2";
            self.player_health_hud setTextUnlimited(level.player_health_display.label + color_prefix + current_health);
        }

        wait 0.1;
    }
}

update_zombie_health_display()
{
    self endon("disconnect");
    self endon("zombie_health_display_disabled");

    while(level.zombie_health_display.enabled)
    {
        if (isDefined(self.zombie_health_hud))
        {
            closest_zombie = get_closest_zombie_to_player(self);

            if (isDefined(closest_zombie) && isAlive(closest_zombie))
            {
                zombie_health = closest_zombie.health;
                max_zombie_health = closest_zombie.maxhealth;
                color_prefix = (level.zombie_health_display.color_gradient_enabled && max_zombie_health > 0)
                    ? get_health_color_code((zombie_health / max_zombie_health) * 100)
                    : "^5";
                self.zombie_health_hud setTextUnlimited(level.zombie_health_display.label + color_prefix + zombie_health);
            }
            else
            {
                color_prefix = level.zombie_health_display.color_gradient_enabled ? get_health_color_code(0) : "^5";
                self.zombie_health_hud setTextUnlimited(level.zombie_health_display.label + color_prefix + "0");
            }
        }

        wait 0.1;
    }
}

update_zombie_counter_display()
{
    self endon("disconnect");
    self endon("zombie_counter_display_disabled");

    while(level.zombie_counter_display.enabled)
    {
        if (isDefined(self.zombie_counter_hud))
        {
            zombie_count = get_zombie_count();
            self.zombie_counter_hud setTextUnlimited(level.zombie_counter_display.label + "^1" + zombie_count);
        }

        wait 0.5;
    }
}





get_closest_zombie_to_player(player)
{
    zombies = getAIArray("axis");

    if (!isDefined(zombies) || zombies.size == 0)
        return undefined;

    closest_zombie = undefined;
    closest_distance = 999999;

    foreach (zombie in zombies)
    {
        if (isDefined(zombie) && isAlive(zombie))
        {
            distance = distance(player.origin, zombie.origin);
            if (distance < closest_distance)
            {
                closest_distance = distance;
                closest_zombie = zombie;
            }
        }
    }

    return closest_zombie;
}

get_zombie_count()
{
    zombies = getAIArray("axis");
    count = 0;

    if (isDefined(zombies))
    {
        foreach (zombie in zombies)
        {
            if (isDefined(zombie) && isAlive(zombie))
                count++;
        }
    }

    return count;
}






set_player_health_position(x, y)
{
    level.player_health_display.x = x;
    level.player_health_display.y = y;

    
    foreach (player in level.players)
    {
        if (isDefined(player.player_health_hud))
        {
            player.player_health_hud.x = x;
            player.player_health_hud.y = y;
        }
        if (isDefined(player.player_health_value))
        {
            player.player_health_value.x = x + 120;
            player.player_health_value.y = y;
        }
    }
}


set_player_health_fontscale(scale)
{
    level.player_health_display.fontscale = scale;

    foreach (player in level.players)
    {
        if (isDefined(player.player_health_hud))
            player.player_health_hud.fontscale = scale;
        if (isDefined(player.player_health_value))
            player.player_health_value.fontscale = scale;
    }
}


set_player_health_color(color)
{
    level.player_health_display.color = color;

    foreach (player in level.players)
    {
        if (isDefined(player.player_health_hud))
            player.player_health_hud.color = color;
        if (isDefined(player.player_health_value))
            player.player_health_value.color = color;
    }
}








cleanup_all_displays()
{
    foreach (player in level.players)
    {
        destroy_player_health_display(player);
        destroy_zombie_health_display(player);
        destroy_zombie_counter_display(player);
    }
}


on_player_disconnect()
{
    self notify("player_health_display_disabled");
    self notify("zombie_health_display_disabled");
    self notify("zombie_counter_display_disabled");

    destroy_player_health_display(self);
    destroy_zombie_health_display(self);
    destroy_zombie_counter_display(self);
}
