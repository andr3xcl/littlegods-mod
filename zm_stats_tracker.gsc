// ═══════════════════════════════════════════════════════════════════════════
// zm_stats_tracker.gsc
// Sistema universal de tracking de stats — funciona en TODOS los mapas:
//   - Mapas vanilla T6 (transit, town, farm, nuketown, etc.)
//   - Mapas DLC (die_rise, alcatraz, buried, origins)
//   - Mapas portados DLC5 (nacht, verruckt, shi no numa, kino, etc.)
//
// PROBLEMA RAÍZ QUE RESUELVE:
//   En mapas portados, player.pers NO existe como diccionario accesible
//   y getpersstat() devuelve 0 para todo -> todos los stats quedan en 0.
//   Este archivo usa player.lg_stats como dict propio de tracking universal.
//
// LLAMADO DESDE: menu_data.gsc (init_weapon_tracking, init_perks_tracking,
//                get_player_stat, track_player_shots_and_hits, etc.)
// ═══════════════════════════════════════════════════════════════════════════

#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\zombies\_zm_utility;


// ═══════════════════════════════════════════════════════════════════════════
// INICIALIZACIÓN Y HOOKS DE SISTEMA (Plutonium T6)
// main() y init() son llamados automáticamente por Plutonium al cargar scripts.
// También se puede invocar init_stats_tracker() manualmente.
// ═══════════════════════════════════════════════════════════════════════════
main()
{
    replace_stat_functions();
}

init()
{
    replace_stat_functions();
    level thread on_player_connect_tracker();
}

init_stats_tracker()
{
    replace_stat_functions();
}

safe_replace_func(path, func_str, to)
{
    func = getFunction(path, func_str);
    if (isDefined(func))
        replaceFunc(func, to);
}

replace_stat_functions()
{
    if (isDefined(level.stat_functions_replaced) && level.stat_functions_replaced)
        return;
    level.stat_functions_replaced = true;

    safe_replace_func("maps/mp/zombies/_zm_stats", "increment_client_stat", ::hook_increment_client_stat);
    safe_replace_func("maps/mp/zombies/_zm_stats", "increment_player_stat", ::hook_increment_player_stat);
    safe_replace_func("maps/mp/zombies/_zm_stats", "increment_map_stat", ::hook_increment_map_stat);
    safe_replace_func("maps/mp/zombies/_zm_stats", "set_client_stat", ::hook_set_client_stat);
    safe_replace_func("maps/mp/zombies/_zm_stats", "zero_client_stat", ::hook_zero_client_stat);
    safe_replace_func("maps/mp/zombies/_zm_stats", "get_client_stat", ::hook_get_client_stat);
    safe_replace_func("maps/mp/gametypes_zm/_globallogic_score", "incpersstat", ::hook_incpersstat);
}

// ─── HOOK: increment_client_stat ───────────────────────────────────────────
// En Black Ops 2 Zombies, increment_client_stat es la función oficial del motor
// para registrar las estadísticas de la PARTIDA (match session stats).
// Se invoca para todas las acciones: puertas, caja, pap, powerups, tablones,
// armas de pared, trampas, desmembramientos, easter eggs y mapas custom/DLC5.
hook_increment_client_stat(stat_name, amount)
{
    if (!isDefined(amount))
        amount = 1;

    if (!isDefined(stat_name))
        return;

    player = self;
    if (!isDefined(player) || !isPlayer(player))
        return;

    // Registrar marca de tiempo universal para este stat
    if (!isDefined(player.last_client_stat_time))
        player.last_client_stat_time = [];
    player.last_client_stat_time[stat_name] = getTime();

    lg_stat_add(player, stat_name, amount);

    if (isDefined(player.pers))
    {
        if (!isDefined(player.pers[stat_name]))
            player.pers[stat_name] = 0;
        player.pers[stat_name] += amount;
    }
}

