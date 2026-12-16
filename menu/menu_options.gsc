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

open_night_mode_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    
    title = scripts\zm\lang\lang::tr("mo_24", self);
    menu = create_menu(title, self);
    menu.parent_menu = "mods_littlegods"; 
    
    
    if (!isDefined(self.night_mode_darkness) || self.night_mode_darkness < 4.5)
        self.night_mode_darkness = 4.5;

    if (!isDefined(self.night_mode_filter))
        self.night_mode_filter = 0;

    if (!isDefined(self.night_mode_enabled))
        self.night_mode_enabled = false;

    
    status = self.night_mode_enabled ? "ON" : "OFF";
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_35", self) + status, ::toggle_night_mode);
    
    
    filter_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m82", self) + self.night_mode_filter, ::cycle_night_filter);
    filter_item.item.alpha = self.night_mode_enabled ? 1 : 0;
    
    
    darkness_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m83", self) + self.night_mode_darkness, ::cycle_night_darkness);
    darkness_item.item.alpha = self.night_mode_enabled ? 1 : 0;
    
    
    
    fog_status = self.fog_enabled ? "ON" : "OFF";
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m84", self) + fog_status, ::toggle_fog);
    
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("map_save_config", self), ::save_nightmode_configuration);
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    
    show_menu(menu);

    
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);
    
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.selected))
    {
        menu.selected = self.menu_current.selected;
        
        for (i = 0; i < menu.items.size; i++)
        {
            if (i == menu.selected)
                menu.items[i].item.color = (1, 1, 1); 
            else
                menu.items[i].item.color = menu.inactive_color;
        }
    }
    
    self thread menu_control(menu);
}

open_healthbar_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    
    
    self notify("destroy_current_menu");
    wait 0.1;
    
    
    title = scripts\zm\lang\lang::tr("mo_25", self);
    menu = create_menu(title, self);
    menu.parent_menu = "mods_littlegods"; 
    
    
    borders_active = (self.edge_animation_style_index > 0);
    legacy_mods_active = are_legacy_mods_active();
    
    
    status = self.healthbar_enabled ? "ON" : "OFF";
    
    status_item = add_menu_item(menu, scripts\zm\lang\lang::tr("ma_35", self) + status, ::toggle_healthbar);
    
    
    if ((borders_active && !self.healthbar_enabled) || (legacy_mods_active && !self.healthbar_enabled))
    {
        status_item.item.color = (1, 0.2, 0.2); 
    }
    
    
    if (self.healthbar_position == "left")
        pos_text = scripts\zm\lang\lang::tr("mo_67", self);
    else if (self.healthbar_position == "top_left")
        pos_text = scripts\zm\lang\lang::tr("mo_55", self);
    else if (self.healthbar_position == "top")
        pos_text = scripts\zm\lang\lang::tr("mo_68", self);
    else
        pos_text = scripts\zm\lang\lang::tr("mo_69", self);
    pos_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_57", self) + pos_text, ::cycle_healthbar_position);
    pos_item.item.alpha = self.healthbar_enabled ? 1 : 0;

    shader_item = add_menu_item(menu, scripts\zm\lang\lang::tr("ma_57", self) + (self.healthbar_shader ? "ON" : "OFF"), ::toggle_healthbar_shader);
    shader_item.item.alpha = self.healthbar_enabled ? 1 : 0;

    width_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_64", self) + self.healthbar_width, ::cycle_healthbar_width);
    width_item.item.alpha = self.healthbar_enabled ? 1 : 0;

    height_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_65", self) + self.healthbar_height, ::cycle_healthbar_height);
    height_item.item.alpha = self.healthbar_enabled ? 1 : 0;

    font_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_63", self) + self.healthbar_font_scale, ::cycle_healthbar_font_scale);
    font_item.item.alpha = self.healthbar_enabled ? 1 : 0;

    zombie_status = is_true(self.healthbar_zombie_bar_enabled) ? "ON" : "OFF";
    zombie_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m85", self) + zombie_status, ::toggle_healthbar_zombie_bar);
    zombie_item.item.alpha = self.healthbar_enabled ? 1 : 0;

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    
    show_menu(menu);

    
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);
    
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.selected))
    {
        menu.selected = self.menu_current.selected;
        
        for (i = 0; i < menu.items.size; i++)
        {
            if (i == menu.selected)
                menu.items[i].item.color = (1, 1, 1); 
            else if ((borders_active && !self.healthbar_enabled && i == 0) || 
                    (legacy_mods_active && !self.healthbar_enabled && i == 0)) 
                menu.items[i].item.color = (1, 0.2, 0.2); 
            else
                menu.items[i].item.color = menu.inactive_color;
        }
    }
    
    self thread menu_control(menu);
}




cycle_menu_color()
{
    
    return;
}

cycle_night_filter()
{
    
    self.night_mode_filter += 1;
    if (self.night_mode_filter > 35)
        self.night_mode_filter = 0;
    
    
    self thread night_mode_toggle(self.night_mode_filter);
    
    
    if (isDefined(self.menu_current))
    {
        
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_night_filter)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_9", self.night_mode_filter, self));
                break;
            }
        }
    }
    
    wait 0.2;
}


cycle_night_darkness()
{
    
    if (isDefined(self.is_cycling_darkness))
    {
        wait 0.1;
        return;
    }
    
    self.is_cycling_darkness = true;
    
    
    
    if (!isDefined(self.night_mode_darkness) || self.night_mode_darkness < 4.5)
        self.night_mode_darkness = 4.5;
    
    self.night_mode_darkness += 0.5;
    
    
    if (self.night_mode_darkness > 10)
        self.night_mode_darkness = 4.5;
    
    
    self setclientdvar("r_exposureValue", self.night_mode_darkness);
    
    
    if (isDefined(self.menu_current))
    {
        
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_night_darkness)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_10", self.night_mode_darkness, self));
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_cycling_darkness = undefined;
}


cycle_healthbar_position()
{

    
    if (self.healthbar_position == "right")
        self.healthbar_position = "left";
    else if (self.healthbar_position == "left")
        self.healthbar_position = "top_left";
    else if (self.healthbar_position == "top_left")
        self.healthbar_position = "top";
    else
        self.healthbar_position = "right"; 
    
    
    if (self.healthbar_enabled)
    {
        self thread bar_funtion_and_toogle(0);
    }
    
    
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_healthbar_position)
            {
                if (self.healthbar_position == "left")
                pos_text = scripts\zm\lang\lang::tr("mo_67", self);
                else if (self.healthbar_position == "top_left")
                pos_text = scripts\zm\lang\lang::tr("mo_55", self);
                else if (self.healthbar_position == "top")
                pos_text = scripts\zm\lang\lang::tr("mo_68", self);
                else
                pos_text = scripts\zm\lang\lang::tr("mo_69", self);
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_70", pos_text, self));
                break;
            }
        }
    }
    
    wait 0.2;
}

cycle_healthbar_font_scale()
{
    if (!isDefined(self.healthbar_font_scale))
        self.healthbar_font_scale = 1.1;

    self.healthbar_font_scale += 0.1;
    if (self.healthbar_font_scale > 1.35) 
        self.healthbar_font_scale = 1.0;

    if (self.healthbar_enabled)
        self thread bar_funtion_and_toogle(0);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_healthbar_font_scale)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_63", self) + self.healthbar_font_scale);
                break;
            }
        }
    }
}

cycle_healthbar_width()
{
    if (!isDefined(self.healthbar_width))
        self.healthbar_width = 100;

    self.healthbar_width += 10;
    if (self.healthbar_width > 120)
        self.healthbar_width = 50;

    if (self.healthbar_enabled)
        self thread bar_funtion_and_toogle(0);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_healthbar_width)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_64", self) + self.healthbar_width);
                break;
            }
        }
    }
}

cycle_healthbar_height()
{
    if (!isDefined(self.healthbar_height))
        self.healthbar_height = 2;

    self.healthbar_height += 1;
    if (self.healthbar_height > 4)
        self.healthbar_height = 1;

    if (self.healthbar_enabled)
        self thread bar_funtion_and_toogle(0);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_healthbar_height)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_65", self) + self.healthbar_height);
                break;
            }
        }
    }
}

open_language_selection_menu(source_menu)
{
    self endon("disconnect");
    self endon("destroy_all_menus");
    self notify("destroy_current_menu");
    wait 0.1;

    self.lang_menu_source = source_menu;

    title = "LANGUAGE / IDIOMA";
    menu = create_menu(title, self);
    if (isDefined(source_menu) && source_menu == "account")
        menu.parent_menu = "account";

    cnt = scripts\zm\lang\lang::get_lang_count();
    for (i = 0; i < cnt; i++)
    {
        lname = scripts\zm\lang\lang::get_lang_name_by_index(i);
        if (isDefined(source_menu) && isDefined(self.langLEN) && self.langLEN == i)
            lname = "^2" + lname + " ^7[OK]";
        add_menu_item(menu, lname, ::toggle_language_specific, i);
    }

    if (isDefined(source_menu) && source_menu == "account")
        add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_account_menu);

    show_menu(menu);
    if (isDefined(self.font_position_index))
        menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);
    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        if (isDefined(menu.items) && menu.items.size > 0)
            menu.items[menu.selected].item.color = (1, 1, 1);
    }
    self thread menu_control(menu);
}

toggle_language_specific(lang_index)
{
    self.langLEN = lang_index;
    self.language_defined = true;

    scripts\zm\sqllocal::save_language_only(self);

    self iPrintLnBold(scripts\zm\lang\lang::tr("lang_set_msg", self));

    src = self.lang_menu_source;
    self.lang_menu_source = undefined;

    wait 0.5;
    if (isDefined(src) && src == "account")
        self thread open_account_menu();
    else
        self thread open_main_menu();
}


