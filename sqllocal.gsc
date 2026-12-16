#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\zombies\_zm_utility;
#include scripts\zm\stats_local;

replace_string(str, find, replace)
{
    result = "";
    for (i = 0; i < str.size; i++)
    {
        char = str[i];
        if (char == find)
            result += replace;
        else
            result += char;
    }
    return result;
}

bigint_add(a, b)
{
    
    a = "" + a;
    b = "" + b;

    res = "";
    carry = 0;
    
    i = a.size - 1;
    j = b.size - 1;

    while (i >= 0 || j >= 0 || carry > 0)
    {
        digitA = 0;
        if (i >= 0)
        {
            digitA = int(a[i]);
            i--;
        }

        digitB = 0;
        if (j >= 0)
        {
            digitB = int(b[j]);
            j--;
        }

        sum = digitA + digitB + carry;
        carry = int(sum / 10);
        res = (sum % 10) + res;
    }

    return res;
}

bigint_sub(a, b)
{
    
    a = "" + a;
    b = "" + b;

    res = "";
    borrow = 0;

    i = a.size - 1;
    j = b.size - 1;

    while (i >= 0)
    {
        digitA = int(a[i]);
        digitB = 0;
        
        if (j >= 0)
        {
            digitB = int(b[j]);
            j--;
        }

        digitA -= borrow;

        if (digitA < digitB)
        {
            digitA += 10;
            borrow = 1;
        }
        else
        {
            borrow = 0;
        }

        res = (digitA - digitB) + res;
        i--;
    }

    
    while (res.size > 1 && res[0] == "0")
    {
        res = getSubStr(res, 1);
    }

    return res;
}

bigint_compare(a, b)
{
    a = "" + a;
    b = "" + b;

    if (a.size > b.size) return 1;
    if (a.size < b.size) return -1;

    for (i = 0; i < a.size; i++)
    {
        if (int(a[i]) > int(b[i])) return 1;
        if (int(a[i]) < int(b[i])) return -1;
    }

    return 0;
}

replace_line(content, prefix, new_line)
{
    lines = strTok(content, "\n");
    result = "";

    for (i = 0; i < lines.size; i++)
    {
        line = lines[i];
        if (isSubStr(line, prefix))
        {
            result += new_line;
        }
        else
        {
            result += line;
        }

        if (i < lines.size - 1)
            result += "\n";
    }

    return result;
}

get_player_guid_by_name(player_name)
{
    
    foreach (player in level.players)
    {
        if (isDefined(player) && isDefined(player.name) &&
            toLower(player.name) == toLower(player_name))
        {
            return player getGuid();
        }
    }

    
    
    safe_name = player_name;

    
    safe_name = replace_string(safe_name, " ", "_");
    safe_name = replace_string(safe_name, "[", "");
    safe_name = replace_string(safe_name, "]", "");
    safe_name = replace_string(safe_name, "{", "");
    safe_name = replace_string(safe_name, "}", "");
    safe_name = replace_string(safe_name, "(", "");
    safe_name = replace_string(safe_name, ")", "");
    safe_name = replace_string(safe_name, "<", "");
    safe_name = replace_string(safe_name, ">", "");
    safe_name = replace_string(safe_name, "|", "");
    safe_name = replace_string(safe_name, ":", "");
    safe_name = replace_string(safe_name, "*", "");
    safe_name = replace_string(safe_name, "?", "");
    safe_name = replace_string(safe_name, "\"", "");
    safe_name = replace_string(safe_name, "'", "");

    filename = "guids/" + safe_name + ".txt";

    if (fs_testfile(filename))
    {
        file = fs_fopen(filename, "read");
        if (isDefined(file))
        {
            file_size = fs_length(file);
            guid = fs_read(file, file_size);
            fs_fclose(file);

            
            guid = replace_string(guid, "\n", "");
            guid = replace_string(guid, "\r", "");

            return guid;
        }
    }

    return undefined;
}


get_bank_balance(player)
{
    player_id = player getGuid();

    return get_bank_balance_with_id(player_id);
}



log_bank_transaction(player, type, amount, detail)
{
    if (!isDefined(player.bank_transaction_history))
    {
        player.bank_transaction_history = [];
    }

    
    
    time = int(getTime() / 1000);
    
    
    hours = int(time / 3600);
    minutes = int((time % 3600) / 60);
    seconds = time % 60;
    
    time_str = "";
    if (hours < 10) time_str += "0";
    time_str += hours + ":";
    if (minutes < 10) time_str += "0";
    time_str += minutes + ":";
    if (seconds < 10) time_str += "0";
    time_str += seconds;

    log_entry = "[" + time_str + "] " + type + ": " + amount + " - " + detail;
    
    player.bank_transaction_history[player.bank_transaction_history.size] = log_entry;
}

bank_deposit(player, amount)
{
    if (!isDefined(amount) || amount <= 0)
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_1", player));
        return;
    }

    if (player.score < amount)
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_2", player));
        return;
    }

    player_id = player getGuid();

    filename = "bank/" + player_id + ".txt";


    current_balance = get_bank_balance_with_id(player_id);


    new_balance = bigint_add(current_balance, amount);


    player.score -= amount;


    file = fs_fopen(filename, "write");
    
    if (!isDefined(file))
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_3", player));
        
        player.score += amount;
        return;
    }
    
    current_time = getTime();

    
    fs_write(file, "================================\n");
    fs_write(file, "CUENTA BANCARIA\n");
    fs_write(file, "================================\n");
    fs_write(file, "Jugador: " + player.name + "\n");
    fs_write(file, "ID: " + player_id + "\n");
    if (player.langLEN == 0)
        fs_write(file, "Ultima Transaccion: Deposito de " + amount + " puntos\n");
    else
        fs_write(file, "Last Transaction: Deposit of " + amount + " points\n");
    fs_write(file, "Fecha/Hora: " + current_time + "\n");
    fs_write(file, "Balance: " + new_balance + "\n");
    fs_write(file, "================================\n");
    
    fs_fclose(file);
    
    player iPrintlnBold(scripts\zm\lang\lang::tr2("sq_4", amount, new_balance, player));

    log_bank_transaction(player, "DEPOSIT", amount, "Balance: " + new_balance);
}

get_bank_balance_with_id(player_id)
{
    filename = "bank/" + player_id + ".txt"; 

    if (!fs_testfile(filename))
    {
        return "0"; 
    }

    file = fs_fopen(filename, "read");

    if (!isDefined(file))
    {
        return "0"; 
    }

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    lines = strTok(content, "\n");
    for (i = 0; i < lines.size; i++)
    {
        line = lines[i];
        if (isSubStr(line, "Balance: "))
        {
            balance_str = getSubStr(line, 9); 
            
            
            return balance_str; 
        }
    }

    return "0"; 
}

bank_deposit_all(player)
{
    amount = player.score;

    if (amount <= 0)
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_5", player));
        return;
    }

    bank_deposit(player, amount);
}

bank_withdraw(player, amount)
{
    if (!isDefined(amount) || amount <= 0)
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_1", player));
        return;
    }

    
    score_limit = 1000000;
    if (player.score >= score_limit)
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_6", player));
        return;
    }

    if (player.score + amount > score_limit)
    {
        amount = score_limit - player.score;
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_7", player));
    }
    
    player_id = player getGuid();

    
    
    current_balance = get_bank_balance_with_id(player_id);

    
    
    if (bigint_compare(current_balance, amount) == -1)
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_8", player));
        return;
    }

    filename = "bank/" + player_id + ".txt";

    
    new_balance = bigint_sub(current_balance, amount);

    
    player.score += amount;

    
    file = fs_fopen(filename, "write");

    if (!isDefined(file))
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_3", player));
        
        player.score -= amount;
        return;
    }
    
    
    current_time = getTime();

    
    fs_write(file, "================================\n");
    fs_write(file, "CUENTA BANCARIA\n");
    fs_write(file, "================================\n");
    fs_write(file, "Jugador: " + player.name + "\n");
    fs_write(file, "ID: " + player_id + "\n");
    if (player.langLEN == 0)
        fs_write(file, "Ultima Transaccion: Retiro de " + amount + " puntos\n");
    else
        fs_write(file, "Last Transaction: Withdrawal of " + amount + " points\n");
    fs_write(file, "Fecha/Hora: " + current_time + "\n");
    fs_write(file, "Balance: " + new_balance + "\n");
    fs_write(file, "================================\n");

    fs_fclose(file);

    player iPrintlnBold(scripts\zm\lang\lang::tr2("sq_9", amount, new_balance, player));

    log_bank_transaction(player, "WITHDRAW", amount, "Balance: " + new_balance);
}

bank_withdraw_all(player)
{
    
    
    player_id = player getGuid();

    current_balance = get_bank_balance_with_id(player_id);

    if (current_balance == "0")
    {
        player iPrintlnBold(scripts\zm\lang\lang::tr("sq_10", player));
        return;
    }

    amount_to_withdraw = 0;
    limit = 1000000;

    
    if (bigint_compare(current_balance, limit) == 1)
    {
        amount_to_withdraw = limit;
    }
    else
    {
        amount_to_withdraw = int(current_balance);
    }

    bank_withdraw(player, amount_to_withdraw);
}


bank_pay_player(payer, receiver_name, amount)
{
    if (!isDefined(amount) || amount <= 0)
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_1", payer));
        return;
    }

    if (payer.score < amount)
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_2", payer));
        return;
    }

    
    receiver = undefined;
    foreach (player in level.players)
    {
        if (isDefined(player) && isDefined(player.name) &&
            toLower(player.name) == toLower(receiver_name))
        {
            receiver = player;
            break;
        }
    }

    if (!isDefined(receiver))
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr1("sq_11", receiver_name, payer));
        return;
    }

    if (receiver == payer)
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_12", payer));
        return;
    }

    
    payer.score -= amount;
    receiver.score += amount;

    
    payer iPrintlnBold(scripts\zm\lang\lang::tr2("sq_pay_payer", amount, receiver.name, payer));
    receiver iPrintlnBold(scripts\zm\lang\lang::tr2("sq_pay_recv", amount, payer.name, receiver));
    

    log_bank_transaction(payer, "TRANSFER_SENT", amount, "To: " + receiver.name);
    log_bank_transaction(receiver, "TRANSFER_RECEIVED", amount, "From: " + payer.name);
}