// ─── HOOK: increment_player_stat ───────────────────────────────────────────
// En el motor de Treyarch, increment_player_stat se ejecuta inmediatamente
// después de increment_client_stat para reflejar el evento en el perfil de carrera online.
// COMPROBACIÓN UNIVERSAL:
// Si este stat_name ya fue procesado por increment_client_stat en el mismo evento
// (< 100ms), se descarta de forma universal para evitar duplicar x2 cualquier stat
// sin importar de qué stat se trate (supervivencia, economía, caja, etc.).
hook_increment_player_stat(stat_name, amount)
{
    if (!isDefined(amount))
        amount = 1;

    if (!isDefined(stat_name))
        return;

    player = self;
    if (!isDefined(player) || !isPlayer(player))
        return;

    // Comprobación universal: si client_stat ya registró este stat en este evento, descartar
    if (isDefined(player.last_client_stat_time) && isDefined(player.last_client_stat_time[stat_name]))
    {
        time_diff = getTime() - player.last_client_stat_time[stat_name];
        if (time_diff < 100)
            return;
    }

    // Si un mapa custom llama únicamente a increment_player_stat sin client_stat:
    if (!isDefined(player.last_client_stat_time))
        player.last_client_stat_time = [];
    player.last_client_stat_time[stat_name] = getTime();

    lg_stat_add(player, stat_name, amount);

    if (isDefined(player.pers))
    {
        if (!isDefined(player.pers[stat_name]))
            player.pers[stat_name] = 0;
        player.pers[stat_name] += amount;
    }
}

// ─── HOOK: increment_map_stat ──────────────────────────────────────────────
// Misma comprobación universal: descarta si ya se procesó en este evento.
hook_increment_map_stat(stat_name, amount)
{
    if (!isDefined(amount))
        amount = 1;

    if (!isDefined(stat_name))
        return;

    player = self;
    if (!isDefined(player) || !isPlayer(player))
        return;

    if (isDefined(player.last_client_stat_time) && isDefined(player.last_client_stat_time[stat_name]))
    {
        time_diff = getTime() - player.last_client_stat_time[stat_name];
        if (time_diff < 100)
            return;
    }

    if (!isDefined(player.last_client_stat_time))
        player.last_client_stat_time = [];
    player.last_client_stat_time[stat_name] = getTime();

    lg_stat_add(player, stat_name, amount);

    if (isDefined(player.pers))
    {
        if (!isDefined(player.pers[stat_name]))
            player.pers[stat_name] = 0;
        player.pers[stat_name] += amount;
    }
}

// ─── HOOK: set_client_stat ─────────────────────────────────────────────────
hook_set_client_stat(stat_name, value)
{
    if (!isDefined(stat_name) || !isDefined(value))
        return;

    player = self;
    if (!isDefined(player) || !isPlayer(player))
        return;

    lg_stat_set(player, stat_name, value);

    if (isDefined(player.pers))
        player.pers[stat_name] = value;
}

// ─── HOOK: zero_client_stat ────────────────────────────────────────────────
hook_zero_client_stat(stat_name)
{
    if (!isDefined(stat_name))
        return;

    player = self;
    if (!isDefined(player) || !isPlayer(player))
        return;

    lg_stat_set(player, stat_name, 0);

    if (isDefined(player.pers))
        player.pers[stat_name] = 0;
}

// ─── HOOK: get_client_stat ─────────────────────────────────────────────────
hook_get_client_stat(stat_name)
{
    if (!isDefined(stat_name))
        return 0;

    return lg_stat_get(self, stat_name);
}

// ─── HOOK: incpersstat ─────────────────────────────────────────────────────
hook_incpersstat(dataname, increment, record_stats, includegametype)
{
    if (!isDefined(increment))
        increment = 1;

    if (!isDefined(dataname))
        return;

    if (isDefined(self) && isPlayer(self))
    {
        lg_stat_add(self, dataname, increment);

        if (!isDefined(self.pers))
            self.pers = [];
        if (!isDefined(self.pers[dataname]))
            self.pers[dataname] = 0;
        self.pers[dataname] += increment;

        if (isDefined(includegametype) && includegametype)
            self addplayerstatwithgametype(dataname, increment);
        else
            self addplayerstat(dataname, increment);

        if (!isDefined(record_stats) || record_stats == 1)
            self thread maps\mp\gametypes_zm\_globallogic_score::threadedrecordplayerstats(dataname);
    }
}



