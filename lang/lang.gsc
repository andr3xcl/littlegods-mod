init()
{
    if (isDefined(level.lang_initialized) && level.lang_initialized)
        return;
    level.lang_initialized = true;

    level.lang_codes = [];
    level.lang_codes[0] = "es";
    level.lang_codes[1] = "en";
    level.lang_codes[2] = "pt";
    level.lang_codes[3] = "fr";
    level.lang_codes[4] = "tr";
    level.lang_codes[5] = "de";
    level.lang_codes[6] = "it";

    level.lang_names = [];
    level.lang_names["es"] = "Español";
    level.lang_names["en"] = "English";
    level.lang_names["pt"] = "Português";
    level.lang_names["fr"] = "Français";
    level.lang_names["tr"] = "Türkçe";
    level.lang_names["de"] = "Deutsch";
    level.lang_names["it"] = "Italiano";

    level.lang_strings = [];
    level.lang_strings["es"] = [];
    level.lang_strings["en"] = [];
    level.lang_strings["pt"] = [];
    level.lang_strings["fr"] = [];
    level.lang_strings["tr"] = [];
    level.lang_strings["de"] = [];
    level.lang_strings["it"] = [];

    scripts\zm\lang\es::register_strings();
    scripts\zm\lang\en::register_strings();
    scripts\zm\lang\pt::register_strings();
    scripts\zm\lang\fr::register_strings();
    scripts\zm\lang\tr::register_strings();
    scripts\zm\lang\de::register_strings();
    scripts\zm\lang\it::register_strings();
}

reg(lang_code, key, text)
{
    if (!isDefined(level.lang_strings))
        level.lang_strings = [];
    if (!isDefined(level.lang_strings[lang_code]))
        level.lang_strings[lang_code] = [];
    level.lang_strings[lang_code][key] = text;
}

get_lang_count()
{
    if (!isDefined(level.lang_codes))
        return 2;
    return level.lang_codes.size;
}

get_lang_code_by_index(idx)
{
    if (isDefined(level.lang_codes) && isDefined(level.lang_codes[idx]))
        return level.lang_codes[idx];
    return "es";
}

get_lang_name_by_index(idx)
{
    code = get_lang_code_by_index(idx);
    if (isDefined(level.lang_names) && isDefined(level.lang_names[code]))
        return level.lang_names[code];
    return "Español";
}

get_lang_code(player)
{
    if (!isDefined(player) || !isDefined(player.langLEN))
        return "es";
    return get_lang_code_by_index(player.langLEN);
}

tr_by_code(code, key)
{
    if (!isDefined(level.lang_strings))
        return key;
    if (isDefined(level.lang_strings[code]) && isDefined(level.lang_strings[code][key]))
        return level.lang_strings[code][key];
    if (code != "en" && isDefined(level.lang_strings["en"]) && isDefined(level.lang_strings["en"][key]))
        return level.lang_strings["en"][key];
    if (code != "es" && isDefined(level.lang_strings["es"]) && isDefined(level.lang_strings["es"][key]))
        return level.lang_strings["es"][key];
    return key;
}

tr(key, player)
{
    if (!isDefined(player))
        player = self;
    code = get_lang_code(player);
    return tr_by_code(code, key);
}

tr_lang(key, lang_idx)
{
    code = get_lang_code_by_index(lang_idx);
    return tr_by_code(code, key);
}

lang_replace(str, token, val)
{
    if (!isDefined(str) || !isDefined(token) || !isDefined(val))
        return str;
    tlen = token.size;
    slen = str.size;
    if (tlen == 0 || slen < tlen)
        return str;

    out = "";
    i = 0;
    while (i <= slen - tlen)
    {
        if (getSubStr(str, i, i + tlen) == token)
        {
            out += "" + val;
            i += tlen;
        }
        else
        {
            out += getSubStr(str, i, i + 1);
            i++;
        }
    }
    if (i < slen)
        out += getSubStr(str, i, slen);
    return out;
}

tr1(key, a0, player)
{
    if (!isDefined(player))
        player = self;
    s = tr(key, player);
    return lang_replace(s, "{0}", "" + a0);
}

tr2(key, a0, a1, player)
{
    if (!isDefined(player))
        player = self;
    s = tr(key, player);
    s = lang_replace(s, "{0}", "" + a0);
    return lang_replace(s, "{1}", "" + a1);
}

tr3(key, a0, a1, a2, player)
{
    if (!isDefined(player))
        player = self;
    s = tr(key, player);
    s = lang_replace(s, "{0}", "" + a0);
    s = lang_replace(s, "{1}", "" + a1);
    return lang_replace(s, "{2}", "" + a2);
}