bank_pay_to_guid(payer, target_guid, amount)
{
    if (!isDefined(amount) || amount <= 0)
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_1", payer));
        return;
    }

    if (payer.score < amount)
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_2", payer));
        return;
    }

    
    payer_guid_str = "" + payer getGuid();
    target_guid_str = "" + target_guid;
    if (target_guid_str == payer_guid_str)
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_13", payer));
        return;
    }

    
    filename = "bank/" + target_guid + ".txt";
    if (!fs_testfile(filename))
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_14", payer));
        return;
    }

    
    existing_file = fs_fopen(filename, "read");
    if (!isDefined(existing_file))
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_15", payer));
        return;
    }

    file_size = fs_length(existing_file);
    content = fs_read(existing_file, file_size);
    fs_fclose(existing_file);

    
    player_name = "Jugador " + target_guid; 
    lines = strTok(content, "\n");
    for (i = 0; i < lines.size; i++)
    {
        line = lines[i];
        if (isSubStr(line, "Jugador: "))
        {
            player_name = getSubStr(line, 9); 
            break;
        }
    }

    
    current_balance = get_bank_balance_with_id(target_guid);
    new_balance = bigint_add(current_balance, amount);

    
    updated_content = replace_line(content, "Balance:", "Balance: " + new_balance);

    
    file = fs_fopen(filename, "write");
    if (isDefined(file))
    {
        fs_write(file, updated_content);
        fs_fclose(file);
    }
    else
    {
        payer iPrintlnBold(scripts\zm\lang\lang::tr("sq_16", payer));
        return;
    }

    
    payer.score -= amount;

    
    payer iPrintlnBold(scripts\zm\lang\lang::tr2("sq_17", amount, player_name, payer));

    log_bank_transaction(payer, "TRANSFER_SENT_GUID", amount, "To GUID: " + target_guid);
}









save_menu_config(player, override_filename, save_settings_only)
{
    if (isDefined(save_settings_only) && save_settings_only)
        return save_menu_config_selective(player, true, false, false, override_filename);
        
    return save_menu_config_selective(player, true, true, true, override_filename);
}


save_settings_only(player)
{
    return save_menu_config_selective(player, true, false, false);
}


save_nightmode_only(player)
{
    return save_menu_config_selective(player, false, true, false);
}


save_map_only(player)
{
    return save_menu_config_selective(player, false, false, true);
}


save_language_only(player)
{
    player._saving_lang_only = true;
    res = save_menu_config_selective(player, false, false, false);
    player._saving_lang_only = undefined;
    return res;
}


save_menu_config_selective(player, save_settings, save_nightmode, save_map, override_filename)
{
    
    player_guid = player getGuid();

    
    filename = isDefined(override_filename) ? override_filename : "scriptdata/menu/" + player_guid + ".txt";

    
    existing_settings = spawnStruct();
    existing_nightmode = spawnStruct();
    existing_map = spawnStruct();
    
    if (fs_testfile(filename))
    {
        
        file_read = fs_fopen(filename, "read");
        if (isDefined(file_read))
        {
            file_size = fs_length(file_read);
            content = fs_read(file_read, file_size);
            fs_fclose(file_read);

            
            lines = strTok(content, "\n");
            foreach (line in lines)
            {
                if (isSubStr(line, "="))
                {
                    parts = strTok(line, "=");
                    if (parts.size >= 2)
                    {
                        key = parts[0];
                        value = parts[1];

                        
                        if (key == "language") existing_settings.language = value;
                        else if (key == "menu_style") existing_settings.menu_style = value;
                        else if (key == "sector_style") existing_settings.sector_style = value;
                        else if (key == "selector_style_index") existing_settings.selector_style_index = value;
                        else if (key == "font_position_index") existing_settings.font_position_index = value;
                        else if (key == "font_animation") existing_settings.font_animation = value;
                        else if (key == "transparency_index") existing_settings.transparency_index = value;
                        else if (key == "healthbar_zombie_bar_enabled") existing_settings.healthbar_zombie_bar_enabled = value;
                        else if (key == "menu_select_button_index") existing_settings.menu_select_button_index = value;
                        else if (key == "menu_down_button_index") existing_settings.menu_down_button_index = value;
                        else if (key == "menu_up_button_index") existing_settings.menu_up_button_index = value;
                        else if (key == "menu_cancel_button_index") existing_settings.menu_cancel_button_index = value;
                        else if (key == "menu_open_sound_index") existing_settings.menu_open_sound_index = value;
                        else if (key == "menu_close_sound_index") existing_settings.menu_close_sound_index = value;
                        else if (key == "menu_scroll_sound_index") existing_settings.menu_scroll_sound_index = value;
                        else if (key == "menu_select_sound_index") existing_settings.menu_select_sound_index = value;
                        else if (key == "custom_menu_width") existing_settings.custom_menu_width = value;
                        else if (key == "custom_menu_margin_x") existing_settings.custom_menu_margin_x = value;
                        else if (key == "custom_menu_margin_y") existing_settings.custom_menu_margin_y = value;
                        else if (key == "custom_menu_item_height") existing_settings.custom_menu_item_height = value;
                        else if (key == "custom_menu_header_height") existing_settings.custom_menu_header_height = value;
                        else if (key == "background_shader_index") existing_settings.background_shader_index = value;
                        else if (key == "header_shader_index") existing_settings.header_shader_index = value;
                        else if (key == "selection_shader_index") existing_settings.selection_shader_index = value;
                        else if (key == "menu_glow_enabled") existing_settings.menu_glow_enabled = value;
                        
                        else if (key == "night_mode_enabled") existing_nightmode.night_mode_enabled = value;
                        else if (key == "night_mode_filter") existing_nightmode.night_mode_filter = value;
                        else if (key == "night_mode_darkness") existing_nightmode.night_mode_darkness = value;
                        else if (key == "fog_enabled") existing_nightmode.fog_enabled = value;
                        
                        else if (key == "perk_unlimited") existing_map.perk_unlimited = value;
                        else if (key == "third_person") existing_map.third_person = value;
                        else if (key == "show_coords") existing_map.show_coords = value;
                        else if (key == "dev_password") existing_settings.dev_password = value;
                    }
                }
            }
        }
    }

    
    file = fs_fopen(filename, "write");

    if (!isDefined(file))
    {
        player iPrintlnBold("^1Error: No se pudo crear archivo de configuración");
        return false;
    }

    
    player_name = player.name;
    if (!isDefined(player_name) || player_name == "")
        player_name = "Unknown Player";

    
    current_time = getTime();

    
    fs_write(file, "================================\n");
    fs_write(file, "CONFIGURACION DEL MENU\n");
    fs_write(file, "================================\n");
    fs_write(file, "Jugador: " + player_name + "\n");
    fs_write(file, "GUID: " + player_guid + "\n");
    fs_write(file, "Fecha/Hora: " + current_time + "\n");
    fs_write(file, "\n");
    fs_write(file, "CONFIGURACION GUARDADA:\n");

    
    if (save_settings)
    {
        lang_value = isDefined(player.langLEN) ? player.langLEN : 0;
        menu_style = isDefined(player.menu_style_index) ? player.menu_style_index : 0;
        sector_style = isDefined(player.sector_style_index) ? player.sector_style_index : 0;
        selector_style = isDefined(player.selector_style_index) ? player.selector_style_index : 14;
        font_position = isDefined(player.font_position_index) ? player.font_position_index : 0;
        font_animation = isDefined(player.font_animation_index) ? player.font_animation_index : 0;
        transparency_index = isDefined(player.transparency_index) ? player.transparency_index : 0;
        healthbar_zombie_bar_enabled = isDefined(player.healthbar_zombie_bar_enabled) ? player.healthbar_zombie_bar_enabled : false;
        menu_select_button_index = isDefined(player.menu_select_button_index) ? player.menu_select_button_index : 0;
        menu_down_button_index = isDefined(player.menu_down_button_index) ? player.menu_down_button_index : 0;
        menu_up_button_index = isDefined(player.menu_up_button_index) ? player.menu_up_button_index : 0;
        menu_cancel_button_index = isDefined(player.menu_cancel_button_index) ? player.menu_cancel_button_index : 1;
        menu_open_sound_index = isDefined(player.menu_open_sound_index) ? player.menu_open_sound_index : 1;
        menu_close_sound_index = isDefined(player.menu_close_sound_index) ? player.menu_close_sound_index : 1;
        menu_scroll_sound_index = isDefined(player.menu_scroll_sound_index) ? player.menu_scroll_sound_index : 1;
        menu_select_sound_index = isDefined(player.menu_select_sound_index) ? player.menu_select_sound_index : 1;
        custom_menu_width = isDefined(player.custom_menu_width) ? player.custom_menu_width : 175;
        custom_menu_margin_x = isDefined(player.custom_menu_margin_x) ? player.custom_menu_margin_x : 0;
        custom_menu_margin_y = isDefined(player.custom_menu_margin_y) ? player.custom_menu_margin_y : 40;
        custom_menu_item_height = isDefined(player.custom_menu_item_height) ? player.custom_menu_item_height : 18;
        custom_menu_header_height = isDefined(player.custom_menu_header_height) ? player.custom_menu_header_height : 24;
        background_shader_index = isDefined(player.background_shader_index) ? player.background_shader_index : -1;
        header_shader_index = isDefined(player.header_shader_index) ? player.header_shader_index : -1;
        header_shader_index = isDefined(player.header_shader_index) ? player.header_shader_index : -1;
        selection_shader_index = isDefined(player.selection_shader_index) ? player.selection_shader_index : -1;
        menu_glow_enabled = isDefined(player.menu_glow_enabled) ? player.menu_glow_enabled : false;
        dev_password = isDefined(player.dev_password) ? player.dev_password : "admin";
    }
    else
    {
        
        if (isDefined(player._saving_lang_only) && player._saving_lang_only)
            lang_value = isDefined(player.langLEN) ? player.langLEN : 0;
        else
            lang_value = isDefined(existing_settings.language) ? int(existing_settings.language) : 0;
        menu_style = isDefined(existing_settings.menu_style) ? int(existing_settings.menu_style) : 0;
        sector_style = isDefined(existing_settings.sector_style) ? int(existing_settings.sector_style) : 0;
        selector_style = isDefined(existing_settings.selector_style_index) ? int(existing_settings.selector_style_index) : 14;
        font_position = isDefined(existing_settings.font_position_index) ? int(existing_settings.font_position_index) : 0;
        font_animation = isDefined(existing_settings.font_animation) ? int(existing_settings.font_animation) : 0;
        transparency_index = isDefined(existing_settings.transparency_index) ? int(existing_settings.transparency_index) : 0;
        healthbar_zombie_bar_enabled = isDefined(existing_settings.healthbar_zombie_bar_enabled) ? string_to_bool(existing_settings.healthbar_zombie_bar_enabled) : false;
        menu_select_button_index = isDefined(existing_settings.menu_select_button_index) ? int(existing_settings.menu_select_button_index) : 0;
        menu_down_button_index = isDefined(existing_settings.menu_down_button_index) ? int(existing_settings.menu_down_button_index) : 0;
        menu_up_button_index = isDefined(existing_settings.menu_up_button_index) ? int(existing_settings.menu_up_button_index) : 0;
        menu_cancel_button_index = isDefined(existing_settings.menu_cancel_button_index) ? int(existing_settings.menu_cancel_button_index) : 1;
        menu_open_sound_index = isDefined(existing_settings.menu_open_sound_index) ? int(existing_settings.menu_open_sound_index) : 1;
        menu_close_sound_index = isDefined(existing_settings.menu_close_sound_index) ? int(existing_settings.menu_close_sound_index) : 1;
        menu_scroll_sound_index = isDefined(existing_settings.menu_scroll_sound_index) ? int(existing_settings.menu_scroll_sound_index) : 1;
        menu_select_sound_index = isDefined(existing_settings.menu_select_sound_index) ? int(existing_settings.menu_select_sound_index) : 1;
        custom_menu_width = isDefined(existing_settings.custom_menu_width) ? int(existing_settings.custom_menu_width) : 175;
        custom_menu_margin_x = isDefined(existing_settings.custom_menu_margin_x) ? int(existing_settings.custom_menu_margin_x) : 0;
        custom_menu_margin_y = isDefined(existing_settings.custom_menu_margin_y) ? int(existing_settings.custom_menu_margin_y) : 40;
        custom_menu_item_height = isDefined(existing_settings.custom_menu_item_height) ? int(existing_settings.custom_menu_item_height) : 18;
        custom_menu_header_height = isDefined(existing_settings.custom_menu_header_height) ? int(existing_settings.custom_menu_header_height) : 24;
        background_shader_index = isDefined(existing_settings.background_shader_index) ? int(existing_settings.background_shader_index) : -1;
        header_shader_index = isDefined(existing_settings.header_shader_index) ? int(existing_settings.header_shader_index) : -1;
        header_shader_index = isDefined(existing_settings.header_shader_index) ? int(existing_settings.header_shader_index) : -1;
        selection_shader_index = isDefined(existing_settings.selection_shader_index) ? int(existing_settings.selection_shader_index) : -1;
        menu_glow_enabled = isDefined(existing_settings.menu_glow_enabled) ? string_to_bool(existing_settings.menu_glow_enabled) : false;
        dev_password = isDefined(existing_settings.dev_password) ? existing_settings.dev_password : "admin";
    }

    fs_write(file, "language=" + lang_value + "\n");
    
    lang_def_val = (isDefined(player.language_defined) && player.language_defined) ? "1" : "0";
    fs_write(file, "language_defined=" + lang_def_val + "\n");
    
    fs_write(file, "menu_style=" + menu_style + "\n");
    fs_write(file, "sector_style=" + sector_style + "\n");
    fs_write(file, "selector_style_index=" + selector_style + "\n");
    fs_write(file, "font_position_index=" + font_position + "\n");
    fs_write(file, "font_animation=" + font_animation + "\n");
    fs_write(file, "transparency_index=" + transparency_index + "\n");
    fs_write(file, "healthbar_zombie_bar_enabled=" + healthbar_zombie_bar_enabled + "\n");
    fs_write(file, "menu_select_button_index=" + menu_select_button_index + "\n");
    fs_write(file, "menu_down_button_index=" + menu_down_button_index + "\n");
    fs_write(file, "menu_up_button_index=" + menu_up_button_index + "\n");
    fs_write(file, "menu_cancel_button_index=" + menu_cancel_button_index + "\n");
    fs_write(file, "menu_open_sound_index=" + menu_open_sound_index + "\n");
    fs_write(file, "menu_close_sound_index=" + menu_close_sound_index + "\n");
    fs_write(file, "menu_scroll_sound_index=" + menu_scroll_sound_index + "\n");
    fs_write(file, "menu_select_sound_index=" + menu_select_sound_index + "\n");
    fs_write(file, "custom_menu_width=" + custom_menu_width + "\n");
    fs_write(file, "custom_menu_margin_x=" + custom_menu_margin_x + "\n");
    fs_write(file, "custom_menu_margin_y=" + custom_menu_margin_y + "\n");
    fs_write(file, "custom_menu_item_height=" + custom_menu_item_height + "\n");
    fs_write(file, "custom_menu_header_height=" + custom_menu_header_height + "\n");
    fs_write(file, "background_shader_index=" + background_shader_index + "\n");
    fs_write(file, "header_shader_index=" + header_shader_index + "\n");
    fs_write(file, "selection_shader_index=" + selection_shader_index + "\n");
    fs_write(file, "menu_glow_enabled=" + (menu_glow_enabled ? "1" : "0") + "\n");
    fs_write(file, "dev_password=" + dev_password + "\n");

    
    
    
    fs_write(file, "\n");
    fs_write(file, "NIGHTMODE\n");
    fs_write(file, "\n");

    
    if (save_nightmode)
    {
        night_mode_enabled = isDefined(player.night_mode_enabled) ? player.night_mode_enabled : false;
        night_mode_filter = isDefined(player.night_mode_filter) ? player.night_mode_filter : 0;
        night_mode_darkness = isDefined(player.night_mode_darkness) ? player.night_mode_darkness : 0;
        fog_enabled = isDefined(player.fog_enabled) ? player.fog_enabled : false;
    }
    else
    {
        
        night_mode_enabled = isDefined(existing_nightmode.night_mode_enabled) ? string_to_bool(existing_nightmode.night_mode_enabled) : false;
        night_mode_filter = isDefined(existing_nightmode.night_mode_filter) ? int(existing_nightmode.night_mode_filter) : 0;
        night_mode_darkness = isDefined(existing_nightmode.night_mode_darkness) ? int(existing_nightmode.night_mode_darkness) : 0;
        fog_enabled = isDefined(existing_nightmode.fog_enabled) ? string_to_bool(existing_nightmode.fog_enabled) : false;
    }

    fs_write(file, "night_mode_enabled=" + (night_mode_enabled ? "1" : "0") + "\n");
    fs_write(file, "night_mode_filter=" + night_mode_filter + "\n");
    fs_write(file, "night_mode_darkness=" + night_mode_darkness + "\n");
    fs_write(file, "fog_enabled=" + (fog_enabled ? "1" : "0") + "\n");

    
    
    
    fs_write(file, "\n");
    fs_write(file, "PERKS\n");
    fs_write(file, "\n");

    
    
    if (isDefined(save_map) && save_map)
    {
        perk_unlimited = isDefined(player.perk_unlimite_active) ? player.perk_unlimite_active : false;
        third_person = isDefined(player.TPP) ? player.TPP : false;
        show_coords = isDefined(player.show_coords) ? player.show_coords : false;
    }
    else
    {
        
        perk_unlimited = isDefined(existing_map.perk_unlimited) ? string_to_bool(existing_map.perk_unlimited) : false;
        third_person = isDefined(existing_map.third_person) ? string_to_bool(existing_map.third_person) : false;
        show_coords = isDefined(existing_map.show_coords) ? string_to_bool(existing_map.show_coords) : false;
    }

    fs_write(file, "perk_unlimited=" + (perk_unlimited ? "1" : "0") + "\n");
    fs_write(file, "third_person=" + (third_person ? "1" : "0") + "\n");
    fs_write(file, "show_coords=" + (show_coords ? "1" : "0") + "\n");

    fs_write(file, "\n");
    fs_write(file, "================================\n");

    fs_fclose(file);

    
    if (isDefined(player) && isPlayer(player))
    {
        player iPrintlnBold("^2Configuración guardada exitosamente");
    }

    return true;
}