// ═══════════════════════════════════════════════════════════════════════════
// lg_stat_get / lg_stat_set / lg_stat_inc / lg_stat_add
// Wrapper universal para leer/escribir stats del jugador.
// Usa player.lg_stats (propio), luego player.pers, luego getpersstat().
// NUNCA falla aunque player.pers no exista.
// ═══════════════════════════════════════════════════════════════════════════
lg_stat_get(player, stat_name)
{
    if (!isDefined(player))
        return 0;

    // 1. Siempre primero nuestro dict propio (funciona en TODOS los mapas)
    if (isDefined(player.lg_stats) && isDefined(player.lg_stats[stat_name]))
    {
        val = player.lg_stats[stat_name];
        if (isDefined(val) && val > 0)
            return val;
    }

    // 2. player.pers (vanilla / DLC nativos — puede no existir en portados)
    if (isDefined(player.pers) && isDefined(player.pers[stat_name]))
    {
        val = player.pers[stat_name];
        if (isDefined(val) && val > 0)
            return val;
    }

    // 3. getpersstat (vanilla / DLC nativos)
    val = player maps\mp\gametypes_zm\_globallogic_score::getpersstat(stat_name);
    if (isDefined(val) && val > 0)
        return val;

    return 0;
}

lg_stat_set(player, stat_name, value)
{
    if (!isDefined(player))
        return;
    if (!isDefined(player.lg_stats))
        player.lg_stats = [];
    player.lg_stats[stat_name] = value;
}

lg_stat_inc(player, stat_name)
{
    if (!isDefined(player))
        return;
    if (!isDefined(player.lg_stats))
        player.lg_stats = [];
    if (!isDefined(player.lg_stats[stat_name]))
        player.lg_stats[stat_name] = 0;
    player.lg_stats[stat_name]++;
}

lg_stat_add(player, stat_name, amount)
{
    if (!isDefined(player))
        return;
    if (!isDefined(player.lg_stats))
        player.lg_stats = [];
    if (!isDefined(player.lg_stats[stat_name]))
        player.lg_stats[stat_name] = 0;
    player.lg_stats[stat_name] += amount;
}