update_settings_menu_texts()
{
    
    if (!isDefined(self.menu_current) || !isDefined(self.menu_current.title))
        return;

    
    menu_title = self.menu_current.title;
    if (menu_title != "CONFIGURACIÓN" && menu_title != "SETTINGS")
        return;

    
    new_title = scripts\zm\lang\lang::tr("mo_26", self);
    self.menu_current.title = new_title;

    
    if (isDefined(self.menu_current.title_text))
    {
        self.menu_current.title_text setTextUnlimited(new_title);
    }

    
    if (isDefined(self.menu_current.title_shadow))
    {
        self.menu_current.title_shadow setTextUnlimited(new_title);
    }

    
    
    if (isDefined(self.menu_current.items[0]))
    {
        lang = scripts\zm\lang\lang::tr(scripts\zm\lang\lang::tr("mo_m86", self), self);
        self.menu_current.items[0].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m87", self) + lang);
    }

    
    if (isDefined(self.menu_current.items[1]))
    {
        styleName = get_style_name(self.menu_style_index, self.langLEN);
        count_str = " (" + (self.menu_style_index + 1) + "/" + level.menu_styles.size + ")";
        self.menu_current.items[1].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m88", self) + styleName + count_str);
    }

    
    if (isDefined(self.menu_current.items[2]))
    {
        selectorStyleName = scripts\zm\style\style_selector::get_selector_style_name(self.selector_style_index, self.langLEN);
        count_str = " (" + (self.selector_style_index + 1) + "/" + level.selector_styles.size + ")";
        self.menu_current.items[2].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m89", self) + selectorStyleName + count_str);
    }

    
    if (isDefined(self.menu_current.items[3]))
    {
        fontPositionName = scripts\zm\style\style_font_position::get_font_position_name(self.font_position_index, self.langLEN);
        self.menu_current.items[3].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m90", self) + fontPositionName);
    }

    
    if (isDefined(self.menu_current.items[4]))
    {
        edgeAnimStyleName = scripts\zm\style\style_edge_animation::get_edge_animation_style_name(self.edge_animation_style_index, self.langLEN);
        self.menu_current.items[4].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m91", self) + edgeAnimStyleName);
    }

    
    if (isDefined(self.menu_current.items[5]))
    {
        fontAnimName = scripts\zm\style\style_font_animation::get_font_animation_name(self.font_animation_index, self.langLEN);
        self.menu_current.items[5].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m92", self) + fontAnimName);
    }

    
    if (isDefined(self.menu_current.items[6]))
    {
        transparencyName = scripts\zm\style\style_transparecy::get_transparency_name(self.transparency_index, self.langLEN);
        self.menu_current.items[6].item setTextUnlimited(transparencyName);
    }

    
    if (isDefined(self.menu_current.items[7]))
    {
        glow_status = self.menu_glow_enabled ? "ON" : "OFF";
        self.menu_current.items[7].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m93", self) + glow_status);
    }

    if (isDefined(self.menu_current.items[8]))
    {
        self.menu_current.items[8].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m94", self));
    }

    if (isDefined(self.menu_current.items[9]))
    {
        self.menu_current.items[9].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m95", self));
    }

    if (isDefined(self.menu_current.items[10]))
    {
        self.menu_current.items[10].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m96", self));
    }

    if (isDefined(self.menu_current.items[11]))
    {
        self.menu_current.items[11].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m97", self));
    }

    if (isDefined(self.menu_current.items[12]))
    {
        self.menu_current.items[12].item setTextUnlimited(scripts\zm\lang\lang::tr("map_save_config", self));
    }

    if (isDefined(self.menu_current.items[13]))
        self.menu_current.items[13].item setTextUnlimited(scripts\zm\lang\lang::tr("back", self));
    if (isDefined(self.menu_current.items[14]))
        self.menu_current.items[14].item setTextUnlimited(scripts\zm\lang\lang::tr("menu_item_close", self));
}


open_settings_menu(is_returning, state_page)
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;
    
    
    if (!isDefined(state_page)) state_page = 0;
    
    title = scripts\zm\lang\lang::tr("mo_26", self);
    menu = create_menu(title, self);
    menu.parent_menu = "account"; 
    
    
    godmode_enabled = self.godmode_enabled;
    
    
    if(!isDefined(self.target_round))
        self.target_round = level.round_number;
    
    
    if(!isDefined(self.font_position_index))
        self.font_position_index = 0;

    
    if(!isDefined(self.selector_style_index))
        self.selector_style_index = 14;

    
    if(!isDefined(self.font_animation_index))
        self.font_animation_index = 5;

    if(!isDefined(self.transparency_index))
        self.transparency_index = 0;

    
    if(!isDefined(self.menu_open_sound_index))
        self.menu_open_sound_index = 1; 

    if(!isDefined(self.menu_close_sound_index))
        self.menu_close_sound_index = 1; 

    if(!isDefined(self.menu_scroll_sound_index))
        self.menu_scroll_sound_index = 1; 

    if(!isDefined(self.menu_select_sound_index))
        self.menu_select_sound_index = 2;

    if(!isDefined(self.menu_cancel_sound_index))
        self.menu_cancel_sound_index = 1; 

    
    if(!isDefined(self.menu_select_button_index))
        self.menu_select_button_index = 0; 

    if(!isDefined(self.menu_down_button_index))
        self.menu_down_button_index = 0; 

    if(!isDefined(self.menu_up_button_index))
        self.menu_up_button_index = 0; 

    if(!isDefined(self.menu_cancel_button_index))
        self.menu_cancel_button_index = 1; 


    
    if (state_page == 0)
    {
        
        
        
        styleName = get_style_name(self.menu_style_index, self.langLEN);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m88", self) + styleName, ::cycle_menu_style);
        
        selectorStyleName = scripts\zm\style\style_selector::get_selector_style_name(self.selector_style_index, self.langLEN);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m89", self) + selectorStyleName, ::cycle_selector_style);
        
        fontPositionName = scripts\zm\style\style_font_position::get_font_position_name(self.font_position_index, self.langLEN);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m90", self) + fontPositionName, scripts\zm\style\style_font_position::cycle_font_position);
        
        edgeAnimStyleName = scripts\zm\style\style_edge_animation::get_edge_animation_style_name(self.edge_animation_style_index, self.langLEN);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m91", self) + edgeAnimStyleName, ::cycle_edge_animation_style);

        fontAnimName = scripts\zm\style\style_font_animation::get_font_animation_name(self.font_animation_index, self.langLEN);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m92", self) + fontAnimName, ::cycle_font_animation);
        
        transparencyName = scripts\zm\style\style_transparecy::get_transparency_name(self.transparency_index, self.langLEN);
        add_menu_item(menu, transparencyName, ::cycle_transparency);
        
        
        
        
        
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m98", self), ::open_settings_menu, true, 1);
    }
    else if (state_page == 1)
    {
        
        glow_status = self.menu_glow_enabled ? "ON" : "OFF";
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m93", self) + glow_status, ::toggle_menu_glow);

        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m94", self), ::open_menu_dimensions_settings);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m95", self), ::open_menu_shaders_settings);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m96", self), ::open_menu_controls_settings);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m97", self), ::open_sound_settings_menu);
        
        add_menu_item(menu, scripts\zm\lang\lang::tr("map_save_config", self), ::open_save_profiles_menu);
        
        
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m99", self), ::open_settings_menu, true, 0);
    }

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::menu_go_back);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);
    
    
    show_menu(menu);
    
    
    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        
        
        menu.items[menu.selected].item.color = (1, 1, 1);
    }
    
    self thread menu_control(menu);
}


cycle_transparency()
{
    
    if (isDefined(self.is_cycling_transparency))
    {
        wait 0.1;
        return;
    }
    
    self.is_cycling_transparency = true;
    
    
    self.transparency_index += 1;
    
    
    maxLevels = level.transparency_levels.size;
    if (self.transparency_index >= maxLevels)
        self.transparency_index = 0;
    
    
    if (isDefined(self.menu_current))
    {
        self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);
    }
    
    
    transparencyName = scripts\zm\style\style_transparecy::get_transparency_name(self.transparency_index, self.langLEN);
    
    
    percentage = level.transparency_levels[self.transparency_index];
    
    
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
                    if (self.menu_current.items[i].func == ::cycle_transparency)
              {
                  
                  transparency_text = "";
                  transparency_text = scripts\zm\lang\lang::tr1("mo_66", int(level.transparency_levels[self.transparency_index]), self);
                      
                  self.menu_current.items[i].item setTextUnlimited(transparency_text);
                  break;
              }
        }
    }
    
    wait 0.2;
    self.is_cycling_transparency = undefined;
}

toggle_menu_glow()
{
    self.menu_glow_enabled = !self.menu_glow_enabled;
    
    self iPrintln(scripts\zm\lang\lang::tr(self.menu_glow_enabled ? "mo_glow_on" : "mo_glow_off", self));

    if (isDefined(self.menu_current))
    {
        
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::toggle_menu_glow)
            {
                glow_status = self.menu_glow_enabled ? "ON" : "OFF";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_11", glow_status, self));
                break;
            }
        }

        
        glowAlpha = self.menu_glow_enabled ? 0.1 : 0;

        if (isDefined(self.menu_current.title_text))
        {
            self.menu_current.title_text.glowAlpha = glowAlpha;
            if (self.menu_glow_enabled)
                self.menu_current.title_text.glowColor = (1, 1, 1);
        }

        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (isDefined(self.menu_current.items[i].item))
            {
                self.menu_current.items[i].item.glowAlpha = glowAlpha;
                if (self.menu_glow_enabled)
                {
                    self.menu_current.items[i].item.glowColor = self.menu_current.items[i].item.color;
                }
            }
        }
    }
}


save_menu_configuration()
{
    self thread open_save_profiles_menu(0);
}

open_save_profiles_menu(save_type)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    if (!isDefined(save_type)) save_type = 0;
    
    comp_name = "";
    if (save_type == 1) comp_name = scripts\zm\lang\lang::tr("mo_29", self);
    else if (save_type == 2) comp_name = scripts\zm\lang\lang::tr("mo_30", self);
    
    title = scripts\zm\lang\lang::tr1("mo_82", comp_name, self);
    menu = create_menu(title, self);
    
    if (save_type == 0) menu.parent_menu = "settings";
    else if (save_type == 1) menu.parent_menu = "nightmode";
    else if (save_type == 2) menu.parent_menu = "map";
    
    if (save_type == 0)
    {
        has_active_profile = (isDefined(self.current_profile_name) && self.current_profile_name != "");
        if (has_active_profile)
        {
            add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_83", self.current_profile_name, self), ::do_nothing);
            add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_save_here", self.current_profile_name, self), ::overwrite_profile_action, self.current_profile_name, save_type);
            add_menu_item(menu, scripts\zm\lang\lang::tr("mo_31", self), ::prompt_create_profile, save_type);
            add_menu_item(menu, scripts\zm\lang\lang::tr("mo_32", self), ::save_default_config_action, save_type);
        }
        else
        {
            add_menu_item(menu, scripts\zm\lang\lang::tr("mo_33", self), ::do_nothing);
            add_menu_item(menu, scripts\zm\lang\lang::tr("mo_34", self), ::prompt_create_profile, save_type);
            add_menu_item(menu, scripts\zm\lang\lang::tr("mo_35", self), ::open_overwrite_profile_menu, save_type);
            add_menu_item(menu, scripts\zm\lang\lang::tr("mo_32", self), ::save_default_config_action, save_type);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_36", self), ::open_overwrite_profile_menu, save_type);
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_37", self), ::save_default_config_action, save_type);
    }
    
    if (save_type == 0) add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_settings_menu, true);
    else if (save_type == 1) add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_night_mode_menu, true);
    else if (save_type == 2) add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_map_menu, true);
    
    show_menu(menu);
    self thread menu_control(menu);
}

save_default_config_action(save_type)
{
    success = false;
    if (save_type == 0) success = scripts\zm\sqllocal::save_settings_only(self);
    else if (save_type == 1) success = scripts\zm\sqllocal::save_nightmode_only(self);
    else if (save_type == 2) success = scripts\zm\sqllocal::save_map_only(self);
    
    if (success)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("mo_1", self));
    }
    wait 0.5;
    self thread open_save_profiles_menu(save_type);
}