load_initial_identity(player)
{
    player_guid = player getGuid();
    filename = "scriptdata/menu/" + player_guid + ".txt";
    if (!fs_testfile(filename))
        return false;

    file = fs_fopen(filename, "read");
    if (!isDefined(file))
        return false;

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    lines = strTok(content, "\n");
    foreach (line in lines)
    {
        line = trim_string(line);
        if (line != "" && isSubStr(line, "="))
        {
            tokens = strTok(line, "=");
            if (tokens.size >= 2)
            {
                key = trim_string(tokens[0]);
                value = trim_string(tokens[1]);
                if (key == "language")
                    player.langLEN = int(value);
                else if (key == "language_defined")
                    player.language_defined = string_to_bool(value);
                else if (key == "dev_password")
                    player.dev_password = value;
            }
        }
    }
    return true;
}


load_menu_config(player, override_filename, apply_effects)
{
    if (!isDefined(apply_effects))
        apply_effects = true;
    
    player_guid = player getGuid();

    filename = isDefined(override_filename) ? override_filename : "scriptdata/menu/" + player_guid + ".txt";

    
    
    player.night_mode_enabled = false;
    player.fog_enabled = false;
    player.night_mode_filter = 0;
    player.night_mode_darkness = 0;
    
    
    player.perk_unlimite_active = false;
    player.TPP = false;
    player.show_coords = false;

    if (!fs_testfile(filename))
    {
        
        return false;
    }

    file = fs_fopen(filename, "read");

    if (!isDefined(file))
    {
        
        return false;
    }

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    
    lines = strTok(content, "\n");

    foreach (line in lines)
    {
        
        if (isSubStr(line, "="))
        {
            
            parts = strTok(line, "=");
            if (parts.size >= 2)
            {
                key = parts[0];
                value = parts[1];

                
                switch (key)
                {
                    case "language":
                        player.langLEN = int(value);
                        break;
                    case "language_defined":
                        player.language_defined = string_to_bool(value);
                        break;
                    case "dev_password":
                        player.dev_password = trim_string(value);
                        break;

                    case "menu_style":
                        player.menu_style_index = int(value);
                        
                        if (isDefined(player.apply_menu_style))
                        {
                            player thread [[player.apply_menu_style]](int(value));
                        }
                        break;

                    case "sector_style":
                        player.sector_style_index = int(value);
                        break;

                    case "selector_style_index":
                        player.selector_style_index = int(value);
                        break;

                    case "font_position_index":
                        player.font_position_index = int(value);
                        break;

                    case "font_animation":
                        player.font_animation_index = int(value);
                        break;

                    case "transparency_index":
                        player.transparency_index = int(value);
                        break;

                    case "healthbar_zombie_bar_enabled":
                        player.healthbar_zombie_bar_enabled = string_to_bool(value);
                        break;

                    case "menu_select_button_index":
                        player.menu_select_button_index = int(value);
                        break;

                    case "menu_down_button_index":
                        player.menu_down_button_index = int(value);
                        break;

                    case "menu_up_button_index":
                        player.menu_up_button_index = int(value);
                        break;

                    case "menu_cancel_button_index":
                        player.menu_cancel_button_index = int(value);
                        break;

                    case "menu_open_sound_index":
                        player.menu_open_sound_index = int(value);
                        break;

                    case "menu_close_sound_index":
                        player.menu_close_sound_index = int(value);
                        break;

                    case "menu_scroll_sound_index":
                        player.menu_scroll_sound_index = int(value);
                        break;

                    case "menu_select_sound_index":
                        player.menu_select_sound_index = int(value);
                        break;

                    case "custom_menu_width":
                        player.custom_menu_width = int(value);
                        break;

                    case "custom_menu_margin_x":
                        player.custom_menu_margin_x = int(value);
                        break;

                    case "custom_menu_margin_y":
                        player.custom_menu_margin_y = int(value);
                        break;

                    case "custom_menu_item_height":
                        player.custom_menu_item_height = int(value);
                        break;

                    case "custom_menu_header_height":
                        player.custom_menu_header_height = int(value);
                        break;

                    case "background_shader_index":
                        player.background_shader_index = int(value);
                        break;

                    case "header_shader_index":
                        player.header_shader_index = int(value);
                        break;

                    case "selection_shader_index":
                        player.selection_shader_index = int(value);
                        break;

                    case "menu_glow_enabled":
                        player.menu_glow_enabled = string_to_bool(value);
                        break;





                    case "night_mode_enabled":
                        player.night_mode_enabled = string_to_bool(value);
                        break;

                    case "night_mode_filter":
                        player.night_mode_filter = int(value);
                        break;

                    case "night_mode_darkness":
                        player.night_mode_darkness = int(value);
                        break;

                    case "fog_enabled":
                        player.fog_enabled = string_to_bool(value);
                        break;

                    
                    
                    
                    case "perk_unlimited":
                        player.perk_unlimite_active = string_to_bool(value);
                        break;

                    case "third_person":
                        player.TPP = string_to_bool(value);
                        break;

                    case "show_coords":
                        player.show_coords = string_to_bool(value);
                        break;
                }
            }
        }
    }

    if (!apply_effects)
        return true;

    
    wait 0.5;

    
    if (isDefined(player.night_mode_enabled) && player.night_mode_enabled)
    {
        if (isDefined(player.night_mode_filter))
        {
            player thread scripts\zm\night_mode::night_mode_toggle(player.night_mode_filter);
        }
    }
    else
    {
        player thread scripts\zm\night_mode::reset_all_night_mode_dvars();
    }
    
    if (isDefined(player.fog_enabled) && player.fog_enabled)
    {
        wait 0.2;
        player thread scripts\zm\night_mode::toggle_fog_saved();
    }

    
    if (isDefined(player.perk_unlimite_active) && player.perk_unlimite_active)
    {
        level.is_unlimited_perks = true;
        level.perk_purchase_limit = 9;
    }
    else
    {
        level.is_unlimited_perks = false;
        level.perk_purchase_limit = 4;
    }

    if (isDefined(player.TPP) && player.TPP)
    {
        player setclientthirdperson(1);
    }
    else
    {
        player setclientthirdperson(0);
    }

    if (isDefined(player.show_coords) && player.show_coords)
    {
        player thread scripts\zm\funciones\funciones_core::apply_show_coords_saved();
    }

    
    
    if (isDefined(player.perk_unlimite_active) && player.perk_unlimite_active)
    {
        wait 0.2;
        player thread scripts\zm\funciones\funciones_player::apply_perk_unlimited_saved();
    }

    
    if (isDefined(player.TPP) && player.TPP)
    {
        wait 0.2;
        player thread scripts\zm\funciones\funciones_player::apply_third_person_saved();
    }

    
    

    return true;
}