// ═══════════════════════════════════════════════════════════════════════════
// init_player_lg_stats
// Inicializa player.lg_stats con 0 en todos los campos.
// Llama esto al conectar el jugador (antes de cualquier tracking).
// ═══════════════════════════════════════════════════════════════════════════
init_player_lg_stats(player)
{
    if (!isDefined(player))
        return;

    if (!isDefined(player.lg_stats))
        player.lg_stats = [];

    fields = [];
    // — Stats basicos —
    fields[fields.size] = "kills";
    fields[fields.size] = "headshots";
    fields[fields.size] = "deaths";
    fields[fields.size] = "downs";
    fields[fields.size] = "revives";
    fields[fields.size] = "suicides";
    fields[fields.size] = "total_shots";
    fields[fields.size] = "hits";
    fields[fields.size] = "melee_kills";
    fields[fields.size] = "grenade_kills";
    // — Gibs —
    fields[fields.size] = "gibs";
    fields[fields.size] = "head_gibs";
    fields[fields.size] = "right_arm_gibs";
    fields[fields.size] = "left_arm_gibs";
    fields[fields.size] = "right_leg_gibs";
    fields[fields.size] = "left_leg_gibs";
    // — Economia —
    fields[fields.size] = "doors_purchased";
    fields[fields.size] = "boards";
    fields[fields.size] = "distance_traveled";
    fields[fields.size] = "wins";
    fields[fields.size] = "losses";
    fields[fields.size] = "failed_revives";
    fields[fields.size] = "sacrifices";
    fields[fields.size] = "failed_sacrifices";
    fields[fields.size] = "drops";
    fields[fields.size] = "wallbuy_weapons_purchased";
    fields[fields.size] = "ammo_purchased";
    fields[fields.size] = "upgraded_ammo_purchased";
    fields[fields.size] = "power_turnedon";
    fields[fields.size] = "power_turnedoff";
    fields[fields.size] = "planted_buildables_pickedup";
    fields[fields.size] = "buildables_built";
    // — Magic Box & PAP —
    fields[fields.size] = "use_magicbox";
    fields[fields.size] = "grabbed_from_magicbox";
    fields[fields.size] = "use_pap";
    fields[fields.size] = "pap_weapon_grabbed";
    fields[fields.size] = "pap_weapon_not_grabbed";
    // — Powerups —
    fields[fields.size] = "nuke_pickedup";
    fields[fields.size] = "insta_kill_pickedup";
    fields[fields.size] = "full_ammo_pickedup";
    fields[fields.size] = "double_points_pickedup";
    fields[fields.size] = "meat_stink_pickedup";
    fields[fields.size] = "carpenter_pickedup";
    fields[fields.size] = "fire_sale_pickedup";
    fields[fields.size] = "zombie_blood_pickedup";
    // — Perks —
    fields[fields.size] = "perks_drank";
    fields[fields.size] = "specialty_armorvest_drank";
    fields[fields.size] = "specialty_quickrevive_drank";
    fields[fields.size] = "specialty_fastreload_drank";
    fields[fields.size] = "specialty_rof_drank";
    fields[fields.size] = "specialty_longersprint_drank";
    fields[fields.size] = "specialty_flakjacket_drank";
    fields[fields.size] = "specialty_deadshot_drank";
    fields[fields.size] = "specialty_additionalprimaryweapon_drank";
    fields[fields.size] = "specialty_grenadepulldeath_drank";
    fields[fields.size] = "specialty_finalstand_drank";
    fields[fields.size] = "specialty_nomotionsensor_drank";
    // — Equipamiento —
    fields[fields.size] = "claymores_planted";
    fields[fields.size] = "claymores_pickedup";
    fields[fields.size] = "ballistic_knives_pickedup";
    // — Map specific (Town of the Dead, Electric Zone, etc.) —
    fields[fields.size] = "zdogs_killed";
    fields[fields.size] = "zdog_rounds_finished";
    fields[fields.size] = "zdog_rounds_lost";
    fields[fields.size] = "killed_by_zdog";
    fields[fields.size] = "screecher_minigames_won";
    fields[fields.size] = "screecher_minigames_lost";
    fields[fields.size] = "screechers_killed";
    fields[fields.size] = "screecher_teleporters_used";
    fields[fields.size] = "avogadro_defeated";
    fields[fields.size] = "killed_by_avogadro";
    fields[fields.size] = "contaminations_received";
    fields[fields.size] = "contaminations_given";
    // — Mob of the Dead —
    fields[fields.size] = "prison_brutus_killed";
    fields[fields.size] = "prison_tomahawk_acquired";
    fields[fields.size] = "prison_fan_trap_used";
    fields[fields.size] = "prison_acid_trap_used";
    fields[fields.size] = "prison_sniper_tower_used";
    fields[fields.size] = "prison_ee_good_ending";
    fields[fields.size] = "prison_ee_bad_ending";
    fields[fields.size] = "prison_ee_spoon_acquired";
    // — Buried —
    fields[fields.size] = "buried_lsat_purchased";
    fields[fields.size] = "buried_fountain_transporter_used";
    fields[fields.size] = "buried_ghost_killed";
    fields[fields.size] = "buried_ghost_drained_player";
    fields[fields.size] = "buried_ghost_perk_acquired";
    fields[fields.size] = "buried_sloth_booze_given";
    fields[fields.size] = "buried_sloth_booze_break_barricade";
    fields[fields.size] = "buried_sloth_candy_given";
    fields[fields.size] = "buried_sloth_candy_protect";
    fields[fields.size] = "buried_sloth_candy_build_buildable";
    fields[fields.size] = "buried_sloth_candy_wallbuy";
    fields[fields.size] = "buried_sloth_candy_fetch_buildable";
    fields[fields.size] = "buried_sloth_candy_box_lock";
    fields[fields.size] = "buried_sloth_candy_box_move";
    fields[fields.size] = "buried_sloth_candy_box_spin";
    fields[fields.size] = "buried_sloth_candy_powerup_cycle";
    fields[fields.size] = "buried_sloth_candy_dance";
    fields[fields.size] = "buried_sloth_candy_crawler";
    fields[fields.size] = "buried_wallbuy_placed";
    // — Origins —
    fields[fields.size] = "tomb_mechz_killed";
    fields[fields.size] = "tomb_giant_robot_stomped";
    fields[fields.size] = "tomb_giant_robot_accessed";
    fields[fields.size] = "tomb_generator_captured";
    fields[fields.size] = "tomb_generator_defended";
    fields[fields.size] = "tomb_generator_lost";
    fields[fields.size] = "tomb_dig";
    fields[fields.size] = "tomb_golden_shovel";
    fields[fields.size] = "tomb_golden_hard_hat";
    fields[fields.size] = "tomb_perk_extension";

    for (fi = 0; fi < fields.size; fi++)
    {
        if (!isDefined(player.lg_stats[fields[fi]]))
            player.lg_stats[fields[fi]] = 0;
    }
}