prompt_create_profile(save_type)
{
    self endon("disconnect");
    self thread close_all_menus();
    
    if (!isDefined(save_type)) save_type = 0;
    
    self iPrintLnBold(scripts\zm\lang\lang::tr("mo_2", self));
        
    self.is_typing_profile_name = true;
    self thread watch_profile_name_chat(save_type);
}

watch_profile_name_chat(save_type)
{
    self endon("disconnect");
    self endon("stop_typing_profile");
    
    if (!isDefined(save_type)) save_type = 0;
    
    while (isDefined(self.is_typing_profile_name) && self.is_typing_profile_name)
    {
        level waittill("say", message, player);
        
        if (player != self)
            continue;
            
        if (!isDefined(message) || message == "")
            continue;
            
        message = trim_string(message);
        if (message == "")
            continue;

        if (toLower(message) == "!cancel" || toLower(message) == "cancel")
        {
            self.is_typing_profile_name = false;
            self iPrintLnBold(scripts\zm\lang\lang::tr("mo_3", self));
            wait 0.3;
            if (save_type == -1) self thread open_manage_profiles_menu();
            else self thread open_save_profiles_menu(save_type);
            return;
        }
            
        success = false;
        is_new_profile = (save_type == 0 || save_type == -1);
        if (is_new_profile) success = scripts\zm\sqllocal::create_clean_menu_profile(self, message);
        else if (save_type == 1) success = scripts\zm\sqllocal::save_menu_profile_selective(self, message, true, true, true); 
        else if (save_type == 2) success = scripts\zm\sqllocal::save_menu_profile_selective(self, message, true, true, true);
        
        if (success)
        {
            if (is_new_profile)
            {
                self iPrintLnBold(scripts\zm\lang\lang::tr1("mo_4", message, self));
            }
            else
            {
                self iPrintLnBold(scripts\zm\lang\lang::tr1("mo_5", message, self));
            }
        }
        
        self.is_typing_profile_name = false;
        wait 0.5;
        if (is_new_profile && success) self thread open_ask_load_new_profile_menu(message, save_type);
        else if (save_type == -1) self thread open_manage_profiles_menu();
        else self thread open_save_profiles_menu(save_type);
        return;
    }
}

open_ask_load_new_profile_menu(profile_name, save_type)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    if (!isDefined(save_type)) save_type = -1;
    
    title = scripts\zm\lang\lang::tr("mo_38", self);
    menu = create_menu(title, self);
    menu.parent_menu = (save_type == -1) ? "manage_profiles" : "save_profiles_" + save_type;
    
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_load_confirm", profile_name, self), ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_39", self), ::load_profile_action, profile_name);
    
    keep_label = "";
    if (isDefined(self.current_profile_name) && self.current_profile_name != "")
        keep_label = scripts\zm\lang\lang::tr1("mo_keep_profile", self.current_profile_name, self);
    else
        keep_label = scripts\zm\lang\lang::tr("mo_40", self);
    
    if (save_type == -1)
        add_menu_item(menu, keep_label, ::open_manage_profiles_menu);
    else
        add_menu_item(menu, keep_label, ::open_save_profiles_menu, save_type);
    
    show_menu(menu);
    self thread menu_control(menu);
}

open_overwrite_profile_menu(save_type)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    if (!isDefined(save_type)) save_type = 0;
    
    title = scripts\zm\lang\lang::tr("mo_41", self);
    menu = create_menu(title, self);
    menu.parent_menu = "save_profiles_" + save_type;
    
    profiles = scripts\zm\sqllocal::get_player_profiles(self);
    
    if (profiles.size > 0)
    {
        foreach (p in profiles)
        {
            add_menu_item(menu, p, ::overwrite_profile_action, p, save_type);
        }
    }
    else
    {
        add_menu_item(menu, scripts\zm\lang\lang::tr("mo_42", self), ::do_nothing);
    }
    
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_save_profiles_menu, save_type);
    
    show_menu(menu);
    self thread menu_control(menu);
}

overwrite_profile_action(profile_name, save_type)
{
    if (!isDefined(save_type)) save_type = 0;
    
    success = false;
    if (save_type == 0) success = scripts\zm\sqllocal::save_menu_profile(self, profile_name);
    else if (save_type == 1) success = scripts\zm\sqllocal::save_menu_profile_selective(self, profile_name, false, true, false);
    else if (save_type == 2) success = scripts\zm\sqllocal::save_menu_profile_selective(self, profile_name, false, false, true);
    
    if (success)
    {
        self.current_profile_name = profile_name;
        self iPrintLnBold(scripts\zm\lang\lang::tr1("mo_6", profile_name, self));
    }
    wait 0.5;
    if (save_type == 0)
        self thread open_after_save_profile_menu(profile_name, save_type);
    else
        self thread open_overwrite_profile_menu(save_type);
}

open_after_save_profile_menu(profile_name, save_type)
{
    self endon("disconnect");
    self notify("destroy_current_menu");
    wait 0.1;
    
    if (!isDefined(save_type)) save_type = 0;
    
    title = scripts\zm\lang\lang::tr("mo_43", self);
    menu = create_menu(title, self);
    menu.parent_menu = "save_profiles_" + save_type;
    
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_84", profile_name, self), ::do_nothing);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_44", self), ::load_profile_action, profile_name);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_45", self), ::open_save_profiles_menu, save_type);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_46", self), ::open_account_menu);
    
    show_menu(menu);
    self thread menu_control(menu);
}

save_nightmode_configuration()
{
    self thread open_save_profiles_menu(1);
}

save_map_configuration()
{
    self thread open_save_profiles_menu(2);
}


get_menu_color_by_index(index)
{
    
    return (0.4, 0.7, 1); 
}


get_menu_color_name(lang_index)
{
    
    return scripts\zm\lang\lang::tr_lang("col_3", lang_index);
}

cycle_menu_style()
{
    
    if (isDefined(self.is_cycling_menu_style))
    {
        wait 0.1;
        return;
    }
    
    self.is_cycling_menu_style = true;
    
    
    if (isDefined(self.menu_current.rainbow_active) && self.menu_current.rainbow_active)
    {
        stop_rainbow_effect(self.menu_current);
    }
    
    
    self.menu_style_index += 1;
    
    
    maxStyles = level.menu_styles.size;
    if (self.menu_style_index >= maxStyles)
        self.menu_style_index = 0;
    
    
    if (isDefined(self.menu_current))
    {
        
        edge_animation_active = false;
        edge_animation_style_index = 0;
        
        if (isDefined(self.menu_current.edge_animation_active))
            edge_animation_active = self.menu_current.edge_animation_active;
            
        if (isDefined(self.edge_animation_style_index))
            edge_animation_style_index = self.edge_animation_style_index;
            
        
        self.menu_current = apply_menu_style(self.menu_current, self.menu_style_index);
        
        
        self.menu_current = scripts\zm\style\style_menu::apply_custom_dimensions(self.menu_current);
        
        
        self.menu_current = scripts\zm\style\style_shaders_menu::apply_menu_shaders(self.menu_current);
        
        
        if (isDefined(self.transparency_index))
        {
            self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);
        }
        
        if (isDefined(self.selector_style_index))
        {
            self.menu_current = scripts\zm\style\style_selector::apply_selector_style(self.menu_current, self.selector_style_index);
            scripts\zm\style\style_selector::update_selector_visuals(self.menu_current);
            scripts\zm\style\style_selector::update_selector_position(self.menu_current);
        }
        
        
        if (isDefined(self.menu_current.items))
        {
            for (i = 0; i < self.menu_current.items.size; i++)
            {
                if (isDefined(self.menu_current.items[i].item))
                {
                    if (i == self.menu_current.selected)
                        self.menu_current.items[i].item.color = (1, 1, 1);
                    else
                        self.menu_current.items[i].item.color = self.menu_current.inactive_color;

                    if (isDefined(self.menu_glow_enabled) && self.menu_glow_enabled)
                    {
                        self.menu_current.items[i].item.glowColor = self.menu_current.items[i].item.color;
                    }
                }
            }
        }
        
        
        wait 0.05;
        
        
        self.menu_current.height = self.menu_current.header_height + 
                                  (self.menu_current.item_height * self.menu_current.items.size);
        
        
        if (edge_animation_active && edge_animation_style_index > 0)
        {
            
            self.menu_current.edge_animation_style_index = edge_animation_style_index;
            
            
            scripts\zm\style\style_edge_animation::clear_existing_edge_animation(self.menu_current);
            
            
            
            self.menu_current = scripts\zm\style\style_edge_animation::apply_edge_animation(self.menu_current, edge_animation_style_index);
        }
    }
    
    
    styleName = get_style_name(self.menu_style_index, self.langLEN);
    
    
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_style)
            {
                count_str = " (" + (self.menu_style_index + 1) + "/" + level.menu_styles.size + ")";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr2("mo_12", styleName, count_str, self));
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_cycling_menu_style = undefined;
}


cycle_selector_style()
{
    
    if (isDefined(self.is_cycling_selector_style))
    {
        wait 0.1;
        return;
    }
    
    self.is_cycling_selector_style = true;
    
    
    if (isDefined(self.menu_current.selector_effect_active) && self.menu_current.selector_effect_active)
    {
        self.menu_current.selector_effect_active = false;
        self.menu_current notify("stop_selector_effect");
    }
    
    
    self.selector_style_index += 1;
    
    
    maxSelectorStyles = level.selector_styles.size;
    if (self.selector_style_index >= maxSelectorStyles)
        self.selector_style_index = 0;
    
    
    if (isDefined(self.menu_current))
    {
        self.menu_current = scripts\zm\style\style_selector::apply_selector_style(self.menu_current, self.selector_style_index);
        
        
        scripts\zm\style\style_selector::update_selector_visuals(self.menu_current);
        scripts\zm\style\style_selector::update_selector_position(self.menu_current);
    }
    
    
    selectorStyleName = scripts\zm\style\style_selector::get_selector_style_name(self.selector_style_index, self.langLEN);
    
    
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_selector_style)
            {
                count_str = " (" + (self.selector_style_index + 1) + "/" + level.selector_styles.size + ")";
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr2("mo_13", selectorStyleName, count_str, self));
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_cycling_selector_style = undefined;
}


cycle_font_animation()
{
    
    if (isDefined(self.is_cycling_font_animation))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_font_animation = true;

    
    self.font_animation_index += 1;

    
    if (self.font_animation_index >= 8)
        self.font_animation_index = 0;

    
    if (isDefined(self.menu_current))
    {
        scripts\zm\style\style_font_animation::apply_font_animation(self.menu_current, self.font_animation_index);
    }

    
    fontAnimName = scripts\zm\style\style_font_animation::get_font_animation_name(self.font_animation_index, self.langLEN);

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_font_animation)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_14", fontAnimName, self));
                break;
            }
        }
    }

    
    wait 0.2;
    self.is_cycling_font_animation = undefined;
}