string_to_bool(str)
{
    if (str == "1" || tolower(str) == "true")
        return true;
    else
        return false;
}


has_saved_config(player)
{
    
    player_guid = player getGuid();

    filename = "scriptdata/menu/" + player_guid + ".txt";
    return fs_testfile(filename);
}


delete_menu_config(player)
{
    
    player_guid = player getGuid();

    filename = "scriptdata/menu/" + player_guid + ".txt";

    if (fs_testfile(filename))
    {
        
        
        file = fs_fopen(filename, "write");
        if (isDefined(file))
        {
            fs_write(file, "DELETED\n");
            fs_fclose(file);
            player iPrintlnBold("^3Configuración eliminada");
            return true;
        }
    }

    player iPrintlnBold("^1No se pudo eliminar la configuración");
    return false;
}




formatFloat(val, precision)
{
    str = "" + val;
    toks = strTok(str, ".");
    if (toks.size == 1)
        return str + ".00";
    
    dec = toks[1];
    if (dec.size > precision)
        dec = getSubStr(dec, 0, precision);
    else if (dec.size < precision)
    {
        for (i = dec.size; i < precision; i++)
            dec += "0";
    }
    
    return toks[0] + "." + dec;
}







save_teleport_point(player, point_name, origin, angles, category)
{
    player_guid = player getGuid();
    
    
    map_name = get_corrected_map_name(getDvar("mapname"));
    
    
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_teleport.txt";
    
    
    line_data = point_name + "|";
    line_data += origin[0] + "," + origin[1] + "," + origin[2] + "|";
    line_data += angles[0] + "," + angles[1] + "," + angles[2] + "|";
    line_data += (isDefined(category) ? category : "") + "\n";
    
    
    file = fs_fopen(filename, "append");
    if (!isDefined(file))
    {
        return false;
    }
    
    fs_write(file, line_data);
    fs_fclose(file);
    
    return true;
}


load_teleport_points(player)
{
    player_guid = player getGuid();
    
    
    map_name = get_corrected_map_name(getDvar("mapname"));
    
    
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_teleport.txt";
    
    
    player.teleport_points = [];
    player.teleport_names = [];
    player.teleport_categories_map = []; 
    player.teleport_count = 0;
    
    
    if (!fs_testfile(filename))
    {
        return 0;
    }
    
    file = fs_fopen(filename, "read");
    if (!isDefined(file))
    {
        return 0;
    }
    
    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);
    
    
    lines = strTok(content, "\n");
    count = 0;
    
    foreach (line in lines)
    {
        if (isSubStr(line, "|"))
        {
            parts = strTok(line, "|");
            if (parts.size >= 3)
            {
                
                point_name = parts[0];
                
                origin_str = strTok(parts[1], ",");
                if (origin_str.size >= 3)
                {
                    origin = (float(origin_str[0]), float(origin_str[1]), float(origin_str[2]));
                }
                else continue;
                
                angles_str = strTok(parts[2], ",");
                if (angles_str.size >= 3)
                {
                    angles = (float(angles_str[0]), float(angles_str[1]), float(angles_str[2]));
                }
                else continue;
                
                category = "";
                if (parts.size >= 4)
                {
                    category = parts[3];
                }
                
                
                point_data = spawnStruct();
                point_data.origin = origin;
                point_data.angles = angles;
                point_data.category = category;
                
                
                player.teleport_points[count] = point_data;
                player.teleport_names[count] = point_name;
                count++;
            }
        }
    }
    
    player.teleport_count = count;
    return count;
}


delete_teleport_point_persistent(player, point_name)
{
    player_guid = player getGuid();
    
    
    map_name = get_corrected_map_name(getDvar("mapname"));
    
    
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_teleport.txt";
    
    
    if (!fs_testfile(filename))
    {
        return false;
    }
    
    
    file_read = fs_fopen(filename, "read");
    if (!isDefined(file_read))
    {
        return false;
    }
    
    file_size = fs_length(file_read);
    content = fs_read(file_read, file_size);
    fs_fclose(file_read);
    
    
    lines = strTok(content, "\n");
    new_content = "";
    found = false;
    
    foreach (line in lines)
    {
        if (isSubStr(line, "|"))
        {
            parts = strTok(line, "|");
            if (parts.size >= 3 && parts[0] == point_name)
            {
                
                found = true;
                continue;
            }
        }
        
        
        if (line != "")
        {
            new_content += line + "\n";
        }
    }
    
    if (!found)
    {
        return false; 
    }
    
    
    file_write = fs_fopen(filename, "write");
    if (!isDefined(file_write))
    {
        return false;
    }
    
    fs_write(file_write, new_content);
    fs_fclose(file_write);
    
    return true;
}


delete_all_teleport_points_persistent(player)
{
    player_guid = player getGuid();
    
    
    map_name = get_corrected_map_name(getDvar("mapname"));
    
    
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_teleport.txt";
    
    
    if (!fs_testfile(filename))
    {
        return false;
    }
    
    
    file = fs_fopen(filename, "write");
    if (!isDefined(file))
    {
        return false;
    }
    
    fs_write(file, "");
    fs_fclose(file);
    
    return true;
}





save_teleport_category(player, category_name)
{
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_categories.txt";
    
    
    if (fs_testfile(filename))
    {
        file_read = fs_fopen(filename, "read");
        if (isDefined(file_read))
        {
            file_size = fs_length(file_read);
            content = fs_read(file_read, file_size);
            fs_fclose(file_read);
            
            categories = strTok(content, "\n");
            foreach (cat in categories)
            {
                if (cat == category_name) return false;
            }
        }
    }
    
    file = fs_fopen(filename, "append");
    if (!isDefined(file)) return false;
    
    fs_write(file, category_name + "\n");
    fs_fclose(file);
    return true;
}

load_teleport_categories(player)
{
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_categories.txt";
    
    player.teleport_categories = [];
    
    if (!fs_testfile(filename)) return [];
    
    file = fs_fopen(filename, "read");
    if (!isDefined(file)) return [];
    
    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);
    
    player.teleport_categories = strTok(content, "\n");
    return player.teleport_categories;
}

delete_teleport_category_persistent(player, category_name)
{
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_categories.txt";
    
    if (!fs_testfile(filename)) return false;
    
    file_read = fs_fopen(filename, "read");
    file_size = fs_length(file_read);
    content = fs_read(file_read, file_size);
    fs_fclose(file_read);
    
    lines = strTok(content, "\n");
    new_content = "";
    found = false;
    
    foreach (line in lines)
    {
        if (line == category_name)
        {
            found = true;
            continue;
        }
        new_content += line + "\n";
    }
    
    if (!found) return false;
    
    file_write = fs_fopen(filename, "write");
    fs_write(file_write, new_content);
    fs_fclose(file_write);
    
    
    update_all_points_remove_category(player, category_name);
    
    return true;
}

update_point_category_persistent(player, point_name, category_name)
{
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_teleport.txt";
    
    if (!fs_testfile(filename)) return false;
    
    file_read = fs_fopen(filename, "read");
    file_size = fs_length(file_read);
    content = fs_read(file_read, file_size);
    fs_fclose(file_read);
    
    lines = strTok(content, "\n");
    new_content = "";
    found = false;
    
    foreach (line in lines)
    {
        if (isSubStr(line, "|"))
        {
            parts = strTok(line, "|");
            if (parts.size >= 3 && parts[0] == point_name)
            {
                
                category = (isDefined(category_name) ? category_name : "");
                new_line = parts[0] + "|" + parts[1] + "|" + parts[2] + "|" + category + "\n";
                new_content += new_line;
                found = true;
                continue;
            }
        }
        new_content += line + "\n";
    }
    
    if (!found) return false;
    
    file_write = fs_fopen(filename, "write");
    fs_write(file_write, new_content);
    fs_fclose(file_write);
    return true;
}

