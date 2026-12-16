
#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm\_hud_util;


init()
{
    
    level.menu_open_sounds = [];
    level.menu_open_sounds[0] = "Sin Sonido";                    
    level.menu_open_sounds[1] = "fly_rgunmk2_magin";             
    level.menu_open_sounds[2] = "fly_1911_slide_forward";        
    level.menu_open_sounds[3] = "fly_1911_mag_in";               
    level.menu_open_sounds[4] = "fly_assault_reload_npc_mag_in"; 

    
    level.menu_close_sounds = [];
    level.menu_close_sounds[0] = "Sin Sonido";                   
    level.menu_close_sounds[1] = "fly_rgunmk2_magout";           
    level.menu_close_sounds[2] = "fly_1911_slide_back";          
    level.menu_close_sounds[3] = "fly_1911_mag_out";             
    level.menu_close_sounds[4] = "fly_assault_reload_npc_mag_out"; 
    level.menu_close_sounds[5] = "fly_beretta93r_slide_back";     

    
    level.menu_scroll_sounds = [];
    level.menu_scroll_sounds[0] = "Sin Sonido";
    level.menu_scroll_sounds[1] = "uin_main_nav";
    level.menu_scroll_sounds[2] = "fly_1911_slide_back";
    level.menu_scroll_sounds[3] = "fly_1911_mag_in";
    level.menu_scroll_sounds[4] = "fly_beretta93r_hammer";
    level.menu_scroll_sounds[5] = "cac_grid_nav";
    level.menu_scroll_sounds[6] = "uin_loadout_nav";         


    level.menu_select_sounds = [];
    level.menu_select_sounds[0] = "Sin Sonido";
    level.menu_select_sounds[1] = "fly_1911_mag_out";
    level.menu_select_sounds[2] = "fly_beretta93r_hammer";
    level.menu_select_sounds[3] = "cac_grid_equip_item";

    level.menu_cancel_sounds = [];
    level.menu_cancel_sounds[0] = "Sin Sonido";
    level.menu_cancel_sounds[1] = "cac_screen_fade";
    level.menu_cancel_sounds[2] = "fly_equipment_pickup_plr";
    level.menu_cancel_sounds[3] = "cac_screen_hpan";
}


play_menu_open_sound(player)
{
    if (!isDefined(player.menu_open_sound_index))
        player.menu_open_sound_index = 1; 

    if (player.menu_open_sound_index > 0)
    {
        sound_alias = level.menu_open_sounds[player.menu_open_sound_index];
        if (isDefined(sound_alias) && sound_alias != "Sin Sonido")
        {
            player playLocalSound(sound_alias);
        }
    }
}


play_menu_scroll_sound(player)
{
    
    current_time = getTime();
    if (isDefined(player.last_scroll_sound_time) && (current_time - player.last_scroll_sound_time) < 100)
        return;

    player.last_scroll_sound_time = current_time;

    if (!isDefined(player.menu_scroll_sound_index))
        player.menu_scroll_sound_index = 1; 

    if (player.menu_scroll_sound_index > 0)
    {
        sound_alias = level.menu_scroll_sounds[player.menu_scroll_sound_index];
        if (isDefined(sound_alias) && sound_alias != "Sin Sonido")
        {
            player playLocalSound(sound_alias);
        }
    }
}


play_menu_select_sound(player)
{
    if (!isDefined(player.menu_select_sound_index))
        player.menu_select_sound_index = 1; 

    if (player.menu_select_sound_index > 0)
    {
        sound_alias = level.menu_select_sounds[player.menu_select_sound_index];
        if (isDefined(sound_alias) && sound_alias != "Sin Sonido")
        {
            player playLocalSound(sound_alias);
        }
    }
}