// ═══════════════════════════════════════════════════════════════════════════
// get_player_stat_universal
// Reemplazo de get_player_stat() que funciona en TODOS los mapas.
// Prioridad:
//   1. player.lg_stats (nuestro dict propio — siempre existe)
//   2. Propiedades nativas del player entity (kills, headshots, downs, etc.)
//   3. player.pers (vanilla/DLC nativos)
//   4. getpersstat() (vanilla/DLC nativos)
//   5. player.perks_used (para stats de perks)
// ═══════════════════════════════════════════════════════════════════════════
get_player_stat_universal(player, stat_name)
{
    if (!isDefined(player))
        return 0;

    stat_value = 0;

    // — 1. Nuestro propio dict de tracking (universal, siempre disponible) —
    if (isDefined(player.lg_stats) && isDefined(player.lg_stats[stat_name]) && player.lg_stats[stat_name] > 0)
        stat_value = player.lg_stats[stat_name];

    if (stat_value > 0)
        return stat_value;

    // — 2. Propiedades nativas del player entity (funciona en TODOS los mapas) —
    switch(stat_name)
    {
        case "kills":
            if (isDefined(player.kills) && player.kills > 0)
                stat_value = player.kills;
            break;
        case "headshots":
            if (isDefined(player.headshots) && player.headshots > 0)
                stat_value = player.headshots;
            break;
        case "downs":
            if (isDefined(player.downs) && player.downs > 0)
                stat_value = player.downs;
            break;
        case "revives":
            if (isDefined(player.revives) && player.revives > 0)
                stat_value = player.revives;
            break;
        case "deaths":
            if (isDefined(player.deaths) && player.deaths > 0)
                stat_value = player.deaths;
            break;
        case "score":
            if (isDefined(player.score) && player.score > 0)
                stat_value = player.score;
            break;
        case "time_played_total":
            if (isDefined(level.match_start_time))
                stat_value = int((getTime() - level.match_start_time) / 1000);
            break;
        case "weighted_rounds_played":
            if (isDefined(level.round_number))
                stat_value = level.round_number;
            break;
        case "distance_traveled":
            if (isDefined(player.distance_traveled) && player.distance_traveled > 0)
                stat_value = player.distance_traveled;
            break;
    }

    if (stat_value > 0)
        return stat_value;

    // — 3. player.pers (vanilla / DLC nativos) —
    if (isDefined(player.pers) && isDefined(player.pers[stat_name]) && player.pers[stat_name] > 0)
        stat_value = player.pers[stat_name];

    if (stat_value > 0)
        return stat_value;

    // — 4. getpersstat (vanilla / DLC nativos) —
    val = player maps\mp\gametypes_zm\_globallogic_score::getpersstat(stat_name);
    if (isDefined(val) && val > 0)
        stat_value = val;

    if (stat_value > 0)
        return stat_value;

    // — 5. Perks desde player.perks_used —
    switch(stat_name)
    {
        case "specialty_armorvest_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_armorvest"]))
                stat_value = player.perks_used["specialty_armorvest"];
            break;
        case "specialty_quickrevive_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_quickrevive"]))
                stat_value = player.perks_used["specialty_quickrevive"];
            break;
        case "specialty_fastreload_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_fastreload"]))
                stat_value = player.perks_used["specialty_fastreload"];
            break;
        case "specialty_rof_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_rof"]))
                stat_value = player.perks_used["specialty_rof"];
            break;
        case "specialty_longersprint_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_longersprint"]))
                stat_value = player.perks_used["specialty_longersprint"];
            break;
        case "specialty_flakjacket_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_flakjacket"]))
                stat_value = player.perks_used["specialty_flakjacket"];
            break;
        case "specialty_deadshot_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_deadshot"]))
                stat_value = player.perks_used["specialty_deadshot"];
            break;
        case "specialty_additionalprimaryweapon_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_additionalprimaryweapon"]))
                stat_value = player.perks_used["specialty_additionalprimaryweapon"];
            break;
        case "specialty_grenadepulldeath_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_grenadepulldeath"]))
                stat_value = player.perks_used["specialty_grenadepulldeath"];
            break;
        case "specialty_finalstand_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_finalstand"]))
                stat_value = player.perks_used["specialty_finalstand"];
            break;
        case "specialty_nomotionsensor_drank":
            if (isDefined(player.perks_used) && isDefined(player.perks_used["specialty_nomotionsensor"]))
                stat_value = player.perks_used["specialty_nomotionsensor"];
            break;
        case "perks_drank":
            if (isDefined(player.perks_used))
            {
                total_p = 0;
                perk_keys = getArrayKeys(player.perks_used);
                for (pi = 0; pi < perk_keys.size; pi++)
                {
                    pval = player.perks_used[perk_keys[pi]];
                    if (isDefined(pval) && pval > 0)
                        total_p += pval;
                }
                if (total_p > 0)
                    stat_value = total_p;
            }
            break;
    }

    if (!isDefined(stat_value))
        return 0;

    return stat_value;
}