open_sound_settings_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    
    self notify("destroy_current_menu");
    wait 0.1;

    
    title = scripts\zm\lang\lang::tr("mo_47", self);
    menu = create_menu(title, self);
    menu.parent_menu = "settings"; 

    
    openSoundName = scripts\zm\playsound::get_menu_open_sound_name(self.menu_open_sound_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_15", openSoundName, self), ::cycle_menu_open_sound);
    closeSoundName = scripts\zm\playsound::get_menu_close_sound_name(self.menu_close_sound_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_16", closeSoundName, self), ::cycle_menu_close_sound);
    scrollSoundName = scripts\zm\playsound::get_menu_scroll_sound_name(self.menu_scroll_sound_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_17", scrollSoundName, self), ::cycle_menu_scroll_sound);
    selectSoundName = scripts\zm\playsound::get_menu_select_sound_name(self.menu_select_sound_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_18", selectSoundName, self), ::cycle_menu_select_sound);
    cancelSoundName = scripts\zm\playsound::get_menu_cancel_sound_name(self.menu_cancel_sound_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_19", cancelSoundName, self), ::cycle_menu_cancel_sound);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_settings_menu);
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


open_menu_controls_settings()
{
    self endon("disconnect");
    self endon("destroy_all_menus");


    self notify("destroy_current_menu");
    wait 0.1;


    title = scripts\zm\lang\lang::tr("mo_48", self);
    menu = create_menu(title, self);
    menu.parent_menu = "settings";


    selectButtonName = get_menu_select_button_name(self.menu_select_button_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_20", selectButtonName, self), ::cycle_menu_select_button);
    downButtonName = get_menu_down_button_name(self.menu_down_button_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_21", downButtonName, self), ::cycle_menu_down_button);
    upButtonName = get_menu_up_button_name(self.menu_up_button_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_22", upButtonName, self), ::cycle_menu_up_button);
    cancelButtonName = get_menu_cancel_button_name(self.menu_cancel_button_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_19", cancelButtonName, self), ::cycle_menu_cancel_button);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_settings_menu);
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


cycle_menu_open_sound()
{
    
    if (isDefined(self.is_cycling_open_sound))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_open_sound = true;

    
    self.menu_open_sound_index += 1;

    
    if (self.menu_open_sound_index >= 5)
        self.menu_open_sound_index = 0;

    
    openSoundName = scripts\zm\playsound::get_menu_open_sound_name(self.menu_open_sound_index, self.langLEN);

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_open_sound)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_15", openSoundName, self));
                break;
            }
        }
    }

    scripts\zm\playsound::change_menu_open_sound(self, self.menu_open_sound_index);

    
    scripts\zm\playsound::play_menu_open_sound(self);

    wait 0.2;
    self.is_cycling_open_sound = undefined;
}


cycle_menu_close_sound()
{
    
    if (isDefined(self.is_cycling_close_sound))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_close_sound = true;

    
    self.menu_close_sound_index += 1;

    
    if (self.menu_close_sound_index >= 6)
        self.menu_close_sound_index = 0;

    
    closeSoundName = scripts\zm\playsound::get_menu_close_sound_name(self.menu_close_sound_index, self.langLEN);

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_close_sound)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_16", closeSoundName, self));
                break;
            }
        }
    }

    scripts\zm\playsound::change_menu_close_sound(self, self.menu_close_sound_index);

    
    scripts\zm\playsound::play_menu_close_sound(self);

    wait 0.2;
    self.is_cycling_close_sound = undefined;
}


cycle_menu_scroll_sound()
{
    
    if (isDefined(self.is_cycling_scroll_sound))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_scroll_sound = true;

    
    self.menu_scroll_sound_index += 1;


    if (self.menu_scroll_sound_index >= 7)
        self.menu_scroll_sound_index = 0;

    
    scrollSoundName = scripts\zm\playsound::get_menu_scroll_sound_name(self.menu_scroll_sound_index, self.langLEN);

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_scroll_sound)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_17", scrollSoundName, self));
                break;
            }
        }
    }

    scripts\zm\playsound::change_menu_scroll_sound(self, self.menu_scroll_sound_index);

    
    scripts\zm\playsound::play_menu_scroll_sound(self);

    wait 0.2;
    self.is_cycling_scroll_sound = undefined;
}



cycle_menu_select_sound()
{
    
    if (isDefined(self.is_cycling_select_sound))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_select_sound = true;

    
    self.menu_select_sound_index += 1;


    if (self.menu_select_sound_index >= 4)
        self.menu_select_sound_index = 0;

    
    selectSoundName = scripts\zm\playsound::get_menu_select_sound_name(self.menu_select_sound_index, self.langLEN);

    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_select_sound)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_18", selectSoundName, self));
                break;
            }
        }
    }

    scripts\zm\playsound::change_menu_select_sound(self, self.menu_select_sound_index);

    
    scripts\zm\playsound::play_menu_select_sound(self);
    wait 0.2;
    self.is_cycling_select_sound = undefined;
}


cycle_menu_cancel_sound()
{

    if (isDefined(self.is_cycling_cancel_sound))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_cancel_sound = true;

    if (!isDefined(self.menu_cancel_sound_index))
        self.menu_cancel_sound_index = 1; 

    self.menu_cancel_sound_index += 1;

    if (self.menu_cancel_sound_index >= level.menu_cancel_sounds.size)
        self.menu_cancel_sound_index = 0;

    cancelSoundName = scripts\zm\playsound::get_menu_cancel_sound_name(self.menu_cancel_sound_index, self.langLEN);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_cancel_sound)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_19", cancelSoundName, self));
                break;
            }
        }
    }

    scripts\zm\playsound::change_menu_cancel_sound(self, self.menu_cancel_sound_index);

    
    scripts\zm\playsound::play_menu_cancel_sound(self);

    wait 0.2;
    self.is_cycling_cancel_sound = undefined;
}


get_menu_select_button_name(index, lang)
{
    if (index >= 0 && index <= 3)
        return scripts\zm\lang\lang::tr_lang("btn_sel_" + index, lang);
    return scripts\zm\lang\lang::tr_lang("btn_unknown", lang);
}


get_menu_down_button_name(index, lang)
{
    if (index >= 0 && index <= 2)
        return scripts\zm\lang\lang::tr_lang("btn_down_" + index, lang);
    return scripts\zm\lang\lang::tr_lang("btn_unknown", lang);
}


get_menu_up_button_name(index, lang)
{
    if (index >= 0 && index <= 2)
        return scripts\zm\lang\lang::tr_lang("btn_up_" + index, lang);
    return scripts\zm\lang\lang::tr_lang("btn_unknown", lang);
}


get_menu_cancel_button_name(index, lang)
{
    if (index >= 0 && index <= 1)
        return scripts\zm\lang\lang::tr_lang("btn_cancel_" + index, lang);
    return scripts\zm\lang\lang::tr_lang("btn_unknown", lang);
}


cycle_menu_select_button()
{
    if (isDefined(self.is_cycling_select_button))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_select_button = true;

    self.menu_select_button_index += 1;

    if (self.menu_select_button_index >= 4)
        self.menu_select_button_index = 0;

    buttonName = get_menu_select_button_name(self.menu_select_button_index, self.langLEN);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_select_button)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_20", buttonName, self));
                break;
            }
        }
    }

    wait 0.2;
    self.is_cycling_select_button = undefined;
}


cycle_menu_down_button()
{
    if (isDefined(self.is_cycling_down_button))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_down_button = true;

    self.menu_down_button_index += 1;

    if (self.menu_down_button_index >= 3)
        self.menu_down_button_index = 0;

    buttonName = get_menu_down_button_name(self.menu_down_button_index, self.langLEN);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_down_button)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_21", buttonName, self));
                break;
            }
        }
    }

    wait 0.2;
    self.is_cycling_down_button = undefined;
}


cycle_menu_up_button()
{
    if (isDefined(self.is_cycling_up_button))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_up_button = true;

    self.menu_up_button_index += 1;

    if (self.menu_up_button_index >= 3)
        self.menu_up_button_index = 0;

    buttonName = get_menu_up_button_name(self.menu_up_button_index, self.langLEN);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_up_button)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_22", buttonName, self));
                break;
            }
        }
    }

    wait 0.2;
    self.is_cycling_up_button = undefined;
}


cycle_menu_cancel_button()
{
    if (isDefined(self.is_cycling_cancel_button))
    {
        wait 0.1;
        return;
    }

    self.is_cycling_cancel_button = true;

    self.menu_cancel_button_index += 1;

    if (self.menu_cancel_button_index >= 2)
        self.menu_cancel_button_index = 0;

    buttonName = get_menu_cancel_button_name(self.menu_cancel_button_index, self.langLEN);

    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_menu_cancel_button)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_19", buttonName, self));
                break;
            }
        }
    }

    wait 0.2;
    self.is_cycling_cancel_button = undefined;
}


are_legacy_mods_active()
{
    return (level.player_health_display.enabled || level.zombie_health_display.enabled || level.zombie_counter_display.enabled);
}


disable_all_legacy_mods()
{
    legacy_was_active = false;

    if (level.player_health_display.enabled)
    {
        scripts\zm\legacy_mods_performance::lmp_toggle_player_health(self);
        legacy_was_active = true;
    }

    if (level.zombie_health_display.enabled)
    {
        scripts\zm\legacy_mods_performance::lmp_toggle_zombie_health(self);
        legacy_was_active = true;
    }

    if (level.zombie_counter_display.enabled)
    {
        scripts\zm\legacy_mods_performance::lmp_toggle_zombie_counter(self);
        legacy_was_active = true;
    }

    return legacy_was_active;
}


open_performance_mods_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("mo_49", self);
    menu = create_menu(title, self);
    menu.parent_menu = "littlegods";

    
    borders_active = (self.edge_animation_style_index > 0);
    healthbar_active = self.healthbar_enabled;
    legacy_mods_active = are_legacy_mods_active();

    
    player_health_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m100", self), ::open_player_health_config_menu);
    if ((borders_active && !level.player_health_display.enabled) ||
        (healthbar_active && !level.player_health_display.enabled))
    {
        player_health_item.item.color = (1, 0.2, 0.2); 
    }

    
    zombie_health_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m101", self), ::open_zombie_health_config_menu);
    if ((borders_active && !level.zombie_health_display.enabled) ||
        (healthbar_active && !level.zombie_health_display.enabled))
    {
        zombie_health_item.item.color = (1, 0.2, 0.2); 
    }

    
    zombie_counter_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m102", self), ::open_zombie_counter_config_menu);
    if ((borders_active && !level.zombie_counter_display.enabled) ||
        (healthbar_active && !level.zombie_counter_display.enabled))
    {
        zombie_counter_item.item.color = (1, 0.2, 0.2); 
    }

    
    mode_text = (level.legacy_display_mode == "littlegods") ? "LITTLEGODS" : "CLASSIC";
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_54", self) + mode_text, ::cycle_legacy_display_mode);

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_mods_littlegods_menu);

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


