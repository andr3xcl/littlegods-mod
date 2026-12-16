#include maps\mp\gametypes_zm\_hud_util;
#include maps\mp\zombies\_zm_utility;
#include maps\mp_utility;
#include common_scripts\utility;

#include scripts\zm\menu;
#include scripts\zm\night_mode;


init()
{
    level thread onplayerSay();
}
onplayerSay()
{
    level endon("end_game");
    prefix = ".";
    for (;;)
    {
        level waittill("say", message, player);
        flag_wait("initial_blackscreen_passed");
        message = toLower(message);
        guild_name = player getGuid();
        if (!level.intermission && message[0] == prefix)
        {
            args = strtok(message, " ");
            command = getSubStr(args[0], 1);
            switch (command)
            {
            case "valuenight":
            case "vanight":
                if (isDefined(args[1]))
                {
                    if(player.nightfix == 0)
                    {
                        player iPrintln("Execute the command .night on");
                    }
                    else{
                        i = Float(args[1]);
                        if(i >= 4.5 && i <= 10)
                        {
                            player iPrintln("The darkness has been adjusted " + i );
                            player.night_mode_darkness = i;
                            player apply_night_vision_exposure( i );
                        }
                        else
                        {
                            player iPrintln("The valid configuration is from 4.5 to 10");
                        }
                    }
                }
                break;
            case "filter":
                if(isDefined(args[1]))
                {
                    if(player.nightfix > 0 && player.nightfix <= 1)
                    {
                        i = int(args[1]);
                        if(i >=0 && i <= 35)
                        {
                            player thread night_mode_toggle(i);
                        }
                        else
                        {
                            player iPrintln("Available filters from 0 to 35");
                        }
                    }
                }
                break;
            case "night":
                if(isDefined(args[1]))
                {
                    if(args[1] == "d" || args[1] == "disable")
                    {
                        player thread disable_night_mode();
                        self.nightfix = 2;
                    }
                    else if(args[1] == "on")
                    {

                        self.nightfix = 0;
                        i = 0;
                        player thread night_mode_toggle(i);
                        self iPrintln("Night mode activated");
                    }
                }
                break;
            case "fog":
                
                break;
            case "command":
                
                break;
            case "menu":
                
                player thread open_menu_allow_chat();
                break;

            case "help":
                player iPrintln("^5Cmds: ^7.fov <65-120> | .third | .shield | .god | .ammo | .noclip | .notarget | .tp | .round <n> | .points <n> | .killall | .bot");
                break;

            case "fov":
                if (isDefined(args[1]))
                {
                    fv = int(args[1]);
                    if (fv < 65) fv = 65;
                    if (fv > 120) fv = 120;
                    player scripts\zm\funciones\funciones_player::apply_player_fov(fv);
                    player iPrintln("^2FOV: ^5" + fv);
                }
                break;

            case "third":
                player thread scripts\zm\funciones\funciones_player::ThirdPerson();
                break;

            case "shield":
                player thread scripts\zm\funciones\funciones_player::repair_riot_shield();
                break;

            case "god":
                if (player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked))
                {
                    if (!isDefined(player.godmode_enabled)) player.godmode_enabled = false;
                    player.godmode_enabled = !player.godmode_enabled;
                    if (player.godmode_enabled) { player enableInvulnerability(); player iPrintln("^2God Mode ON"); }
                    else                        { player disableInvulnerability(); player iPrintln("^1God Mode OFF"); }
                }
                break;

            case "ammo":
                if (player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked))
                {
                    w = player getCurrentWeapon();
                    if (isDefined(w) && w != "" && w != "none")
                    {
                        player giveMaxAmmo(w);
                        player setWeaponAmmoClip(w, weaponClipSize(w));
                        player iPrintln("^2Ammo refilled");
                    }
                }
                break;

            case "noclip":
                if (player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked))
                    player thread scripts\zm\funciones\funciones_player::toggle_free_camera();
                break;

            case "notarget":
                if (player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked))
                    player thread scripts\zm\funciones\funciones_player::toggle_notarget();
                break;

            case "tp":
                if (player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked))
                {
                    st = player getEye();
                    fw = anglesToForward(player getPlayerAngles());
                    tr = bulletTrace(st, st + (fw[0] * 2500, fw[1] * 2500, fw[2] * 2500), false, player);
                    player setOrigin(tr["position"] + (0, 0, 12));
                }
                break;

            case "round":
                if ((player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked)) && isDefined(args[1]))
                {
                    r = int(args[1]);
                    if (r >= 1 && r <= 255)
                    {
                        level.round_number = r - 1;
                        player thread scripts\zm\funciones\funciones_zombies::kill_all_zombies();
                        player iPrintln("^2Round -> ^5" + r);
                    }
                }
                break;

            case "points":
                if ((player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked)) && isDefined(args[1]))
                {
                    pts = int(args[1]);
                    if (pts > 0 && pts <= 1000000)
                    {
                        player.score += pts;
                        player iPrintln("^2+" + pts + " points");
                    }
                }
                break;

            case "killall":
                if (player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked))
                    player thread scripts\zm\funciones\funciones_zombies::kill_all_zombies();
                break;

            case "bot":
                if (player isHost() || (isDefined(player.developer_unlocked) && player.developer_unlocked))
                    player thread scripts\zm\funciones\funciones_bots::spawn_bot_action(false);
                break;

            }
        }
        wait 0.25;
    }
}


open_menu_allow_chat()
{
    self endon("disconnect");
    level endon("end_game");

    
    if (isDefined(self.menu_toggle_in_progress) && self.menu_toggle_in_progress)
        return;

    self.menu_toggle_in_progress = true;

    if (isDefined(self.menu_open) && self.menu_open)
    {
        self thread scripts\zm\menu::close_all_menus();
        self.open = 0;
        self.menu_open = false;
    }
    else
    {
        self notify("destroy_all_menus");
        wait 0.2;
        self.menu_open = true;
        self.open = 1;
        self thread scripts\zm\menu::open_main_menu();
    }

    wait 0.5; 
    self.menu_toggle_in_progress = false;
}