// ═══════════════════════════════════════════════════════════════════════════
// init_weapon_tracking_universal
// Versión corregida de init_weapon_tracking de menu_data.gsc.
// Usa player.lg_stats en vez de player.pers para total_shots y hits.
// ═══════════════════════════════════════════════════════════════════════════
init_weapon_tracking_universal(player)
{
    if (!isDefined(player))
        return;

    if (isDefined(player.weapon_tracking_universal_started) && player.weapon_tracking_universal_started)
        return;
    player.weapon_tracking_universal_started = true;

    if (!isDefined(level.match_start_time))
        level.match_start_time = getTime();

    init_player_lg_stats(player);

    if (!isDefined(player.weapon_kills_data))
        player.weapon_kills_data = [];

    if (!isDefined(player.weapon_kills))
        player.weapon_kills = [];

    player thread track_shots_universal();
    player thread track_hits_universal();
    player thread track_weapon_kills_universal();
    player thread init_round_pacing_universal();
}


// ═══════════════════════════════════════════════════════════════════════════
// track_shots_universal / track_hits_universal
// Usa player.lg_stats en vez de player.pers (que no existe en portados).
// ═══════════════════════════════════════════════════════════════════════════
track_shots_universal()
{
    self endon("disconnect");
    level endon("end_game");

    while (true)
    {
        self waittill("weapon_fired");
        if (!isDefined(self.lg_stats))
            self.lg_stats = [];
        if (!isDefined(self.lg_stats["total_shots"]))
            self.lg_stats["total_shots"] = 0;
        self.lg_stats["total_shots"]++;

        // Sincronizar con player.pers si existe (vanilla maps)
        if (isDefined(self.pers))
        {
            if (!isDefined(self.pers["total_shots"]))
                self.pers["total_shots"] = 0;
            self.pers["total_shots"]++;
        }
    }
}

track_hits_universal()
{
    self endon("disconnect");
    level endon("end_game");

    while (true)
    {
        self waittill("damage_feedback_triggered");
        if (!isDefined(self.lg_stats))
            self.lg_stats = [];
        if (!isDefined(self.lg_stats["hits"]))
            self.lg_stats["hits"] = 0;
        self.lg_stats["hits"]++;

        // Sincronizar con player.pers si existe (vanilla maps)
        if (isDefined(self.pers))
        {
            if (!isDefined(self.pers["hits"]))
                self.pers["hits"] = 0;
            self.pers["hits"]++;
        }
    }
}