update_all_points_remove_category(player, category_name)
{
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/teleport/" + player_guid + "/" + map_name + "_teleport.txt";
    
    if (!fs_testfile(filename)) return;
    
    file_read = fs_fopen(filename, "read");
    file_size = fs_length(file_read);
    content = fs_read(file_read, file_size);
    fs_fclose(file_read);
    
    lines = strTok(content, "\n");
    new_content = "";
    modified = false;
    
    foreach (line in lines)
    {
        if (isSubStr(line, "|"))
        {
            parts = strTok(line, "|");
            if (parts.size >= 4 && parts[3] == category_name)
            {
                new_line = parts[0] + "|" + parts[1] + "|" + parts[2] + "|\n";
                new_content += new_line;
                modified = true;
                continue;
            }
        }
        new_content += line + "\n";
    }
    
    if (modified)
    {
        file_write = fs_fopen(filename, "write");
        fs_write(file_write, new_content);
        fs_fclose(file_write);
    }
}





load_custom_dev_categories(player)
{
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/dev_menu/" + player_guid + "/" + map_name + "_dev_categories.txt";

    categories = [];
    if (!fs_testfile(filename))
        return categories;

    file = fs_fopen(filename, "read");
    if (!isDefined(file))
        return categories;

    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);

    raw_lines = strTok(content, "\n");
    foreach (line in raw_lines)
    {
        cat = trim_string(line);
        if (cat != "")
            categories[categories.size] = cat;
    }
    return categories;
}

save_custom_dev_category(player, category_name)
{
    category_name = trim_string(category_name);
    if (category_name == "" || isSubStr(category_name, "|"))
        return false;

    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/dev_menu/" + player_guid + "/" + map_name + "_dev_categories.txt";

    existing = load_custom_dev_categories(player);
    foreach (cat in existing)
    {
        if (toLower(cat) == toLower(category_name))
            return false;
    }

    file = fs_fopen(filename, "append");
    if (!isDefined(file))
        return false;

    fs_write(file, category_name + "\n");
    fs_fclose(file);
    return true;
}

delete_custom_dev_category_persistent(player, category_name)
{
    category_name = trim_string(category_name);
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    cat_file = "scriptdata/dev_menu/" + player_guid + "/" + map_name + "_dev_categories.txt";
    items_file = "scriptdata/dev_menu/" + player_guid + "/" + map_name + "_dev_items.txt";

    found = false;
    if (fs_testfile(cat_file))
    {
        existing = load_custom_dev_categories(player);
        new_content = "";
        foreach (cat in existing)
        {
            if (cat == category_name)
            {
                found = true;
                continue;
            }
            if (cat != "")
                new_content += cat + "\n";
        }
        fw = fs_fopen(cat_file, "write");
        if (isDefined(fw))
        {
            fs_write(fw, new_content);
            fs_fclose(fw);
        }
    }

    // Also remove all items belonging to this category
    if (fs_testfile(items_file))
    {
        fr = fs_fopen(items_file, "read");
        if (isDefined(fr))
        {
            raw = fs_read(fr, fs_length(fr));
            fs_fclose(fr);
            lines = strTok(raw, "\n");
            new_items = "";
            prefix = "ITEM|" + category_name + "|";
            foreach (line in lines)
            {
                tline = trim_string(line);
                if (tline == "" || isSubStr(tline, prefix))
                    continue;
                new_items += tline + "\n";
            }
            fw2 = fs_fopen(items_file, "write");
            if (isDefined(fw2))
            {
                fs_write(fw2, new_items);
                fs_fclose(fw2);
            }
        }
    }

    return found;
}

load_custom_dev_items(player, category_name)
{
    category_name = trim_string(category_name);
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/dev_menu/" + player_guid + "/" + map_name + "_dev_items.txt";

    items = [];
    if (!fs_testfile(filename))
        return items;

    file = fs_fopen(filename, "read");
    if (!isDefined(file))
        return items;

    content = fs_read(file, fs_length(file));
    fs_fclose(file);

    lines = strTok(content, "\n");
    prefix = "ITEM|" + category_name + "|";
    foreach (line in lines)
    {
        tline = trim_string(line);
        if (isSubStr(tline, prefix))
        {
            parts = strTok(tline, "|");
            if (parts.size >= 3 && parts[1] == category_name)
            {
                if (parts.size >= 4 && parts[2] == "WPN")
                    items[items.size] = "WPN|" + trim_string(parts[3]);
                else
                    items[items.size] = trim_string(parts[2]);
            }
        }
    }
    return items;
}

save_custom_dev_item(player, category_name, function_key)
{
    category_name = trim_string(category_name);
    function_key = trim_string(function_key);
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/dev_menu/" + player_guid + "/" + map_name + "_dev_items.txt";

    existing = load_custom_dev_items(player, category_name);
    foreach (item in existing)
    {
        if (item == function_key)
            return false;
    }

    file = fs_fopen(filename, "append");
    if (!isDefined(file))
        return false;

    fs_write(file, "ITEM|" + category_name + "|" + function_key + "\n");
    fs_fclose(file);
    return true;
}

remove_custom_dev_item_persistent(player, category_name, function_key)
{
    category_name = trim_string(category_name);
    function_key = trim_string(function_key);
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/dev_menu/" + player_guid + "/" + map_name + "_dev_items.txt";

    if (!fs_testfile(filename))
        return false;

    file_read = fs_fopen(filename, "read");
    if (!isDefined(file_read))
        return false;
    content = fs_read(file_read, fs_length(file_read));
    fs_fclose(file_read);

    lines = strTok(content, "\n");
    new_content = "";
    found = false;
    target_line = "ITEM|" + category_name + "|" + function_key;

    foreach (line in lines)
    {
        tline = trim_string(line);
        if (tline == target_line)
        {
            found = true;
            continue;
        }
        if (tline != "")
            new_content += tline + "\n";
    }

    if (!found)
        return false;

    file_write = fs_fopen(filename, "write");
    if (isDefined(file_write))
    {
        fs_write(file_write, new_content);
        fs_fclose(file_write);
        return true;
    }
    return false;
}

save_menu_profile(player, profile_name)
{
    player_guid = player getGuid();
    filename = "scriptdata/profiles/" + player_guid + "/" + profile_name + ".txt";
    
    success = save_menu_config_selective(player, true, true, true, filename);
    if (success)
    {
        add_profile_to_manifest(player, profile_name);
    }
    return success;
}

create_clean_menu_profile(player, profile_name)
{
    player_guid = player getGuid();
    filename = "scriptdata/profiles/" + player_guid + "/" + profile_name + ".txt";
    
    file = fs_fopen(filename, "write");
    if (!isDefined(file))
    {
        player iPrintlnBold("^1Error: No se pudo crear el perfil");
        return false;
    }
    
    player_name = isDefined(player.name) && player.name != "" ? player.name : "Unknown Player";
    lang_value = isDefined(player.langLEN) ? player.langLEN : 0;
    lang_def_val = (isDefined(player.language_defined) && player.language_defined) ? "1" : "0";
    dev_password = isDefined(player.dev_password) ? player.dev_password : "admin";
    
    fs_write(file, "================================\n");
    fs_write(file, "CONFIGURACION DEL MENU\n");
    fs_write(file, "================================\n");
    fs_write(file, "Jugador: " + player_name + "\n");
    fs_write(file, "GUID: " + player_guid + "\n");
    fs_write(file, "Fecha/Hora: " + getTime() + "\n\n");
    fs_write(file, "CONFIGURACION GUARDADA:\n");
    fs_write(file, "language=" + lang_value + "\n");
    fs_write(file, "language_defined=" + lang_def_val + "\n");
    fs_write(file, "menu_style=5\n");
    fs_write(file, "sector_style=0\n");
    fs_write(file, "selector_style_index=14\n");
    fs_write(file, "font_position_index=0\n");
    fs_write(file, "font_animation=0\n");
    fs_write(file, "transparency_index=0\n");
    fs_write(file, "healthbar_zombie_bar_enabled=0\n");
    fs_write(file, "menu_select_button_index=0\n");
    fs_write(file, "menu_down_button_index=0\n");
    fs_write(file, "menu_up_button_index=0\n");
    fs_write(file, "menu_cancel_button_index=1\n");
    fs_write(file, "menu_open_sound_index=1\n");
    fs_write(file, "menu_close_sound_index=1\n");
    fs_write(file, "menu_scroll_sound_index=1\n");
    fs_write(file, "menu_select_sound_index=2\n");
    fs_write(file, "custom_menu_width=175\n");
    fs_write(file, "custom_menu_margin_x=0\n");
    fs_write(file, "custom_menu_margin_y=40\n");
    fs_write(file, "custom_menu_item_height=18\n");
    fs_write(file, "custom_menu_header_height=24\n");
    fs_write(file, "background_shader_index=-1\n");
    fs_write(file, "header_shader_index=-1\n");
    fs_write(file, "selection_shader_index=-1\n");
    fs_write(file, "menu_glow_enabled=0\n");
    fs_write(file, "dev_password=" + dev_password + "\n\n");
    fs_write(file, "NIGHTMODE\n\n");
    fs_write(file, "night_mode_enabled=0\n");
    fs_write(file, "night_mode_filter=0\n");
    fs_write(file, "night_mode_darkness=0\n");
    fs_write(file, "fog_enabled=0\n\n");
    fs_write(file, "PERKS\n\n");
    fs_write(file, "perk_unlimited=0\n");
    fs_write(file, "third_person=0\n");
    fs_write(file, "show_coords=0\n");
    
    fs_fclose(file);
    add_profile_to_manifest(player, profile_name);
    return true;
}

save_menu_profile_selective(player, profile_name, save_settings, save_nightmode, save_map)
{
    player_guid = player getGuid();
    filename = "scriptdata/profiles/" + player_guid + "/" + profile_name + ".txt";
    
    success = save_menu_config_selective(player, save_settings, save_nightmode, save_map, filename);
    if (success)
    {
        add_profile_to_manifest(player, profile_name);
    }
    return success;
}

load_menu_profile(player, profile_name)
{
    player_guid = player getGuid();
    filename = "scriptdata/profiles/" + player_guid + "/" + profile_name + ".txt";
    return load_menu_config(player, filename);
}

get_player_profiles(player)
{
    player_guid = player getGuid();
    dir = "scriptdata/profiles/" + player_guid;
    manifest = dir + "/manifest.txt";
    
    if (!fs_testfile(manifest))
        return [];
    
    file = fs_fopen(manifest, "read");
    if (!isDefined(file))
        return [];
    
    size = fs_length(file);
    if (size == 0)
    {
        fs_fclose(file);
        return [];
    }
    
    content = fs_read(file, size);
    fs_fclose(file);
    
    return strTok(content, "\n");
}