open_player_health_config_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("mo_50", self);
    menu = create_menu(title, self);
    menu.parent_menu = "performance_mods";

    
    status = level.player_health_display.enabled ? "ON" : "OFF";
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_35", self) + status, ::toggle_player_health_display);

    
    screen_width = 640; 
    right_margin = 10;  
    top_right_x = screen_width - right_margin;

    if (level.player_health_display.x == 10 && level.player_health_display.y == 50)
        pos_text = scripts\zm\lang\lang::tr("mo_55", self);
    else if (level.player_health_display.x == top_right_x && level.player_health_display.y == 50)
        pos_text = scripts\zm\lang\lang::tr("mo_56", self);
    else
        pos_text = scripts\zm\lang\lang::tr("mo_55", self); 
    pos_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_57", self) + pos_text, ::cycle_player_health_position);
    pos_item.item.alpha = (level.player_health_display.enabled && level.legacy_display_mode == "littlegods") ? 1 : 0;

    
    if (!isDefined(level.player_health_display.color_index))
        level.player_health_display.color_index = 0;
    color_text = get_color_name_by_index(level.player_health_display.color_index, self.langLEN);
    color_item = add_menu_item(menu, "Color: " + color_text, ::cycle_player_health_color);
    color_item.item.alpha = level.player_health_display.enabled ? 1 : 0;

    
    if (level.player_health_display.alpha == 0.5)
        alpha_text = "50%";
    else if (level.player_health_display.alpha == 0.75)
        alpha_text = "75%";
    else if (level.player_health_display.alpha == 1.0)
        alpha_text = "100%";
    else
        alpha_text = scripts\zm\lang\lang::tr("mo_58", self);
    alpha_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m103", self) + alpha_text, ::cycle_player_health_alpha);
    alpha_item.item.alpha = level.player_health_display.enabled ? 1 : 0;

    
    gradient_status = level.player_health_display.color_gradient_enabled ? "ON" : "OFF";
    gradient_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m104", self) + gradient_status, ::toggle_player_health_gradient);
    gradient_item.item.alpha = level.player_health_display.enabled ? 1 : 0;

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_performance_mods_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(menu.user.font_animation_index) && menu.user.font_animation_index > 0) {
        scripts\zm\style\style_font_animation::apply_font_animation(menu, menu.user.font_animation_index);
    }

    self thread menu_control(menu);
}


open_zombie_health_config_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("mo_51", self);
    menu = create_menu(title, self);
    menu.parent_menu = "performance_mods";

    
    status = level.zombie_health_display.enabled ? "ON" : "OFF";
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_35", self) + status, ::toggle_zombie_health_display);

    
    if (level.zombie_health_display.x == 10 && level.zombie_health_display.y == 60)
        pos_text = scripts\zm\lang\lang::tr("mo_55", self);
    else if (level.zombie_health_display.x == 630 && level.zombie_health_display.y == 60)
        pos_text = scripts\zm\lang\lang::tr("mo_56", self);
    else
        pos_text = scripts\zm\lang\lang::tr("mo_55", self); 
    pos_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_57", self) + pos_text, ::cycle_zombie_health_position);
    pos_item.item.alpha = (level.zombie_health_display.enabled && level.legacy_display_mode == "littlegods") ? 1 : 0;

    
    if (level.zombie_health_display.color[0] == 1 && level.zombie_health_display.color[1] == 1 && level.zombie_health_display.color[2] == 1)
        color_text = scripts\zm\lang\lang::tr("mo_m105", self);
    else if (level.zombie_health_display.color[0] == 0 && level.zombie_health_display.color[1] == 1 && level.zombie_health_display.color[2] == 0)
        color_text = scripts\zm\lang\lang::tr("mo_m106", self);
    else if (level.zombie_health_display.color[0] == 1 && level.zombie_health_display.color[1] == 0 && level.zombie_health_display.color[2] == 0)
        color_text = scripts\zm\lang\lang::tr("mo_m107", self);
    else if (level.zombie_health_display.color[0] == 0 && level.zombie_health_display.color[1] == 0 && level.zombie_health_display.color[2] == 1)
        color_text = scripts\zm\lang\lang::tr("mo_m108", self);
    else if (level.zombie_health_display.color[0] == 1 && level.zombie_health_display.color[1] == 1 && level.zombie_health_display.color[2] == 0)
        color_text = scripts\zm\lang\lang::tr("mo_m109", self);
    else
        color_text = scripts\zm\lang\lang::tr("mo_58", self);
    color_item = add_menu_item(menu, "Color: " + color_text, ::cycle_zombie_health_color);
    color_item.item.alpha = level.zombie_health_display.enabled ? 1 : 0;

    
    if (level.zombie_health_display.alpha == 0.5)
        alpha_text = "50%";
    else if (level.zombie_health_display.alpha == 0.75)
        alpha_text = "75%";
    else if (level.zombie_health_display.alpha == 1.0)
        alpha_text = "100%";
    else
        alpha_text = scripts\zm\lang\lang::tr("mo_58", self);
    alpha_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m103", self) + alpha_text, ::cycle_zombie_health_alpha);
    alpha_item.item.alpha = level.zombie_health_display.enabled ? 1 : 0;

    
    gradient_status = level.zombie_health_display.color_gradient_enabled ? "ON" : "OFF";
    gradient_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m104", self) + gradient_status, ::toggle_zombie_health_gradient);
    gradient_item.item.alpha = level.zombie_health_display.enabled ? 1 : 0;

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_performance_mods_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(menu.user.font_animation_index) && menu.user.font_animation_index > 0) {
        scripts\zm\style\style_font_animation::apply_font_animation(menu, menu.user.font_animation_index);
    }

    self thread menu_control(menu);
}


open_zombie_counter_config_menu()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("mo_52", self);
    menu = create_menu(title, self);
    menu.parent_menu = "performance_mods";

    
    status = level.zombie_counter_display.enabled ? "ON" : "OFF";
    add_menu_item(menu, scripts\zm\lang\lang::tr("ma_35", self) + status, ::toggle_zombie_counter_display);

    
    if (level.zombie_counter_display.x == 10 && level.zombie_counter_display.y == 70)
        pos_text = scripts\zm\lang\lang::tr("mo_55", self);
    else if (level.zombie_counter_display.x == 630 && level.zombie_counter_display.y == 70)
        pos_text = scripts\zm\lang\lang::tr("mo_56", self);
    else
        pos_text = scripts\zm\lang\lang::tr("mo_55", self); 
    pos_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_57", self) + pos_text, ::cycle_zombie_counter_position);
    pos_item.item.alpha = (level.zombie_counter_display.enabled && level.legacy_display_mode == "littlegods") ? 1 : 0;

    
    if (level.zombie_counter_display.color[0] == 1 && level.zombie_counter_display.color[1] == 1 && level.zombie_counter_display.color[2] == 1)
        color_text = scripts\zm\lang\lang::tr("mo_m105", self);
    else if (level.zombie_counter_display.color[0] == 0 && level.zombie_counter_display.color[1] == 1 && level.zombie_counter_display.color[2] == 0)
        color_text = scripts\zm\lang\lang::tr("mo_m106", self);
    else if (level.zombie_counter_display.color[0] == 1 && level.zombie_counter_display.color[1] == 0 && level.zombie_counter_display.color[2] == 0)
        color_text = scripts\zm\lang\lang::tr("mo_m107", self);
    else if (level.zombie_counter_display.color[0] == 0 && level.zombie_counter_display.color[1] == 0 && level.zombie_counter_display.color[2] == 1)
        color_text = scripts\zm\lang\lang::tr("mo_m108", self);
    else if (level.zombie_counter_display.color[0] == 1 && level.zombie_counter_display.color[1] == 1 && level.zombie_counter_display.color[2] == 0)
        color_text = scripts\zm\lang\lang::tr("mo_m109", self);
    else
        color_text = scripts\zm\lang\lang::tr("mo_58", self);
    color_item = add_menu_item(menu, "Color: " + color_text, ::cycle_zombie_counter_color);
    color_item.item.alpha = level.zombie_counter_display.enabled ? 1 : 0;

    
    if (level.zombie_counter_display.alpha == 0.5)
        alpha_text = "50%";
    else if (level.zombie_counter_display.alpha == 0.75)
        alpha_text = "75%";
    else if (level.zombie_counter_display.alpha == 1.0)
        alpha_text = "100%";
    else
        alpha_text = scripts\zm\lang\lang::tr("mo_58", self);
    alpha_item = add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m103", self) + alpha_text, ::cycle_zombie_counter_alpha);
    alpha_item.item.alpha = level.zombie_counter_display.enabled ? 1 : 0;

    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_performance_mods_menu);
    add_menu_item(menu, scripts\zm\lang\lang::tr("menu_item_close", self), ::close_all_menus);

    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    if (isDefined(menu.user.font_animation_index) && menu.user.font_animation_index > 0) {
        scripts\zm\style\style_font_animation::apply_font_animation(menu, menu.user.font_animation_index);
    }

    self thread menu_control(menu);
}






update_config_menu_visibility(menu)
{
    if (!isDefined(menu) || !isDefined(menu.items))
        return;

    
    for(i = 0; i < menu.items.size; i++)
    {
        if (!isDefined(menu.items[i]) || !isDefined(menu.items[i].item))
            continue;

        item = menu.items[i];

        
            if (menu.title == "VIDA JUGADOR" || menu.title == "PLAYER HEALTH")
            {
            
            if (isDefined(item.func))
            {
                
                if (item.func == ::cycle_player_health_position)
                    item.item.alpha = (level.player_health_display.enabled && level.legacy_display_mode == "littlegods") ? 1 : 0;
                
                else if (item.func == ::cycle_player_health_color)
                    item.item.alpha = level.player_health_display.enabled ? 1 : 0;
                
                else if (item.func == ::cycle_player_health_alpha)
                    item.item.alpha = level.player_health_display.enabled ? 1 : 0;
                
                else if (item.func == ::toggle_player_health_gradient)
                    item.item.alpha = level.player_health_display.enabled ? 1 : 0;
            }
            }
            else if (menu.title == "VIDA ZOMBIE" || menu.title == "ZOMBIE HEALTH")
            {
            
            if (isDefined(item.func))
            {
                
                if (item.func == ::cycle_zombie_health_position)
                    item.item.alpha = (level.zombie_health_display.enabled && level.legacy_display_mode == "littlegods") ? 1 : 0;
                
                else if (item.func == ::cycle_zombie_health_color)
                    item.item.alpha = level.zombie_health_display.enabled ? 1 : 0;
                
                else if (item.func == ::cycle_zombie_health_alpha)
                    item.item.alpha = level.zombie_health_display.enabled ? 1 : 0;
                
                else if (item.func == ::toggle_zombie_health_gradient)
                    item.item.alpha = level.zombie_health_display.enabled ? 1 : 0;
            }
            }
            else if (menu.title == "CONTADOR ZOMBIES" || menu.title == "ZOMBIE COUNTER")
            {
            
            if (isDefined(item.func))
            {
                
                if (item.func == ::cycle_zombie_counter_position)
                    item.item.alpha = (level.zombie_counter_display.enabled && level.legacy_display_mode == "littlegods") ? 1 : 0;
                
                else if (item.func == ::cycle_zombie_counter_color)
                    item.item.alpha = level.zombie_counter_display.enabled ? 1 : 0;
                
                else if (item.func == ::cycle_zombie_counter_alpha)
                    item.item.alpha = level.zombie_counter_display.enabled ? 1 : 0;
            }
        }
    }
}