// ═══════════════════════════════════════════════════════════════════════════
// track_weapon_kills_universal
// Usa get_player_stat_universal() para leer kills/HS correctamente
// en mapas portados donde getpersstat() devuelve 0.
// ═══════════════════════════════════════════════════════════════════════════
track_weapon_kills_universal()
{
    self endon("disconnect");
    level endon("end_game");

    wait 1;

    self.weapon_tracking_last_kills = get_player_stat_universal(self, "kills");
    self.weapon_tracking_last_headshots = get_player_stat_universal(self, "headshots");

    while (true)
    {
        wait 1;

        current_kills = get_player_stat_universal(self, "kills");
        current_headshots = get_player_stat_universal(self, "headshots");

        if (current_kills > self.weapon_tracking_last_kills || current_headshots > self.weapon_tracking_last_headshots)
        {
            current_weapon = self getCurrentWeapon();

            if (!isDefined(current_weapon) || current_weapon == "none" || current_weapon == "")
            {
                if (isDefined(self.primaryweapon) && self.primaryweapon != "none")
                    current_weapon = self.primaryweapon;
                else if (isDefined(self.secondaryweapon) && self.secondaryweapon != "none")
                    current_weapon = self.secondaryweapon;
            }

            if (isDefined(current_weapon) && current_weapon != "none" && current_weapon != "")
            {
                if (!isDefined(self.weapon_kills_data[current_weapon]))
                {
                    self.weapon_kills_data[current_weapon] = spawnStruct();
                    self.weapon_kills_data[current_weapon].kills = 0;
                    self.weapon_kills_data[current_weapon].headshots = 0;
                }

                kills_diff = current_kills - self.weapon_tracking_last_kills;
                headshots_diff = current_headshots - self.weapon_tracking_last_headshots;

                if (kills_diff > 0)
                    self.weapon_kills_data[current_weapon].kills += kills_diff;
                if (headshots_diff > 0)
                    self.weapon_kills_data[current_weapon].headshots += headshots_diff;

                // Backwards compat
                if (kills_diff > 0)
                {
                    if (!isDefined(self.weapon_kills[current_weapon]))
                        self.weapon_kills[current_weapon] = 0;
                    self.weapon_kills[current_weapon] += kills_diff;
                }
            }

            self.weapon_tracking_last_kills = current_kills;
            self.weapon_tracking_last_headshots = current_headshots;
        }
    }
}


// ═══════════════════════════════════════════════════════════════════════════
// init_round_pacing_universal
// Movido desde menu_data.gsc — tracking de duracion por ronda.
// ═══════════════════════════════════════════════════════════════════════════
init_round_pacing_universal()
{
    if (isDefined(level.round_pacing_initialized))
        return;

    level.round_pacing_initialized = true;
    level.round_durations = [];
    level.last_round_start_time = getTime();
    level.pacing_current_round = level.round_number;

    while (true)
    {
        wait 0.5;

        if (level.round_number > level.pacing_current_round)
        {
            current_time = getTime();
            duration = current_time - level.last_round_start_time;
            level.round_durations[level.pacing_current_round] = duration;
            level.pacing_current_round = level.round_number;
            level.last_round_start_time = current_time;
        }
    }
}


// ═══════════════════════════════════════════════════════════════════════════
// init_perks_tracking_universal
// Versión corregida de init_perks_tracking de menu_data.gsc.
// ═══════════════════════════════════════════════════════════════════════════
init_perks_tracking_universal(player)
{
    if (!isDefined(player))
        return;

    if (isDefined(player.perks_tracking_universal_started) && player.perks_tracking_universal_started)
        return;
    player.perks_tracking_universal_started = true;

    if (!isDefined(player.perks_used))
        player.perks_used = [];

    perk_names = [];
    perk_names[0] = "specialty_armorvest";
    perk_names[1] = "specialty_quickrevive";
    perk_names[2] = "specialty_fastreload";
    perk_names[3] = "specialty_rof";
    perk_names[4] = "specialty_longersprint";
    perk_names[5] = "specialty_flakjacket";
    perk_names[6] = "specialty_deadshot";
    perk_names[7] = "specialty_additionalprimaryweapon";
    perk_names[8] = "specialty_grenadepulldeath";
    perk_names[9] = "specialty_finalstand";
    perk_names[10] = "specialty_nomotionsensor";

    foreach (perk_name in perk_names)
    {
        if (!isDefined(player.perks_used[perk_name]))
            player.perks_used[perk_name] = 0;
    }

    player thread track_perks_universal();
}