add_profile_to_manifest(player, profile_name)
{
    player_guid = player getGuid();
    dir = "scriptdata/profiles/" + player_guid;
    manifest = dir + "/manifest.txt";
    
    profiles = get_player_profiles(player);
    foreach (p in profiles)
    {
        if (p == profile_name)
            return true;
    }
    
    file = fs_fopen(manifest, "append");
    if (!isDefined(file))
        return false;
        
    fs_write(file, profile_name + "\n");
    fs_fclose(file);
    return true;
}

delete_menu_profile(player, profile_name)
{
    player_guid = player getGuid();
    dir = "scriptdata/profiles/" + player_guid;
    manifest = dir + "/manifest.txt";
    
    profiles = get_player_profiles(player);
    new_content = "";
    found = false;
    
    foreach (p in profiles)
    {
        if (p == profile_name)
        {
            found = true;
            continue;
        }
        
        if (p != "")
            new_content += p + "\n";
    }
    
    if (!found)
        return false;
        
    file = fs_fopen(manifest, "write");
    if (isDefined(file))
    {
        fs_write(file, new_content);
        fs_fclose(file);
        return true;
    }
    return false;
}





save_match_config(player, config_name, source_obj)
{
    if (!isDefined(source_obj))
        source_obj = player;
        
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    dir = "scriptdata/config_gods/" + player_guid;
    filename = dir + "/" + map_name + "_" + config_name + ".txt";
    
    file = fs_fopen(filename, "write");
    if (!isDefined(file))
        return false;
        
    
    health = isDefined(source_obj.maxhealth) ? source_obj.maxhealth : 100;
    score = isDefined(source_obj.score) ? source_obj.score : 500;
    box_cost = isDefined(source_obj.box_cost) ? source_obj.box_cost : 950;
    
    fs_write(file, "max_health=" + health + "\n");
    fs_write(file, "starting_score=" + score + "\n");
    fs_write(file, "box_cost=" + box_cost + "\n");
    
    current_map = getDvar("ui_zm_mapstartlocation");
    fs_write(file, "map=" + current_map + "\n");
    
    
    if (isDefined(source_obj.start_weapon))
    {
        fs_write(file, "start_weapon=" + source_obj.start_weapon + "\n");
        upgraded_val = (isDefined(source_obj.start_weapon_upgraded) && source_obj.start_weapon_upgraded) ? "1" : "0";
        fs_write(file, "start_weapon_upgraded=" + upgraded_val + "\n");
        if (isDefined(source_obj.start_weapon_camo))
            fs_write(file, "start_weapon_camo=" + source_obj.start_weapon_camo + "\n");
    }
    
    if (isDefined(source_obj.start_perks))
        fs_write(file, "start_perks=" + source_obj.start_perks + "\n");

    start_round = isDefined(source_obj.start_round) ? source_obj.start_round : 1;
    cfg_godmode = (isDefined(source_obj.cfg_godmode) && source_obj.cfg_godmode) ? 1 : 0;
    cfg_unlimited_ammo = (isDefined(source_obj.cfg_unlimited_ammo) && source_obj.cfg_unlimited_ammo) ? 1 : 0;
    cfg_perk_unlimited = (isDefined(source_obj.cfg_perk_unlimited) && source_obj.cfg_perk_unlimited) ? 1 : 0;
    cfg_speed_x2 = (isDefined(source_obj.cfg_speed_x2) && source_obj.cfg_speed_x2) ? 1 : 0;
    cfg_timescale_idx = isDefined(source_obj.cfg_timescale_idx) ? source_obj.cfg_timescale_idx : 0;
    cfg_zombie_speed_idx = isDefined(source_obj.cfg_zombie_speed_idx) ? source_obj.cfg_zombie_speed_idx : 0;
    cfg_zombie_limit_idx = isDefined(source_obj.cfg_zombie_limit_idx) ? source_obj.cfg_zombie_limit_idx : 0;
    cfg_zombie_delay_idx = isDefined(source_obj.cfg_zombie_delay_idx) ? source_obj.cfg_zombie_delay_idx : 0;
    cfg_power_on = (isDefined(source_obj.cfg_power_on) && source_obj.cfg_power_on) ? 1 : 0;
    cfg_doors_open = (isDefined(source_obj.cfg_doors_open) && source_obj.cfg_doors_open) ? 1 : 0;
    cfg_debris_open = (isDefined(source_obj.cfg_debris_open) && source_obj.cfg_debris_open) ? 1 : 0;
    cfg_bots_count = isDefined(source_obj.cfg_bots_count) ? source_obj.cfg_bots_count : 0;
    cfg_bots_godmode = (isDefined(source_obj.cfg_bots_godmode) && source_obj.cfg_bots_godmode) ? 1 : 0;
    cfg_bots_ai = (!isDefined(source_obj.cfg_bots_ai) || source_obj.cfg_bots_ai) ? 1 : 0;
    cfg_fov = isDefined(source_obj.cfg_fov) ? source_obj.cfg_fov : 65;
    cfg_third_person = (isDefined(source_obj.cfg_third_person) && source_obj.cfg_third_person) ? 1 : 0;
    cfg_tpp_angle = isDefined(source_obj.cfg_tpp_angle) ? source_obj.cfg_tpp_angle : 0;
    cfg_fog_disable = (isDefined(source_obj.cfg_fog_disable) && source_obj.cfg_fog_disable) ? 1 : 0;
    cfg_visionset_idx = isDefined(source_obj.cfg_visionset_idx) ? source_obj.cfg_visionset_idx : 5;

    fs_write(file, "start_round=" + start_round + "\n");
    fs_write(file, "cfg_godmode=" + cfg_godmode + "\n");
    fs_write(file, "cfg_unlimited_ammo=" + cfg_unlimited_ammo + "\n");
    fs_write(file, "cfg_perk_unlimited=" + cfg_perk_unlimited + "\n");
    fs_write(file, "cfg_speed_x2=" + cfg_speed_x2 + "\n");
    fs_write(file, "cfg_timescale_idx=" + cfg_timescale_idx + "\n");
    fs_write(file, "cfg_zombie_speed_idx=" + cfg_zombie_speed_idx + "\n");
    fs_write(file, "cfg_zombie_limit_idx=" + cfg_zombie_limit_idx + "\n");
    fs_write(file, "cfg_zombie_delay_idx=" + cfg_zombie_delay_idx + "\n");
    fs_write(file, "cfg_power_on=" + cfg_power_on + "\n");
    fs_write(file, "cfg_doors_open=" + cfg_doors_open + "\n");
    fs_write(file, "cfg_debris_open=" + cfg_debris_open + "\n");
    fs_write(file, "cfg_bots_count=" + cfg_bots_count + "\n");
    fs_write(file, "cfg_bots_godmode=" + cfg_bots_godmode + "\n");
    fs_write(file, "cfg_bots_ai=" + cfg_bots_ai + "\n");
    fs_write(file, "cfg_fov=" + cfg_fov + "\n");
    fs_write(file, "cfg_third_person=" + cfg_third_person + "\n");
    fs_write(file, "cfg_tpp_angle=" + cfg_tpp_angle + "\n");
    fs_write(file, "cfg_fog_disable=" + cfg_fog_disable + "\n");
    fs_write(file, "cfg_visionset_idx=" + cfg_visionset_idx + "\n");
    
    fs_fclose(file);
    add_match_config_to_manifest(player, config_name);
    return true;
}

save_match_config_from_temp(player, config_name)
{
    if (!isDefined(player.temp_config)) return false;
    return save_match_config(player, config_name, player.temp_config);
}


load_match_config(player, config_name, apply_now)
{
    if (!isDefined(apply_now))
        apply_now = true;
        
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    filename = "scriptdata/config_gods/" + player_guid + "/" + map_name + "_" + config_name + ".txt";
    
    if (!fs_testfile(filename))
        return false;
        
    file = fs_fopen(filename, "read");
    if (!isDefined(file))
        return false;
        
    file_size = fs_length(file);
    content = fs_read(file, file_size);
    fs_fclose(file);
    
    lines = strTok(content, "\n");
    
    
    if (!apply_now)
    {
        if (!isDefined(player.temp_config))
            player.temp_config = spawnStruct();
        
        target = player.temp_config;
        
        if (!isDefined(target.maxhealth)) target.maxhealth = player.maxhealth;
        if (!isDefined(target.score)) target.score = player.score;
        if (!isDefined(target.box_cost)) target.box_cost = player.box_cost;
    }
    else
    {
        target = player;
        if (!isDefined(player.perk_costs))
            player.perk_costs = [];
    }

    foreach (line in lines)
    {
        if (isSubStr(line, "="))
        {
            parts = strTok(line, "=");
            if (parts.size >= 2)
            {
                key = parts[0];
                val_str = parts[1];
                
                if (key == "start_weapon") 
                {
                    target.start_weapon = trim_string(val_str);
                }
                else if (key == "start_weapon_upgraded") 
                {
                    target.start_weapon_upgraded = (val_str == "1");
                }
                else
                {
                    val = int(val_str);
                    if (key == "max_health") target.maxhealth = val;
                    else if (key == "starting_score") target.score = val;
                    else if (key == "box_cost") target.box_cost = val;
                    else if (key == "start_weapon_camo") target.start_weapon_camo = val;
                    else if (key == "start_round") target.start_round = val;
                    else if (key == "cfg_godmode") target.cfg_godmode = (val == 1);
                    else if (key == "cfg_unlimited_ammo") target.cfg_unlimited_ammo = (val == 1);
                    else if (key == "cfg_perk_unlimited") target.cfg_perk_unlimited = (val == 1);
                    else if (key == "cfg_speed_x2") target.cfg_speed_x2 = (val == 1);
                    else if (key == "cfg_timescale_idx") target.cfg_timescale_idx = val;
                    else if (key == "cfg_zombie_speed_idx") target.cfg_zombie_speed_idx = val;
                    else if (key == "cfg_zombie_limit_idx") target.cfg_zombie_limit_idx = val;
                    else if (key == "cfg_zombie_delay_idx") target.cfg_zombie_delay_idx = val;
                    else if (key == "cfg_power_on") target.cfg_power_on = (val == 1);
                    else if (key == "cfg_doors_open") target.cfg_doors_open = (val == 1);
                    else if (key == "cfg_debris_open") target.cfg_debris_open = (val == 1);
                    else if (key == "cfg_bots_count") target.cfg_bots_count = val;
                    else if (key == "cfg_bots_godmode") target.cfg_bots_godmode = (val == 1);
                    else if (key == "cfg_bots_ai") target.cfg_bots_ai = (val == 1);
                    else if (key == "cfg_fov") target.cfg_fov = val;
                    else if (key == "cfg_third_person") target.cfg_third_person = (val == 1);
                    else if (key == "cfg_tpp_angle") target.cfg_tpp_angle = val;
                    else if (key == "cfg_fog_disable") target.cfg_fog_disable = (val == 1);
                    else if (key == "cfg_visionset_idx") target.cfg_visionset_idx = val;
                }
                
                
                if (key == "start_perks")
                {
                    target.start_perks = trim_string(val_str);
                }
            }
        }
    }
    
    
    if (apply_now)
    {
        
        player.current_match_config_name = config_name;
        player thread apply_match_config_settings();
    }

    return true;
}