update_menu_color_text(menu_title_es, menu_title_en, color_function)
{
    if (!isDefined(self.menu_current) || !isDefined(self.menu_current.items))
        return;

    
    for(i = 0; i < self.menu_current.items.size; i++)
    {
        if (isDefined(self.menu_current.items[i]) &&
            isDefined(self.menu_current.items[i].func) &&
            self.menu_current.items[i].func == color_function)
        {
            if (isDefined(self.menu_current.items[i].item))
            {
                
                color_index = undefined;

                if (menu_title_es == "VIDA JUGADOR" || menu_title_en == "PLAYER HEALTH")
                    color_index = level.player_health_display.color_index;
                else if (menu_title_es == "VIDA ZOMBIE" || menu_title_en == "ZOMBIE HEALTH")
                    color_index = level.zombie_health_display.color_index;
                else if (menu_title_es == "CONTADOR ZOMBIES" || menu_title_en == "ZOMBIE COUNTER")
                    color_index = level.zombie_counter_display.color_index;

                if (isDefined(color_index))
                {
                    color_name = get_color_name_by_index(color_index, self.langLEN);
                    color_label = scripts\zm\lang\lang::tr("mo_53", self);
                    self.menu_current.items[i].item setTextUnlimited(color_label + color_name);
            }
        }
            break;
        }
    }
}


update_all_config_menu_visibility(player)
{
    
    

    
    
    
}





cycle_legacy_display_mode()
{
    
    if (level.legacy_display_mode == "littlegods")
    {
        scripts\zm\legacy_mods_performance::switch_legacy_display_mode("classic");
    }
    else
    {
        scripts\zm\legacy_mods_performance::switch_legacy_display_mode("littlegods");
    }

    
    wait 0.05;

    
    if (isDefined(self.menu_current))
    {
        mode_text = (level.legacy_display_mode == "littlegods") ? "LITTLEGODS" : "CLASSIC";

        
        if (self.menu_current.title == "MODS Heredado" || self.menu_current.title == "LEGACY MODS")
        {
            
            for(i = 0; i < self.menu_current.items.size; i++)
            {
                if (isDefined(self.menu_current.items[i]) &&
                    isDefined(self.menu_current.items[i].func) &&
                    self.menu_current.items[i].func == ::cycle_legacy_display_mode)
                {
                    if (isDefined(self.menu_current.items[i].item))
            {
                mode_label = scripts\zm\lang\lang::tr("mo_54", self);
                        self.menu_current.items[i].item setTextUnlimited(mode_label + mode_text);
            }
                    break;
        }
    }

            
            update_all_config_menu_visibility(self);
        }
    }
}


color_approx_equal(color1, color2, tolerance)
{
    if (!isDefined(color1) || !isDefined(color2) || color1.size < 3 || color2.size < 3)
        return false;

    for(i = 0; i < 3; i++)
    {
        if (abs(color1[i] - color2[i]) > tolerance)
            return false;
    }

    return true;
}


get_color_name_by_index(color_index, lang_index)
{
    if (!isDefined(lang_index))
        lang_index = 0;
    if (color_index >= 0 && color_index <= 11)
        return scripts\zm\lang\lang::tr_lang("col_" + color_index, lang_index);
    return scripts\zm\lang\lang::tr_lang("col_custom", lang_index);
}


