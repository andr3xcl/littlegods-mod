#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm\_hud_util;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\zombies\_zm;
#include maps\mp\zombies\_zm_perks;
#include maps\mp\zombies\_zm_powerups;
#include maps\mp\gametypes_zm\spawnlogic;
#include maps\mp\gametypes_zm\_hostmigration;


onPlayerSay()
{
    level endon("end_game");
    prefix = "#";
    for (;;)
    {
        level waittill("say", message, player);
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
            case "vn":
                if (isDefined(args[1]))
                {
                    if(player.nightfix == 0)
                    {
                        player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("EXECUTE_NIGHT_ON"));
                    }
                    else{
                        i = Float(args[1]);
                        if(i >= 4.5 && i <= 10)
                        {
                            player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("DARKNESS_ADJUSTED") + i );
                            player setclientdvar("r_exposureValue", i);
                            
                            
                            player.nm_state = "enabled";
                            player.nm_value = i;
                            player scripts\zm\night_mode\night_mode_core::save_night_mode_config();
                        }
                        else
                        {
                            player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("VALID_CONFIG_RANGE"));
                        }
                    }
                }
                break;
            case "filter":
            case "fl":
            case "f":
                if(isDefined(args[1]))
                {
                    if(player.nightfix > 0 && player.nightfix <= 1)
                    {
                        i = int(args[1]);
                        if(i >=0 && i <= 36)
                        {
                            player thread scripts\zm\night_mode\night_mode_core::night_mode_toggle(i);
                            if (i == 36) {
                                player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("DYNAMIC_MODE"));
                            } else {
                                player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("FILTER_ACTIVATED") + i);
                            }
                        }
                        else
                        {
                            player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("AVAILABLE_FILTERS"));
                        }
                    }
                }
                break;
            case "night":
            case "ng":
            case "n":
                if(isDefined(args[1]))
                {
                    if(args[1] == "d" || args[1] == "disable")
                    {
                        player thread scripts\zm\night_mode\night_mode_core::disable_night_mode();
                        
                        player.nightfix = 2;
                    }
                    else if(args[1] == "on")
                    {

                        player.nightfix = 0;
                        i = 0;
                        player thread scripts\zm\night_mode\night_mode_core::night_mode_toggle(i);
                        
                        player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("NIGHT_MODE_ACTIVATED"));
                    }
                }
                break;
            case "fog":
            case "fg":
            case "f":
                player thread scripts\zm\night_mode\night_mode_core::fog();
                break;
            case "command":
            case "cd":
            case "c":
                player thread helpcommand();
                break;
            case "lang":
            case "l":
                if(isDefined(args[1]))
                {
                    i = int(args[1]);
                    if(i >= 1 && i <= 3)
                    {
                        player.langLE = i;
                        switch(i)
                        {
                            case 1:
                                player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("LANG_SET_ENGLISH"));
                                break;
                            case 2:
                                player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("LANG_SET_SPANISH"));
                                break;
                            case 3:
                                player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("LANG_SET_PORTUGUESE"));
                                break;
                        }
                        player iPrintln("Language set to: " + player.langLE);
                    }
                    else
                    {
                        player iPrintln(player scripts\zm\night_mode\night_mode_core::getLangText("AVAILABLE_LANGUAGES"));
                    }
                }
                break;
            }
        }
    }
}

helpcommand()
{
    if(self.definido_comandos == 1)
    {
        self iPrintln(self scripts\zm\night_mode\night_mode_core::getLangText("WAIT_COMMANDS"));
    }
    else if(self.definido_comandos == 0)
    {
        
        self.definido_comandos = 1;
        
        hud = scripts\zm\night_mode\night_mode_core::create_simple_hud_element();hud.x = 0.1;hud.y = 0.1; hud.fontScale = 1; 

        help_text = self scripts\zm\night_mode\night_mode_core::getLangText("HELP_COMMAND_TITLE") + "\n" +
                     self scripts\zm\night_mode\night_mode_core::getLangText("HELP_NIGHT_ON") + "\n" +
                     self scripts\zm\night_mode\night_mode_core::getLangText("HELP_NIGHT_DISABLE") + "\n" +
                     self scripts\zm\night_mode\night_mode_core::getLangText("HELP_FILTER") + "\n" +
                     self scripts\zm\night_mode\night_mode_core::getLangText("HELP_VALUE_NIGHT");
        hud setText(help_text);
        wait(10);
        help_text2 = self scripts\zm\night_mode\night_mode_core::getLangText("HELP_FOG") + "\n" +
                    self scripts\zm\night_mode\night_mode_core::getLangText("HELP_LANG");
        hud setText(help_text2);
        wait(5);
    
        hud destroy();
        self.definido_comandos = 0;
    } 

}