apply_match_config_settings()
{
    self endon("disconnect");

    if (isDefined(self.maxhealth) && self.maxhealth >= 1)
    {
        self setMaxHealth(self.maxhealth);
        self.health = self.maxhealth;
    }

    if (isDefined(self.score) && self.score >= 0)
    {
        self.pers["score"] = self.score;
    }

    if (isDefined(self.box_cost) && self.box_cost >= 0)
    {
        level.zombie_treasure_chest_cost = self.box_cost;
        if (isDefined(level.chests))
        {
            foreach (chest in level.chests)
            {
                if (isDefined(chest))
                    chest.zombie_cost = self.box_cost;
            }
        }
    }

    if (isDefined(self.start_weapon) && self.start_weapon != "")
    {
        self takeAllWeapons();
        weapon_to_give = self.start_weapon;

        if (weapon_to_give == "random")
        {
            if (isDefined(level.weaponList) && level.weaponList.size > 0)
            {
                rand_idx = randomInt(level.weaponList.size);
                weapon_to_give = level.weaponList[rand_idx];
                if (!isDefined(weapon_to_give)) weapon_to_give = level.weaponList[0];
            }
            else
            {
                weapon_to_give = "m1911_zm";
            }
        }

        self giveWeapon(weapon_to_give);
        self switchToWeapon(weapon_to_give);

        if (isDefined(self.start_weapon_upgraded) && self.start_weapon_upgraded)
        {
            wait 0.1;
            self thread scripts\zm\weapon::Upgrade_arma(weapon_to_give);
        }

        if (isDefined(self.start_weapon_camo))
        {
            wait 0.15;
            self thread scripts\zm\weapon::apply_weapon_camo(self.start_weapon_camo);
        }

        self giveMaxAmmo(weapon_to_give);
    }

    if (isDefined(self.start_perks) && self.start_perks != "")
    {
        self thread apply_start_perks_sequence();
    }

    if (isDefined(self.cfg_godmode) && self.cfg_godmode)
    {
        if (!isDefined(self.godmode_enabled) || !self.godmode_enabled)
            self thread scripts\zm\funciones\funciones_player::toggle_godmode();
    }
    if (isDefined(self.cfg_unlimited_ammo) && self.cfg_unlimited_ammo)
    {
        if (!isDefined(self.unlimited_ammo) || !self.unlimited_ammo)
            self thread scripts\zm\funciones\funciones_player::toggle_unlimited_ammo();
    }
    if (isDefined(self.cfg_perk_unlimited) && self.cfg_perk_unlimited)
    {
        if (!isDefined(self.perk_unlimite_active) || !self.perk_unlimite_active)
            self thread scripts\zm\funciones\funciones_player::toggle_perk_unlimite();
    }
    if (isDefined(self.cfg_speed_x2) && self.cfg_speed_x2)
    {
        if (!isDefined(self.speed_boost_enabled) || !self.speed_boost_enabled)
            self thread scripts\zm\funciones\funciones_player::toggle_speed();
    }

    if (isDefined(self.cfg_timescale_idx) && self.cfg_timescale_idx > 0)
    {
        ts_scales = [];
        ts_scales[0] = 1.0; ts_scales[1] = 1.5; ts_scales[2] = 2.0; ts_scales[3] = 0.5; ts_scales[4] = 0.25;
        if (self.cfg_timescale_idx < ts_scales.size)
        {
            self.timescale_index = self.cfg_timescale_idx;
            setDvar("timescale", ts_scales[self.cfg_timescale_idx]);
        }
    }

    if (isDefined(self.cfg_zombie_speed_idx) && self.cfg_zombie_speed_idx > 0)
    {
        spd_cycles = [];
        spd_cycles[1] = "run";
        spd_cycles[2] = "sprint";
        spd_cycles[3] = "super_sprint";
        spd_cycles[4] = "walk";
        if (isDefined(spd_cycles[self.cfg_zombie_speed_idx]))
        {
            level.cfg_forced_zombie_speed = spd_cycles[self.cfg_zombie_speed_idx];
            zombies = getAIArray("axis");
            foreach (z in zombies)
            {
                if (isDefined(z) && isAlive(z))
                    z maps\mp\zombies\_zm_utility::set_zombie_run_cycle(spd_cycles[self.cfg_zombie_speed_idx]);
            }
        }
    }

    if (isDefined(self.cfg_zombie_limit_idx) && self.cfg_zombie_limit_idx > 0)
    {
        limits = [];
        limits[1] = 6; limits[2] = 12; limits[3] = 24; limits[4] = 32; limits[5] = 48; limits[6] = 64;
        if (isDefined(limits[self.cfg_zombie_limit_idx]))
        {
            level.zombie_ai_limit = limits[self.cfg_zombie_limit_idx];
            level.zombie_actor_limit = limits[self.cfg_zombie_limit_idx];
        }
    }

    if (isDefined(self.cfg_zombie_delay_idx) && self.cfg_zombie_delay_idx > 0)
    {
        delays = [];
        delays[1] = 2.0; delays[2] = 1.0; delays[3] = 0.5; delays[4] = 0.1; delays[5] = 5.0; delays[6] = 10.0;
        if (isDefined(delays[self.cfg_zombie_delay_idx]) && isDefined(level.zombie_vars))
            level.zombie_vars["zombie_spawn_delay"] = delays[self.cfg_zombie_delay_idx];
    }

    if (isDefined(self.cfg_power_on) && self.cfg_power_on)
        self thread scripts\zm\funciones\funciones_world::activate_map_power();
    if (isDefined(self.cfg_doors_open) && self.cfg_doors_open)
        self thread scripts\zm\funciones\funciones_world::open_all_doors();
    if (isDefined(self.cfg_debris_open) && self.cfg_debris_open)
        self thread scripts\zm\funciones\funciones_world::open_all_debris();

    if (isDefined(self.start_round) && self.start_round > 1 && isDefined(level.round_number) && self.start_round != level.round_number)
    {
        self thread scripts\zm\funciones\funciones_zombies::zombiekill();
        level.round_number = self.start_round - 1;
        self playsound("zmb_round_change");
        self thread scripts\zm\funciones\funciones_zombies::show_round_change_message(self.start_round);
    }

    if (isDefined(self.cfg_bots_godmode))
        level.hd_bots_godmode = self.cfg_bots_godmode;
    if (isDefined(self.cfg_bots_ai))
        level.hd_bots_ai_enabled = self.cfg_bots_ai;

    if (isDefined(self.cfg_bots_count) && self.cfg_bots_count > 0)
    {
        existing_bots = scripts\zm\funciones\funciones_bots::_get_active_bots();
        to_spawn = self.cfg_bots_count - existing_bots.size;
        for (b_i = 0; b_i < to_spawn; b_i++)
        {
            self thread scripts\zm\funciones\funciones_bots::spawn_bot_action(true);
            wait 0.25;
        }
    }

    if (isDefined(self.cfg_fov) && self.cfg_fov >= 65)
    {
        self scripts\zm\funciones\funciones_player::apply_player_fov(self.cfg_fov);
    }

    if (isDefined(self.cfg_tpp_angle))
    {
        self.hd_tpp_angle = self.cfg_tpp_angle;
        self setClientThirdPersonAngle(self.cfg_tpp_angle);
    }

    if (isDefined(self.cfg_third_person))
    {
        self.TPP = self.cfg_third_person;
        self setClientDvar("cg_thirdPerson", self.cfg_third_person ? "1" : "0");
    }

    if (isDefined(self.cfg_fog_disable))
    {
        self.fog_enabled = !self.cfg_fog_disable;
        self scripts\zm\night_mode::_apply_fog_state(self.cfg_fog_disable);
    }

    if (isDefined(self.cfg_visionset_idx) && self.cfg_visionset_idx != 5)
    {
        self.visionset_index = self.cfg_visionset_idx;
        entries = scripts\zm\funciones\funciones_world::_visionset_entries();
        if (self.cfg_visionset_idx >= 0 && self.cfg_visionset_idx < entries.size)
            visionSetNaked(entries[self.cfg_visionset_idx].name, 0.5);
    }

    if (isDefined(self.current_match_config_name) && self.current_match_config_name != "")
        self.hd_loaded_missions = load_custom_missions(self, self.current_match_config_name);
    else
        self.hd_loaded_missions = [];
}

apply_match_config_from_temp(player)
{
    
    t = player.temp_config;
    if (!isDefined(t)) return;
    
    if (isDefined(t.maxhealth)) player.maxhealth = t.maxhealth;
    if (isDefined(t.score)) player.score = t.score;
    if (isDefined(t.box_cost)) player.box_cost = t.box_cost;
    if (isDefined(t.start_weapon)) player.start_weapon = t.start_weapon;
    if (isDefined(t.start_weapon_upgraded)) player.start_weapon_upgraded = t.start_weapon_upgraded;
    if (isDefined(t.start_weapon_camo)) player.start_weapon_camo = t.start_weapon_camo;
    if (isDefined(t.start_perks)) player.start_perks = t.start_perks;
    if (isDefined(t.start_round)) player.start_round = t.start_round;
    if (isDefined(t.cfg_godmode)) player.cfg_godmode = t.cfg_godmode;
    if (isDefined(t.cfg_unlimited_ammo)) player.cfg_unlimited_ammo = t.cfg_unlimited_ammo;
    if (isDefined(t.cfg_perk_unlimited)) player.cfg_perk_unlimited = t.cfg_perk_unlimited;
    if (isDefined(t.cfg_speed_x2)) player.cfg_speed_x2 = t.cfg_speed_x2;
    if (isDefined(t.cfg_timescale_idx)) player.cfg_timescale_idx = t.cfg_timescale_idx;
    if (isDefined(t.cfg_zombie_speed_idx)) player.cfg_zombie_speed_idx = t.cfg_zombie_speed_idx;
    if (isDefined(t.cfg_zombie_limit_idx)) player.cfg_zombie_limit_idx = t.cfg_zombie_limit_idx;
    if (isDefined(t.cfg_zombie_delay_idx)) player.cfg_zombie_delay_idx = t.cfg_zombie_delay_idx;
    if (isDefined(t.cfg_power_on)) player.cfg_power_on = t.cfg_power_on;
    if (isDefined(t.cfg_doors_open)) player.cfg_doors_open = t.cfg_doors_open;
    if (isDefined(t.cfg_debris_open)) player.cfg_debris_open = t.cfg_debris_open;
    if (isDefined(t.cfg_bots_count)) player.cfg_bots_count = t.cfg_bots_count;
    if (isDefined(t.cfg_bots_godmode)) player.cfg_bots_godmode = t.cfg_bots_godmode;
    if (isDefined(t.cfg_bots_ai)) player.cfg_bots_ai = t.cfg_bots_ai;
    if (isDefined(t.cfg_fov)) player.cfg_fov = t.cfg_fov;
    if (isDefined(t.cfg_third_person)) player.cfg_third_person = t.cfg_third_person;
    if (isDefined(t.cfg_tpp_angle)) player.cfg_tpp_angle = t.cfg_tpp_angle;
    if (isDefined(t.cfg_fog_disable)) player.cfg_fog_disable = t.cfg_fog_disable;
    if (isDefined(t.cfg_visionset_idx)) player.cfg_visionset_idx = t.cfg_visionset_idx;
    
    
    
    
    if (isDefined(t.config_name_ref)) player.current_match_config_name = t.config_name_ref;
    
    player thread apply_match_config_settings();
}