get_color_name(color, lang_index)
{
    if (!isDefined(color) || color.size < 3)
        return scripts\zm\lang\lang::tr_lang("col_custom", lang_index);

    
    tolerance = 0.05; 

    
    if (color_approx_equal(color, (1, 1, 1), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_0", lang_index);
    
    else if (color_approx_equal(color, (0, 1, 0), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_1", lang_index);
    
    else if (color_approx_equal(color, (1, 0, 0), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_2", lang_index);
    
    else if (color_approx_equal(color, (0, 0, 1), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_3", lang_index);
    
    else if (color_approx_equal(color, (1, 1, 0), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_4", lang_index);
    
    else if (color_approx_equal(color, (0, 1, 1), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_5", lang_index);
    
    else if (color_approx_equal(color, (1, 0, 1), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_6", lang_index);
    
    else if (color_approx_equal(color, (1, 0.5, 0), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_7", lang_index);
    
    else if (color_approx_equal(color, (1, 0.4, 0.7), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_8", lang_index);
    
    else if (color_approx_equal(color, (0.5, 0, 0.5), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_9", lang_index);
    
    else if (color_approx_equal(color, (0.5, 0.5, 0.5), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_10", lang_index);
    
    else if (color_approx_equal(color, (0, 0, 0), tolerance))
        return scripts\zm\lang\lang::tr_lang("col_11", lang_index);

    
    return scripts\zm\lang\lang::tr_lang("col_custom", lang_index);
}

cycle_player_health_position()
{
    
    if (level.legacy_display_mode != "littlegods")
        return;

    
    screen_width = 640; 
    right_margin = 10;  
    top_right_x = screen_width - right_margin;

    
    if (level.player_health_display.x == 10 && level.player_health_display.y == 50) 
    {
        level.player_health_display.x = top_right_x;
        level.player_health_display.y = 50; 
    }
    else 
    {
        level.player_health_display.x = 10;
        level.player_health_display.y = 50; 
    }

    
    foreach(player in level.players)
    {
        scripts\zm\legacy_mods_performance::update_player_health_position(player);
    }

    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items[1]) && isDefined(self.menu_current.items[1].item))
    {
        
        screen_width = 640; 
        right_margin = 10;  
        top_right_x = screen_width - right_margin;

        
        if (level.player_health_display.x == 10 && level.player_health_display.y == 50)
            pos_text = scripts\zm\lang\lang::tr("mo_55", self);
        else if (level.player_health_display.x == top_right_x && level.player_health_display.y == 50)
            pos_text = scripts\zm\lang\lang::tr("mo_56", self);
        else
            pos_text = scripts\zm\lang\lang::tr("mo_55", self); 

        
        pos_label = scripts\zm\lang\lang::tr("mo_57", self);
        self.menu_current.items[1].item setTextUnlimited(pos_label + pos_text);
    }
}


cycle_player_health_color()
{
    
    if (!isDefined(level.player_health_display.color_index))
        level.player_health_display.color_index = 0;

    
    level.player_health_display.color_index++;
    if (level.player_health_display.color_index > 11)
        level.player_health_display.color_index = 0;

    
    switch(level.player_health_display.color_index)
    {
        case 0:  level.player_health_display.color = (1, 1, 1); break;      
        case 1:  level.player_health_display.color = (0, 1, 0); break;      
        case 2:  level.player_health_display.color = (1, 0, 0); break;      
        case 3:  level.player_health_display.color = (0, 0, 1); break;      
        case 4:  level.player_health_display.color = (1, 1, 0); break;      
        case 5:  level.player_health_display.color = (0, 1, 1); break;      
        case 6:  level.player_health_display.color = (1, 0, 1); break;      
        case 7:  level.player_health_display.color = (1, 0.5, 0); break;    
        case 8:  level.player_health_display.color = (1, 0.4, 0.7); break;  
        case 9:  level.player_health_display.color = (0.5, 0, 0.5); break;  
        case 10: level.player_health_display.color = (0.5, 0.5, 0.5); break;
        case 11: level.player_health_display.color = (0, 0, 0); break;      
    }

    
    foreach(player in level.players)
    {
        if (isDefined(player.player_health_hud))
        {
            player.player_health_hud.color = level.player_health_display.color;
        }
        if (isDefined(player.player_health_value))
        {
            player.player_health_value.color = level.player_health_display.color;
        }
    }

    
    update_menu_color_text("VIDA JUGADOR", "PLAYER HEALTH", ::cycle_player_health_color);
}

cycle_player_health_alpha()
{
    
    if (level.player_health_display.alpha == 0.5)
        level.player_health_display.alpha = 0.75;
    else if (level.player_health_display.alpha == 0.75)
        level.player_health_display.alpha = 1.0;
    else 
        level.player_health_display.alpha = 0.5;

    
    foreach(player in level.players)
    {
        if (isDefined(player.player_health_hud))
        {
            player.player_health_hud.alpha = level.player_health_display.alpha;
        }
        if (isDefined(player.player_health_value))
        {
            player.player_health_value.alpha = level.player_health_display.alpha;
        }
    }

    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items[3]) && isDefined(self.menu_current.items[3].item))
    {
        
        if (level.player_health_display.alpha == 0.5)
            alpha_text = "50%";
        else if (level.player_health_display.alpha == 0.75)
            alpha_text = "75%";
        else if (level.player_health_display.alpha == 1.0)
            alpha_text = "100%";
        else
            alpha_text = scripts\zm\lang\lang::tr("mo_58", self);

        
        self.menu_current.items[3].item setTextUnlimited("Transparencia: " + alpha_text);
    }
}

cycle_zombie_health_position()
{
    
    if (level.legacy_display_mode != "littlegods")
        return;

    
    if (level.zombie_health_display.x == 10 && level.zombie_health_display.y == 60) 
    {
        level.zombie_health_display.x = 630;
        level.zombie_health_display.y = 60; 
    }
    else 
    {
        level.zombie_health_display.x = 10;
        level.zombie_health_display.y = 60; 
    }

    
    foreach(player in level.players)
    {
        scripts\zm\legacy_mods_performance::update_zombie_health_position(player);
    }

    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items[1]) && isDefined(self.menu_current.items[1].item))
    {
        
        if (level.zombie_health_display.x == 10 && level.zombie_health_display.y == 60)
            pos_text = scripts\zm\lang\lang::tr("mo_55", self);
        else if (level.zombie_health_display.x == 630 && level.zombie_health_display.y == 60)
            pos_text = scripts\zm\lang\lang::tr("mo_56", self);
        else
            pos_text = scripts\zm\lang\lang::tr("mo_55", self); 

        
        pos_label = scripts\zm\lang\lang::tr("mo_57", self);
        self.menu_current.items[1].item setTextUnlimited(pos_label + pos_text);
    }
}


cycle_zombie_health_color()
{
    
    if (!isDefined(level.zombie_health_display.color_index))
        level.zombie_health_display.color_index = 0;

    
    level.zombie_health_display.color_index++;
    if (level.zombie_health_display.color_index > 11)
        level.zombie_health_display.color_index = 0;

    
    switch(level.zombie_health_display.color_index)
    {
        case 0:  level.zombie_health_display.color = (1, 1, 1); break;      
        case 1:  level.zombie_health_display.color = (0, 1, 0); break;      
        case 2:  level.zombie_health_display.color = (1, 0, 0); break;      
        case 3:  level.zombie_health_display.color = (0, 0, 1); break;      
        case 4:  level.zombie_health_display.color = (1, 1, 0); break;      
        case 5:  level.zombie_health_display.color = (0, 1, 1); break;      
        case 6:  level.zombie_health_display.color = (1, 0, 1); break;      
        case 7:  level.zombie_health_display.color = (1, 0.5, 0); break;    
        case 8:  level.zombie_health_display.color = (1, 0.4, 0.7); break;  
        case 9:  level.zombie_health_display.color = (0.5, 0, 0.5); break;  
        case 10: level.zombie_health_display.color = (0.5, 0.5, 0.5); break;
        case 11: level.zombie_health_display.color = (0, 0, 0); break;      
    }

    
    foreach(player in level.players)
    {
        if (isDefined(player.zombie_health_hud))
        {
            player.zombie_health_hud.color = level.zombie_health_display.color;
        }
        if (isDefined(player.zombie_health_value))
        {
            player.zombie_health_value.color = level.zombie_health_display.color;
        }
    }

    
    update_menu_color_text("VIDA ZOMBIE", "ZOMBIE HEALTH", ::cycle_zombie_health_color);
}

cycle_zombie_health_alpha()
{
    
    if (level.zombie_health_display.alpha == 0.5)
        level.zombie_health_display.alpha = 0.75;
    else if (level.zombie_health_display.alpha == 0.75)
        level.zombie_health_display.alpha = 1.0;
    else 
        level.zombie_health_display.alpha = 0.5;

    
    foreach(player in level.players)
    {
        if (isDefined(player.zombie_health_hud))
        {
            player.zombie_health_hud.alpha = level.zombie_health_display.alpha;
        }
        if (isDefined(player.zombie_health_value))
        {
            player.zombie_health_value.alpha = level.zombie_health_display.alpha;
        }
    }

    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items[3]) && isDefined(self.menu_current.items[3].item))
    {
        
        if (level.zombie_health_display.alpha == 0.5)
            alpha_text = "50%";
        else if (level.zombie_health_display.alpha == 0.75)
            alpha_text = "75%";
        else if (level.zombie_health_display.alpha == 1.0)
            alpha_text = "100%";
        else
            alpha_text = scripts\zm\lang\lang::tr("mo_58", self);

        
        self.menu_current.items[3].item setTextUnlimited("Transparencia: " + alpha_text);
    }
}

cycle_zombie_counter_position()
{
    
    if (level.legacy_display_mode != "littlegods")
        return;

    
    if (level.zombie_counter_display.x == 10 && level.zombie_counter_display.y == 70) 
    {
        level.zombie_counter_display.x = 630;
        level.zombie_counter_display.y = 70; 
    }
    else 
    {
        level.zombie_counter_display.x = 10;
        level.zombie_counter_display.y = 70; 
    }

    
    foreach(player in level.players)
    {
        scripts\zm\legacy_mods_performance::update_zombie_counter_position(player);
    }

    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items[1]) && isDefined(self.menu_current.items[1].item))
    {
        
        if (level.zombie_counter_display.x == 10 && level.zombie_counter_display.y == 70)
            pos_text = scripts\zm\lang\lang::tr("mo_55", self);
        else if (level.zombie_counter_display.x == 630 && level.zombie_counter_display.y == 70)
            pos_text = scripts\zm\lang\lang::tr("mo_56", self);
        else
            pos_text = scripts\zm\lang\lang::tr("mo_55", self); 

        
        pos_label = scripts\zm\lang\lang::tr("mo_57", self);
        self.menu_current.items[1].item setTextUnlimited(pos_label + pos_text);
    }
}


cycle_zombie_counter_color()
{
    
    if (!isDefined(level.zombie_counter_display.color_index))
        level.zombie_counter_display.color_index = 0;

    
    level.zombie_counter_display.color_index++;
    if (level.zombie_counter_display.color_index > 11)
        level.zombie_counter_display.color_index = 0;

    
    switch(level.zombie_counter_display.color_index)
    {
        case 0:  level.zombie_counter_display.color = (1, 1, 1); break;      
        case 1:  level.zombie_counter_display.color = (0, 1, 0); break;      
        case 2:  level.zombie_counter_display.color = (1, 0, 0); break;      
        case 3:  level.zombie_counter_display.color = (0, 0, 1); break;      
        case 4:  level.zombie_counter_display.color = (1, 1, 0); break;      
        case 5:  level.zombie_counter_display.color = (0, 1, 1); break;      
        case 6:  level.zombie_counter_display.color = (1, 0, 1); break;      
        case 7:  level.zombie_counter_display.color = (1, 0.5, 0); break;    
        case 8:  level.zombie_counter_display.color = (1, 0.4, 0.7); break;  
        case 9:  level.zombie_counter_display.color = (0.5, 0, 0.5); break;  
        case 10: level.zombie_counter_display.color = (0.5, 0.5, 0.5); break;
        case 11: level.zombie_counter_display.color = (0, 0, 0); break;      
    }

    
    foreach(player in level.players)
    {
        if (isDefined(player.zombie_counter_hud))
        {
            player.zombie_counter_hud.color = level.zombie_counter_display.color;
        }
        if (isDefined(player.zombie_counter_value))
        {
            player.zombie_counter_value.color = level.zombie_counter_display.color;
        }
    }

    
    update_menu_color_text("CONTADOR ZOMBIES", "ZOMBIE COUNTER", ::cycle_zombie_counter_color);
}

cycle_zombie_counter_alpha()
{
    
    if (level.zombie_counter_display.alpha == 0.5)
        level.zombie_counter_display.alpha = 0.75;
    else if (level.zombie_counter_display.alpha == 0.75)
        level.zombie_counter_display.alpha = 1.0;
    else 
        level.zombie_counter_display.alpha = 0.5;

    
    foreach(player in level.players)
    {
        if (isDefined(player.zombie_counter_hud))
        {
            player.zombie_counter_hud.alpha = level.zombie_counter_display.alpha;
        }
        if (isDefined(player.zombie_counter_value))
        {
            player.zombie_counter_value.alpha = level.zombie_counter_display.alpha;
        }
    }

    
    if (isDefined(self.menu_current) && isDefined(self.menu_current.items[3]) && isDefined(self.menu_current.items[3].item))
    {
        
        if (level.zombie_counter_display.alpha == 0.5)
            alpha_text = "50%";
        else if (level.zombie_counter_display.alpha == 0.75)
            alpha_text = "75%";
        else if (level.zombie_counter_display.alpha == 1.0)
            alpha_text = "100%";
        else
            alpha_text = scripts\zm\lang\lang::tr("mo_58", self);

        
        self.menu_current.items[3].item setTextUnlimited("Transparencia: " + alpha_text);
    }
}






cycle_edge_animation_style()
{
    
    if (isDefined(self.is_cycling_edge_animation))
    {
        wait 0.1;
        return;
    }
    
    self.is_cycling_edge_animation = true;

    
    if (scripts\zm\style\style_shaders_menu::has_active_shaders(self))
    {
        self iPrintlnBold(scripts\zm\lang\lang::tr("mo_7", self));
        self.is_cycling_edge_animation = undefined;
        return;
    }
    
    legacy_mods_active = are_legacy_mods_active();
    
    
    self.edge_animation_style_index += 1;
    
    
    maxEdgeAnimStyles = level.edge_animation_styles.size;
    if (self.edge_animation_style_index >= maxEdgeAnimStyles)
        self.edge_animation_style_index = 0;
    
    
    if (legacy_mods_active && self.edge_animation_style_index > 0)
    {
        self.edge_animation_style_index = 0;
        
        self iPrintlnBold(scripts\zm\lang\lang::tr("mo_8", self));
    }

    
    if (isDefined(self.menu_current))
    {
        self.menu_current = scripts\zm\style\style_edge_animation::apply_edge_animation(self.menu_current, self.edge_animation_style_index);
    }
    
    
    edgeAnimStyleName = scripts\zm\style\style_edge_animation::get_edge_animation_style_name(self.edge_animation_style_index, self.langLEN);
    
    
    
    if (isDefined(self.menu_current))
    {
        for (i = 0; i < self.menu_current.items.size; i++)
        {
            if (self.menu_current.items[i].func == ::cycle_edge_animation_style)
            {
                self.menu_current.items[i].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_23", edgeAnimStyleName, self));
                break;
            }
        }
    }
    
    wait 0.2;
    self.is_cycling_edge_animation = undefined;
}






open_menu_dimensions_settings()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("mo_59", self);
    menu = create_menu(title, self);
    menu.parent_menu = "settings";

    
    if (!isDefined(self.custom_menu_width))
        self.custom_menu_width = 175;

    if (!isDefined(self.custom_menu_margin_x))
        self.custom_menu_margin_x = 0;

    if (!isDefined(self.custom_menu_margin_y))
        self.custom_menu_margin_y = 40;

    if (!isDefined(self.custom_menu_item_height))
        self.custom_menu_item_height = 18;

    if (!isDefined(self.custom_menu_header_height))
        self.custom_menu_header_height = 24;

    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_71", self.custom_menu_width, self), ::adjust_menu_dimension, "width_inc");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_72", self.custom_menu_width, self), ::adjust_menu_dimension, "width_dec");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_73", self.custom_menu_margin_x, self), ::adjust_menu_dimension, "margin_x_inc");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_74", self.custom_menu_margin_x, self), ::adjust_menu_dimension, "margin_x_dec");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_75", self.custom_menu_margin_y, self), ::adjust_menu_dimension, "margin_y_inc");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_76", self.custom_menu_margin_y, self), ::adjust_menu_dimension, "margin_y_dec");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_77", self.custom_menu_item_height, self), ::adjust_menu_dimension, "item_h_inc");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_78", self.custom_menu_item_height, self), ::adjust_menu_dimension, "item_h_dec");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_79", self.custom_menu_header_height, self), ::adjust_menu_dimension, "header_h_inc");
    add_menu_item(menu, scripts\zm\lang\lang::tr1("mo_80", self.custom_menu_header_height, self), ::adjust_menu_dimension, "header_h_dec");
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_81", self), ::reset_menu_dimensions);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_settings_menu);
    
    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    
    menu = scripts\zm\style\style_menu::apply_custom_dimensions(menu);

    
    menu = scripts\zm\style\style_shaders_menu::apply_menu_shaders(menu);

    
    if (isDefined(self.transparency_index))
    {
        menu = scripts\zm\style\style_transparecy::apply_transparency(menu, self.transparency_index);
    }

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);


}

reapply_current_menu_styles()
{
    if (!isDefined(self.menu_current))
        return;

    self.menu_current = scripts\zm\style\style_shaders_menu::apply_menu_shaders(self.menu_current);

    if (isDefined(self.transparency_index))
        self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);

    if (isDefined(self.edge_animation_style_index) && self.edge_animation_style_index > 0)
    {
        scripts\zm\style\style_edge_animation::clear_existing_edge_animation(self.menu_current);
        self.menu_current = scripts\zm\style\style_edge_animation::apply_edge_animation(self.menu_current, self.edge_animation_style_index);
    }
}

adjust_menu_dimension(param)
{
    if (param == "width_inc")
    {
        val = self.custom_menu_width + 25;
        if (val > 350) val = 350;
        scripts\zm\style\style_menu::set_custom_menu_width(self, val);
        if (isDefined(self.menu_current)) self.menu_current.width = val;
    }
    else if (param == "width_dec")
    {
        val = self.custom_menu_width - 25;
        if (val < 100) val = 100;
        scripts\zm\style\style_menu::set_custom_menu_width(self, val);
        if (isDefined(self.menu_current)) self.menu_current.width = val;
    }
    else if (param == "margin_x_inc")
    {
        val = self.custom_menu_margin_x + 20;
        if (val > 600) val = 600;
        scripts\zm\style\style_menu::set_custom_menu_margin_x(self, val);
        if (isDefined(self.menu_current)) self.menu_current.margin_x = val;
    }
    else if (param == "margin_x_dec")
    {
        val = self.custom_menu_margin_x - 20;
        if (val < 0) val = 0;
        scripts\zm\style\style_menu::set_custom_menu_margin_x(self, val);
        if (isDefined(self.menu_current)) self.menu_current.margin_x = val;
    }
    else if (param == "margin_y_inc")
    {
        val = self.custom_menu_margin_y + 20;
        if (val > 200) val = 200;
        scripts\zm\style\style_menu::set_custom_menu_margin_y(self, val);
        if (isDefined(self.menu_current)) self.menu_current.margin_y = val;
    }
    else if (param == "margin_y_dec")
    {
        val = self.custom_menu_margin_y - 20;
        if (val < 0) val = 0;
        scripts\zm\style\style_menu::set_custom_menu_margin_y(self, val);
        if (isDefined(self.menu_current)) self.menu_current.margin_y = val;
    }
    else if (param == "item_h_inc")
    {
        val = self.custom_menu_item_height + 2;
        if (val > 28) val = 28;
        scripts\zm\style\style_menu::set_custom_menu_item_height(self, val);
        if (isDefined(self.menu_current)) self.menu_current.item_height = val;
    }
    else if (param == "item_h_dec")
    {
        val = self.custom_menu_item_height - 2;
        if (val < 10) val = 10;
        scripts\zm\style\style_menu::set_custom_menu_item_height(self, val);
        if (isDefined(self.menu_current)) self.menu_current.item_height = val;
    }
    else if (param == "header_h_inc")
    {
        val = self.custom_menu_header_height + 2;
        if (val > 50) val = 50;
        scripts\zm\style\style_menu::set_custom_menu_header_height(self, val);
        if (isDefined(self.menu_current)) self.menu_current.header_height = val;
    }
    else if (param == "header_h_dec")
    {
        val = self.custom_menu_header_height - 2;
        if (val < 15) val = 15;
        scripts\zm\style\style_menu::set_custom_menu_header_height(self, val);
        if (isDefined(self.menu_current)) self.menu_current.header_height = val;
    }

    update_dimensions_menu_display();

    if (isDefined(self.menu_current))
    {
        scripts\zm\style\style_menu::apply_custom_dimensions(self.menu_current);
        self reapply_current_menu_styles();
        update_selector_position_after_dimension_change(self.menu_current);
    }
}

update_selector_position_after_dimension_change(menu)
{
    if (!isDefined(menu) || !isDefined(menu.selection_bar))
        return;

    
    menu.selection_bar.y = menu.background.y + menu.header_height + (menu.item_height * menu.selected);

    
    if (isDefined(menu.selector_style_index) && menu.selector_style_index > 0)
    {
        scripts\zm\style\style_selector::update_selector_position(menu);
        scripts\zm\style\style_selector::update_selector_visuals(menu);
    }
}

update_dimensions_menu_display()
{
    if (!isDefined(self.menu_current))
        return;

    
    menu = self.menu_current;

    if (isDefined(menu.items[0]) && isDefined(menu.items[0].item))
    menu.items[0].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_71", self.custom_menu_width, self));
    if (isDefined(menu.items[1]) && isDefined(menu.items[1].item))
    menu.items[1].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_72", self.custom_menu_width, self));
    if (isDefined(menu.items[2]) && isDefined(menu.items[2].item))
    menu.items[2].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_73", self.custom_menu_margin_x, self));
    if (isDefined(menu.items[3]) && isDefined(menu.items[3].item))
    menu.items[3].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_74", self.custom_menu_margin_x, self));
    if (isDefined(menu.items[4]) && isDefined(menu.items[4].item))
    menu.items[4].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_75", self.custom_menu_margin_y, self));
    if (isDefined(menu.items[5]) && isDefined(menu.items[5].item))
    menu.items[5].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_76", self.custom_menu_margin_y, self));
    if (isDefined(menu.items[6]) && isDefined(menu.items[6].item))
    menu.items[6].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_77", self.custom_menu_item_height, self));
    if (isDefined(menu.items[7]) && isDefined(menu.items[7].item))
    menu.items[7].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_78", self.custom_menu_item_height, self));
    if (isDefined(menu.items[8]) && isDefined(menu.items[8].item))
    menu.items[8].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_79", self.custom_menu_header_height, self));
    if (isDefined(menu.items[9]) && isDefined(menu.items[9].item))
    menu.items[9].item setTextUnlimited(scripts\zm\lang\lang::tr1("mo_80", self.custom_menu_header_height, self));
}

reset_menu_dimensions()
{
    scripts\zm\style\style_menu::reset_custom_dimensions(self);
    self iPrintln(scripts\zm\lang\lang::tr("mo_60", self));
    update_dimensions_menu_display();

    
    if (isDefined(self.menu_current))
    {
        self.menu_current.width = 175;
        self.menu_current.margin_x = 263;
        self.menu_current.margin_y = 180;
        self.menu_current.item_height = 18;
        self.menu_current.header_height = 22;
        scripts\zm\style\style_menu::apply_custom_dimensions(self.menu_current);

        
        self.menu_current = scripts\zm\style\style_shaders_menu::apply_menu_shaders(self.menu_current);

        
        if (isDefined(self.transparency_index))
        {
            self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);
        }

        
        if (isDefined(self.edge_animation_style_index) && self.edge_animation_style_index > 0)
        {
            scripts\zm\style\style_edge_animation::clear_existing_edge_animation(self.menu_current);
            self.menu_current = scripts\zm\style\style_edge_animation::apply_edge_animation(self.menu_current, self.edge_animation_style_index);
        }

        update_selector_position_after_dimension_change(self.menu_current);
    }
}