// ═══════════════════════════════════════════════════════════════════════════
// track_perks_universal
// Detecta perks activos y los registra en player.perks_used Y player.lg_stats.
// ═══════════════════════════════════════════════════════════════════════════
track_perks_universal()
{
    self endon("disconnect");
    level endon("end_game");

    wait 2;

    perk_list = [];
    perk_list[0] = "specialty_armorvest";
    perk_list[1] = "specialty_quickrevive";
    perk_list[2] = "specialty_fastreload";
    perk_list[3] = "specialty_rof";
    perk_list[4] = "specialty_longersprint";
    perk_list[5] = "specialty_flakjacket";
    perk_list[6] = "specialty_deadshot";
    perk_list[7] = "specialty_additionalprimaryweapon";
    perk_list[8] = "specialty_grenadepulldeath";
    perk_list[9] = "specialty_finalstand";
    perk_list[10] = "specialty_nomotionsensor";

    while (true)
    {
        wait 3;

        foreach (perk_name in perk_list)
        {
            if (self hasPerk(perk_name))
            {
                // Registrar en player.perks_used
                if (!isDefined(self.perks_used[perk_name]))
                    self.perks_used[perk_name] = 0;
                if (self.perks_used[perk_name] == 0)
                    self.perks_used[perk_name] = 1;

                // Registrar en player.lg_stats (con sufijo _drank)
                stat_key = perk_name + "_drank";
                if (!isDefined(self.lg_stats))
                    self.lg_stats = [];
                if (!isDefined(self.lg_stats[stat_key]))
                    self.lg_stats[stat_key] = 0;
                if (self.lg_stats[stat_key] == 0)
                    self.lg_stats[stat_key] = 1;
            }
        }

        // Sincronizar perks_drank total
        if (isDefined(self.perks_used))
        {
            total_p = 0;
            perk_keys = getArrayKeys(self.perks_used);
            for (pi = 0; pi < perk_keys.size; pi++)
            {
                pval = self.perks_used[perk_keys[pi]];
                if (isDefined(pval) && pval > 0)
                    total_p += pval;
            }
            if (!isDefined(self.lg_stats))
                self.lg_stats = [];
            self.lg_stats["perks_drank"] = total_p;
        }
    }
}


// ═══════════════════════════════════════════════════════════════════════════
// ON PLAYER CONNECT / SPAWNED TRACKERS
// ═══════════════════════════════════════════════════════════════════════════
on_player_connect_tracker()
{
    level endon("end_game");

    while (true)
    {
        level waittill("connected", player);

        if (isDefined(player) && isPlayer(player))
        {
            init_player_lg_stats(player);
            player thread on_player_spawned_tracker();
        }
    }
}

on_player_spawned_tracker()
{
    self endon("disconnect");
    level endon("end_game");

    while (true)
    {
        self waittill("spawned_player");
        init_weapon_tracking_universal(self);
        init_perks_tracking_universal(self);
        self thread track_distance_universal();
    }
}

track_distance_universal()
{
    self endon("disconnect");
    level endon("end_game");

    if (isDefined(self.distance_tracking_universal_started) && self.distance_tracking_universal_started)
        return;
    self.distance_tracking_universal_started = true;

    self.last_tracked_pos = self.origin;

    while (true)
    {
        wait 1;

        if (isAlive(self))
        {
            dist = int(distance(self.origin, self.last_tracked_pos));
            if (dist > 5 && dist < 1500)
            {
                lg_stat_add(self, "distance_traveled", dist);
            }
            self.last_tracked_pos = self.origin;
        }
    }
}