clear_all_perks()
{
    
    perks = [];
    perks[0] = "specialty_armorvest";
    perks[1] = "specialty_fastreload";
    perks[2] = "specialty_quickrevive";
    perks[3] = "specialty_rof";
    perks[4] = "specialty_longersprint";
    perks[5] = "specialty_flakjacket";
    perks[6] = "specialty_additionalprimaryweapon";
    perks[7] = "specialty_deadshot";
    perks[8] = "specialty_grenadepulldeath";
    perks[9] = "specialty_scavenger";
    perks[10] = "specialty_finalstand";
    perks[11] = "specialty_nomotionsensor";
    
    foreach(p in perks)
    {
        if (self hasPerk(p))
            self unsetPerk(p);
    }
}

apply_start_perks_sequence()
{
    self endon("disconnect");
    
    wait 2;
    
    
    self clear_all_perks();
    wait 0.1;

    perks = strTok(self.start_perks, ",");
    foreach(perk in perks)
    {
        if (isDefined(perk) && !self hasPerk(perk))
        {
            
            self maps\mp\zombies\_zm_perks::give_perk(perk, false);
            wait 0.05; 
        }
    }
}

get_player_match_configs(player)
{
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    dir = "scriptdata/config_gods/" + player_guid;
    manifest = dir + "/" + map_name + "_manifest.txt";

    if (!fs_testfile(manifest))
        return [];

    file = fs_fopen(manifest, "read");
    if (!isDefined(file))
        return [];
    content = fs_read(file, fs_length(file));
    fs_fclose(file);

    all_configs = strTok(content, "\n");
    filtered_configs = [];

    foreach (raw_name in all_configs)
    {
        config_name = trim_string(raw_name);
        if (config_name == "")
            continue;

        config_file = dir + "/" + map_name + "_" + config_name + ".txt";
        if (fs_testfile(config_file))
            filtered_configs[filtered_configs.size] = config_name;
    }

    return filtered_configs;
}

add_match_config_to_manifest(player, config_name)
{
    config_name = trim_string(config_name);
    if (config_name == "") return;

    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    dir = "scriptdata/config_gods/" + player_guid;
    manifest = dir + "/" + map_name + "_manifest.txt";

    configs = get_player_match_configs(player);
    foreach (cfg in configs)
    {
        if (cfg == config_name)
            return;
    }

    file = fs_fopen(manifest, "append");
    if (isDefined(file))
    {
        fs_write(file, config_name + "\n");
        fs_fclose(file);
    }
}

delete_match_config(player, config_name)
{
    config_name = trim_string(config_name);
    player_guid = player getGuid();
    map_name = get_corrected_map_name(getDvar("mapname"));
    dir = "scriptdata/config_gods/" + player_guid;
    manifest = dir + "/" + map_name + "_manifest.txt";

    configs = get_player_match_configs(player);
    new_content = "";
    found = false;

    foreach (cfg in configs)
    {
        if (cfg == config_name)
        {
            found = true;
            continue;
        }
        if (cfg != "")
            new_content += cfg + "\n";
    }

    if (!found)
        return false;

    file = fs_fopen(manifest, "write");
    if (isDefined(file))
    {
        fs_write(file, new_content);
        fs_fclose(file);
        return true;
    }
    return false;
}

trim_string(str)
{
    if (!isDefined(str)) return "";
    
    
    while (str.size > 0 && (str[0] == " " || str[0] == "\r" || str[0] == "\n"))
        str = getSubStr(str, 1);
        
    while (str.size > 0 && (str[str.size - 1] == " " || str[str.size - 1] == "\r" || str[str.size - 1] == "\n"))
        str = getSubStr(str, 0, str.size - 1);
        
    return str;
}

// ============================================================
// CUSTOM MISSIONS PERSISTENCE (STATS-BASED)
// ============================================================
_missions_filename(player, config_name)
{
    guid = player getGuid();
    if (isDefined(config_name) && config_name != "")
    {
        map_name = get_corrected_map_name(getDvar("mapname"));
        return "scriptdata/missions/" + guid + "/" + map_name + "_" + config_name + ".txt";
    }
    return "scriptdata/missions/" + guid + "/missions.txt";
}

load_custom_missions(player, config_name)
{
    missions = [];
    if (!isDefined(player))
        return missions;

    filename = _missions_filename(player, config_name);
    if (!fs_testfile(filename))
        return missions;

    file = fs_fopen(filename, "read");
    if (!isDefined(file))
        return missions;

    size = fs_length(file);
    content = fs_read(file, size);
    fs_fclose(file);

    lines = strTok(content, "\n");
    foreach (line in lines)
    {
        line = trim_string(line);
        if (line == "")
            continue;
        parts = strTok(line, "|");
        if (parts.size >= 5)
        {
            m = spawnStruct();
            m.group     = trim_string(parts[0]);
            m.stat_key  = trim_string(parts[1]);
            m.stat_lbl  = trim_string(parts[2]);
            m.target    = int(parts[3]);
            m.reward    = int(parts[4]);
            if (m.target < 1) m.target = 1;
            if (m.reward < 0) m.reward = 0;
            if (m.reward > 1000000) m.reward = 1000000;
            missions[missions.size] = m;
        }
    }
    return missions;
}

save_custom_missions(player, missions, config_name)
{
    if (!isDefined(player) || !isDefined(missions))
        return false;

    filename = _missions_filename(player, config_name);
    file = fs_fopen(filename, "write");
    if (!isDefined(file))
        return false;

    foreach (m in missions)
    {
        if (!isDefined(m) || !isDefined(m.stat_key))
            continue;
        grp = isDefined(m.group) && m.group != "" ? m.group : "General";
        lbl = isDefined(m.stat_lbl) && m.stat_lbl != "" ? m.stat_lbl : m.stat_key;
        tgt = isDefined(m.target) && m.target > 0 ? m.target : 1;
        rew = isDefined(m.reward) && m.reward >= 0 ? m.reward : 0;
        fs_write(file, grp + "|" + m.stat_key + "|" + lbl + "|" + tgt + "|" + rew + "\n");
    }
    fs_fclose(file);
    return true;
}

save_custom_mission_entry(player, mission, edit_idx, config_name)
{
    if (isDefined(mission) && isDefined(mission.group) && mission.group != "")
        save_custom_mission_group(player, mission.group);
    missions = load_custom_missions(player, config_name);
    if (isDefined(edit_idx) && edit_idx >= 0 && edit_idx < missions.size)
        missions[edit_idx] = mission;
    else
        missions[missions.size] = mission;
    ok = save_custom_missions(player, missions, config_name);
    if (ok && isDefined(player.current_match_config_name) && isDefined(config_name) && player.current_match_config_name == config_name)
        player.hd_loaded_missions = missions;
    return ok;
}

_is_preset_mission_group(grp)
{
    presets = array("General", "Combate", "Supervivencia", "Caja y PaP", "Powerups", "Perks", "Personalizado", "Equipamiento", "Mapa Especifico");
    foreach (p in presets)
    {
        if (p == grp)
            return true;
    }
    return false;
}

_add_unique_group(list, grp)
{
    if (!isDefined(grp))
        return list;
    grp = trim_string(grp);
    if (grp == "" || _is_preset_mission_group(grp))
        return list;
    foreach (existing in list)
    {
        if (existing == grp)
            return list;
    }
    list[list.size] = grp;
    return list;
}

load_custom_mission_groups(player, config_name)
{
    groups = [];
    if (!isDefined(player))
        return groups;

    guid = player getGuid();
    filename = "scriptdata/missions/" + guid + "/groups.txt";
    if (fs_testfile(filename))
    {
        file = fs_fopen(filename, "read");
        if (isDefined(file))
        {
            size = fs_length(file);
            content = fs_read(file, size);
            fs_fclose(file);
            lines = strTok(content, "\n");
            foreach (line in lines)
                groups = _add_unique_group(groups, line);
        }
    }

    global_missions = load_custom_missions(player, "");
    foreach (m in global_missions)
    {
        if (isDefined(m) && isDefined(m.group))
            groups = _add_unique_group(groups, m.group);
    }

    if (isDefined(config_name) && config_name != "")
    {
        cfg_missions = load_custom_missions(player, config_name);
        foreach (m in cfg_missions)
        {
            if (isDefined(m) && isDefined(m.group))
                groups = _add_unique_group(groups, m.group);
        }
    }

    return groups;
}

save_custom_mission_group(player, grp)
{
    if (!isDefined(player) || !isDefined(grp))
        return false;
    grp = trim_string(grp);
    if (grp == "" || _is_preset_mission_group(grp))
        return false;

    groups = load_custom_mission_groups(player, "");
    foreach (g in groups)
    {
        if (g == grp)
            return true;
    }
    groups[groups.size] = grp;

    guid = player getGuid();
    filename = "scriptdata/missions/" + guid + "/groups.txt";
    file = fs_fopen(filename, "write");
    if (!isDefined(file))
        return false;
    foreach (g in groups)
        fs_write(file, g + "\n");
    fs_fclose(file);
    return true;
}

delete_custom_mission_entry(player, del_idx, config_name)
{
    missions = load_custom_missions(player, config_name);
    if (del_idx < 0 || del_idx >= missions.size)
        return false;

    new_list = [];
    for (i = 0; i < missions.size; i++)
    {
        if (i != del_idx)
            new_list[new_list.size] = missions[i];
    }
    ok = save_custom_missions(player, new_list, config_name);
    if (ok && isDefined(player.current_match_config_name) && isDefined(config_name) && player.current_match_config_name == config_name)
        player.hd_loaded_missions = new_list;
    return ok;
}