play_menu_close_sound(player)
{
    if (!isDefined(player.menu_close_sound_index))
        player.menu_close_sound_index = 1; 

    if (player.menu_close_sound_index > 0)
    {
        sound_alias = level.menu_close_sounds[player.menu_close_sound_index];
        if (isDefined(sound_alias) && sound_alias != "Sin Sonido")
        {
            player playLocalSound(sound_alias);
        }
    }
}






get_menu_open_sound_name(sound_index, lang_index)
{
    if (!isDefined(sound_index)) sound_index = 0;
    if (!isDefined(lang_index)) lang_index = 0;
    if (sound_index == 0) return scripts\zm\lang\lang::tr_lang("snd_none", lang_index);
    if (sound_index >= 1 && sound_index <= 4) return scripts\zm\lang\lang::tr_lang("snd_open_" + sound_index, lang_index);
    return level.menu_open_sounds[sound_index];
}


get_menu_close_sound_name(sound_index, lang_index)
{
    if (!isDefined(sound_index)) sound_index = 0;
    if (!isDefined(lang_index)) lang_index = 0;
    if (sound_index == 0) return scripts\zm\lang\lang::tr_lang("snd_none", lang_index);
    if (sound_index >= 1 && sound_index <= 5) return scripts\zm\lang\lang::tr_lang("snd_close_" + sound_index, lang_index);
    return level.menu_close_sounds[sound_index];
}


change_menu_open_sound(player, new_sound_index)
{
    player.menu_open_sound_index = new_sound_index;
}


change_menu_close_sound(player, new_sound_index)
{
    player.menu_close_sound_index = new_sound_index;
}


get_menu_scroll_sound_name(sound_index, lang_index)
{
    if (!isDefined(sound_index)) sound_index = 0;
    if (!isDefined(lang_index)) lang_index = 0;
    if (sound_index == 0) return scripts\zm\lang\lang::tr_lang("snd_none", lang_index);
    if (sound_index >= 1 && sound_index <= 4) return scripts\zm\lang\lang::tr_lang("snd_scroll_" + sound_index, lang_index);
    if (sound_index == 5) return "Grid Nav";
    if (sound_index == 6) return "Loadout Nav";
    return level.menu_scroll_sounds[sound_index];
}


get_menu_select_sound_name(sound_index, lang_index)
{
    if (!isDefined(sound_index)) sound_index = 0;
    if (!isDefined(lang_index)) lang_index = 0;
    if (sound_index == 0) return scripts\zm\lang\lang::tr_lang("snd_none", lang_index);
    if (sound_index == 1) return scripts\zm\lang\lang::tr_lang("snd_sel_1", lang_index);
    if (sound_index == 3) return "Equip Item";
    return level.menu_select_sounds[sound_index];
}


change_menu_scroll_sound(player, new_sound_index)
{
    player.menu_scroll_sound_index = new_sound_index;
}


change_menu_select_sound(player, new_sound_index)
{
    player.menu_select_sound_index = new_sound_index;
}



play_menu_cancel_sound(player)
{
    if (!isDefined(player.menu_cancel_sound_index))
        player.menu_cancel_sound_index = 1; 

    if (player.menu_cancel_sound_index > 0)
    {
        sound_alias = level.menu_cancel_sounds[player.menu_cancel_sound_index];
        if (isDefined(sound_alias) && sound_alias != "Sin Sonido")
        {
            player playLocalSound(sound_alias);
        }
    }
}


get_menu_cancel_sound_name(index, lang)
{
    if (index >= 0 && index < level.menu_cancel_sounds.size)
    {
        if (index == 0) return scripts\zm\lang\lang::tr_lang("snd_none", lang);
        if (index >= 1 && index <= 3) return scripts\zm\lang\lang::tr_lang("snd_can_" + index, lang);
        return level.menu_cancel_sounds[index];
    }
    return scripts\zm\lang\lang::tr_lang("st_unknown", lang);
}


change_menu_cancel_sound(player, new_sound_index)
{
    player.menu_cancel_sound_index = new_sound_index;
}