open_menu_shaders_settings()
{
    self endon("disconnect");
    self endon("destroy_all_menus");

    self notify("destroy_current_menu");
    wait 0.1;

    title = scripts\zm\lang\lang::tr("mo_61", self);
    menu = create_menu(title, self);
    menu.parent_menu = "settings";

    
    if (!isDefined(self.background_shader_index))
        self.background_shader_index = -1;
    if (!isDefined(self.header_shader_index))
        self.header_shader_index = -1;
    if (!isDefined(self.selection_shader_index))
        self.selection_shader_index = -1;

    
    bg_name = scripts\zm\style\style_shaders_menu::get_background_shader_display_name(self.background_shader_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m110", self) + bg_name, ::cycle_background_shader_menu);

    header_name = scripts\zm\style\style_shaders_menu::get_header_shader_display_name(self.header_shader_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m111", self) + header_name, ::cycle_header_shader_menu);

    selection_name = scripts\zm\style\style_shaders_menu::get_selector_shader_display_name(self.selection_shader_index, self.langLEN);
    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_m112", self) + selection_name, ::cycle_selection_shader_menu);

    add_menu_item(menu, scripts\zm\lang\lang::tr("mo_81", self), ::reset_menu_shaders);
    add_menu_item(menu, scripts\zm\lang\lang::tr("back", self), ::open_settings_menu);
    
    show_menu(menu);
    menu = scripts\zm\style\style_font_position::apply_font_position(menu, self.font_position_index);

    
    menu = scripts\zm\style\style_menu::apply_custom_dimensions(menu);

    
    if (isDefined(self.transparency_index))
    {
        menu = scripts\zm\style\style_transparecy::apply_transparency(menu, self.transparency_index);
    }

    
    menu = scripts\zm\style\style_shaders_menu::apply_menu_shaders(menu);

    if (isDefined(self.menu_current) && isDefined(self.menu_current.active_color))
    {
        menu.active_color = self.menu_current.active_color;
        menu.selection_bar.color = menu.active_color;
        menu.items[menu.selected].item.color = (1, 1, 1);
    }

    self thread menu_control(menu);
}

cycle_background_shader_menu()
{
    scripts\zm\style\style_shaders_menu::cycle_background_shader(self);
    update_shaders_menu_display();

    
    if (isDefined(self.menu_current))
    {
        self.menu_current = scripts\zm\style\style_shaders_menu::apply_menu_shaders(self.menu_current);
        
        
        if (isDefined(self.transparency_index))
        {
            self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);
        }
    }
}

cycle_header_shader_menu()
{
    scripts\zm\style\style_shaders_menu::cycle_header_shader(self);
    update_shaders_menu_display();

    
    if (isDefined(self.menu_current))
    {
        self.menu_current = scripts\zm\style\style_shaders_menu::apply_menu_shaders(self.menu_current);
        
        
        if (isDefined(self.transparency_index))
        {
            self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);
        }
    }
}

cycle_selection_shader_menu()
{
    scripts\zm\style\style_shaders_menu::cycle_selection_shader(self);
    update_shaders_menu_display();

    
    if (isDefined(self.menu_current))
    {
        self.menu_current = scripts\zm\style\style_shaders_menu::apply_menu_shaders(self.menu_current);
        
        
        if (isDefined(self.transparency_index))
        {
            self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);
        }
    }
}

update_shaders_menu_display()
{
    if (!isDefined(self.menu_current))
        return;

    menu = self.menu_current;

    
    if (isDefined(menu.items[0]) && isDefined(menu.items[0].item))
    {
        bg_name = scripts\zm\style\style_shaders_menu::get_background_shader_display_name(self.background_shader_index, self.langLEN);
        menu.items[0].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m110", self) + bg_name);
    }

    if (isDefined(menu.items[1]) && isDefined(menu.items[1].item))
    {
        header_name = scripts\zm\style\style_shaders_menu::get_header_shader_display_name(self.header_shader_index, self.langLEN);
        menu.items[1].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m111", self) + header_name);
    }

    if (isDefined(menu.items[2]) && isDefined(menu.items[2].item))
    {
        selection_name = scripts\zm\style\style_shaders_menu::get_selector_shader_display_name(self.selection_shader_index, self.langLEN);
        menu.items[2].item setTextUnlimited(scripts\zm\lang\lang::tr("mo_m112", self) + selection_name);
    }
}

reset_menu_shaders()
{
    scripts\zm\style\style_shaders_menu::reset_all_shaders(self);
    self iPrintln(scripts\zm\lang\lang::tr("mo_62", self));
    update_shaders_menu_display();

    
    if (isDefined(self.menu_current))
    {
        self.menu_current = scripts\zm\style\style_shaders_menu::apply_menu_shaders(self.menu_current);
        
        
        if (isDefined(self.transparency_index))
        {
            self.menu_current = scripts\zm\style\style_transparecy::apply_transparency(self.menu_current, self.transparency_index);
        }
    }
}



