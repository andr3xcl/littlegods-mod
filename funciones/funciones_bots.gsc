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


// ============================================================
// BOT / TEST CLIENT MANAGEMENT (CO-OP QA TOOLS)
// ============================================================
_get_active_bots()
{
    bots = [];
    if (!isDefined(level.players))
        return bots;

    foreach (p in level.players)
    {
        if (isDefined(p) && ((isDefined(p.pers) && isDefined(p.pers["isBot"]) && p.pers["isBot"]) || p isTestClient()))
            bots[bots.size] = p;
    }
    return bots;
}

_refresh_bots_count_label()
{
    bots = _get_active_bots();
    lbl = (scripts\zm\lang\lang::tr("fb_10", self)) + bots.size;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::bot_count_noop, lbl);
}

bot_count_noop()
{
}

spawn_bot_action(silent)
{
    self endon("disconnect");

    bot = addTestClient();
    if (!isDefined(bot))
    {
        if (!isDefined(silent) || !silent)
        {
            self iPrintLnBold(scripts\zm\lang\lang::tr("fb_1", self));
        }
        return undefined;
    }

    bot.pers["isBot"] = true;
    bot thread _init_spawned_bot(self);

    wait 0.35;
    self _refresh_bots_count_label();

    if (!isDefined(silent) || !silent)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fb_2", self));
    }
    return bot;
}

_init_spawned_bot(owner)
{
    self endon("disconnect");

    waited = 0;
    while ((!isDefined(self.sessionstate) || self.sessionstate != "playing") && waited < 2.5)
    {
        self notify("menuresponse", "team_marinesopfor", "autoassign");
        wait 0.15;
        self notify("menuresponse", "changeclass", "class_smg");
        wait 0.25;
        waited += 0.4;
    }

    if (isDefined(owner) && isAlive(self))
    {
        offset = (randomIntRange(-60, 60), randomIntRange(-60, 60), 5);
        self setOrigin(owner.origin + offset);
    }

    _bot_ensure_settings();
    _bot_apply_live_stats(self);

    if (isDefined(level.hd_bots_godmode) && level.hd_bots_godmode)
        self enableInvulnerability();

    if (!isDefined(level.hd_bots_ai_enabled))
        level.hd_bots_ai_enabled = true;

    self thread _bot_ai_think(owner);
}

toggle_bots_ai()
{
    if (!isDefined(level.hd_bots_ai_enabled))
        level.hd_bots_ai_enabled = true;

    level.hd_bots_ai_enabled = !level.hd_bots_ai_enabled;
    status = level.hd_bots_ai_enabled ? "ON" : "OFF";
    lbl = (scripts\zm\lang\lang::tr("fb_11", self)) + status;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bots_ai, lbl);
}

_bot_init_skill_dvars()
{
    if (isDefined(level.hd_bot_dvars_init) && level.hd_bot_dvars_init)
        return;

    level.hd_bot_dvars_init = true;
    setDvar("bot_MinDeathTime", "250");
    setDvar("bot_MaxDeathTime", "500");
    setDvar("bot_MinFireTime", "100");
    setDvar("bot_MaxFireTime", "250");
    setDvar("bot_PitchUp", "-5");
    setDvar("bot_PitchDown", "10");
    setDvar("bot_Fov", "160");
    setDvar("bot_MinAdsTime", "2000");
    setDvar("bot_MaxAdsTime", "4000");
    setDvar("bot_MinCrouchTime", "100");
    setDvar("bot_MaxCrouchTime", "400");
    setDvar("bot_TargetLeadBias", "2");
    setDvar("bot_MinReactionTime", "40");
    setDvar("bot_MaxReactionTime", "70");
    setDvar("bot_StrafeChance", "1");
    setDvar("bot_MinStrafeTime", "3000");
    setDvar("bot_MaxStrafeTime", "6000");
    setDvar("scr_help_dist", "512");
    setDvar("bot_AllowGrenades", "1");
    setDvar("bot_MinGrenadeTime", "1500");
    setDvar("bot_MaxGrenadeTime", "4000");
    setDvar("bot_MeleeDist", "70");
    setDvar("bot_YawSpeed", "4");
    setDvar("bot_SprintDistance", "256");
}

_bot_cancel_all_goals()
{
    goals = array("wander", "revive", "flee", "repair", "wallbuy", "boxBuy", "perkBuy", "papBuy", "doorBuy", "powerup", "avoid_player", "enemy_patrol");
    foreach (g in goals)
    {
        if (self hasGoal(g))
            self cancelGoal(g);
    }
}

_bot_damage_watch()
{
    self notify("hd_bot_damage_watch");
    self endon("hd_bot_damage_watch");
    self endon("disconnect");
    level endon("end_game");

    for (;;)
    {
        self waittill("damage", damage, attacker);
        self.bot_last_damage_time = getTime();
        self.bot_last_attacker = attacker;
    }
}

_bot_is_wonder_weapon(w)
{
    if (!isDefined(w))
        return false;
    if (isSubStr(w, "raygun") || isSubStr(w, "ray_gun") || isSubStr(w, "thunder") || isSubStr(w, "wave") || isSubStr(w, "tesla") || isSubStr(w, "staff") || isSubStr(w, "blundergat") || isSubStr(w, "jetgun") || isSubStr(w, "sliquifier") || isSubStr(w, "paralyzer"))
        return true;
    return false;
}

_bot_is_starter_pistol(w)
{
    if (!isDefined(w) || w == "" || w == "none")
        return true;
    return (w == "m1911_zm" || w == "c96_zm" || w == "fiveseven_zm" || w == "beretta93r_zm");
}

_bot_give_weapon_smart(new_w)
{
    if (!isDefined(new_w) || new_w == "" || new_w == "none")
        return;

    if (self hasWeapon(new_w))
    {
        self switchToWeapon(new_w);
        self giveMaxAmmo(new_w);
        return;
    }

    cur = self getCurrentWeapon();
    primaries = self getWeaponsListPrimaries();
    max_weaps = self hasPerk("specialty_additionalprimaryweapon") ? 3 : 2;
    if (isDefined(primaries) && primaries.size >= max_weaps)
    {
        drop_w = cur;
        foreach (pw in primaries)
        {
            if (_bot_is_starter_pistol(pw))
            {
                drop_w = pw;
                break;
            }
        }
        if (drop_w == cur && _bot_is_wonder_weapon(cur))
        {
            foreach (pw in primaries)
            {
                if (pw != cur && !_bot_is_wonder_weapon(pw))
                {
                    drop_w = pw;
                    break;
                }
            }
        }
        if (isDefined(drop_w) && drop_w != "" && drop_w != "none")
            self takeWeapon(drop_w);
    }

    self giveWeapon(new_w);
    self switchToWeapon(new_w);
    self setSpawnWeapon(new_w);
    self giveMaxAmmo(new_w);
}

_bot_ai_think(owner)
{
    self endon("disconnect");
    level endon("end_game");

    _bot_init_skill_dvars();
    self thread _bot_damage_watch();

    self.bot_next_grenade_time = 0;
    self.bot_next_box_time = 0;
    self.bot_next_wallbuy_time = 0;
    self.bot_next_perk_time = 0;
    self.bot_next_pap_time = 0;
    self.bot_next_door_time = 0;
    self.bot_next_repair_time = 0;
    self.bot_next_powerup_time = 0;
    self.bot_next_aim_time = 0;
    self.bot_next_idle_lookat = 0;
    self.bot_last_damage_time = 0;
    self.bot_flee_until = 0;
    self.bot_idle_looking = false;
    self.bot_next_failsafe_time = getTime() + 4000;
    self.bot_prev_origin = self.origin;
    self.bot_was_disabled = false;

    self allowStand(true);
    self allowCrouch(true);
    self allowProne(false);

    for (;;)
    {
        if (!isDefined(level.hd_bots_ai_enabled) || !level.hd_bots_ai_enabled)
        {
            if (!self.bot_was_disabled)
            {
                self.bot_was_disabled = true;
                self allowAttack(0);
                self pressAds(0);
                self clearLookAt();
                self _bot_cancel_all_goals();
            }
            wait 0.4;
            continue;
        }
        self.bot_was_disabled = false;

        if (!isAlive(self) || self maps\mp\zombies\_zm_laststand::player_is_in_laststand())
        {
            self allowAttack(0);
            self pressAds(0);
            self _bot_cancel_all_goals();
            wait 0.5;
            continue;
        }

        self _bot_manage_ammo();

        // Priority 1: Expert danger detection & smart kiting
        if (level.hd_bot_can_flee)
            self _bot_try_flee();
        else if (self hasGoal("flee"))
            self cancelGoal("flee");

        // Priority 2: Revive downed teammates (humans & other bots)
        reviving = false;
        if (level.hd_bot_can_revive)
            reviving = self _bot_try_revive();
        else if (self hasGoal("revive"))
            self cancelGoal("revive");

        // Priority 3: Combat (smart threat priority, headshots, ADS/hipfire, grenades)
        did_combat = self _bot_try_combat();

        // Priority 4: Full survival progression when not reviving or fleeing
        if (!reviving && !self hasGoal("flee"))
        {
            if (level.hd_bot_can_powerups)
                self _bot_try_pickup_powerup();

            if (!did_combat)
            {
                now = getTime();
                if (level.hd_bot_can_perks && now >= self.bot_next_perk_time)
                    self _bot_try_buy_perks();

                if (level.hd_bot_can_pap && now >= self.bot_next_pap_time)
                    self _bot_try_pap();

                if (level.hd_bot_can_weapons && now >= self.bot_next_wallbuy_time)
                    self _bot_try_buy_wallbuy();

                if (level.hd_bot_can_weapons && now >= self.bot_next_box_time)
                    self _bot_try_mystery_box();

                if (level.hd_bot_can_doors && now >= self.bot_next_door_time)
                    self _bot_try_buy_door();

                if (level.hd_bot_can_repair && now >= self.bot_next_repair_time)
                    self _bot_try_repair_window();
            }

            // Priority 5: Follow owner smoothly
            if (level.hd_bot_follow_owner)
                self _bot_follow_owner(owner, did_combat);
            else if (self hasGoal("wander"))
                self cancelGoal("wander");
        }

        self _bot_avoid_player_blocking(owner);
        self _bot_update_failsafe();

        wait 0.1;
    }
}

_bot_manage_ammo()
{
    weap = self getCurrentWeapon();
    if (!isDefined(weap) || weap == "" || weap == "none")
    {
        weap = (isDefined(level.script) && level.script == "zm_tomb") ? "c96_zm" : "m1911_zm";
        self giveWeapon(weap);
        self switchToWeapon(weap);
        self setSpawnWeapon(weap);
    }

    if (self getWeaponAmmoClip(weap) == 0 && self getWeaponAmmoStock(weap) == 0)
    {
        primaries = self getWeaponsListPrimaries();
        foreach (pw in primaries)
        {
            if (pw != weap && (self getWeaponAmmoClip(pw) + self getWeaponAmmoStock(pw)) > 0)
            {
                self switchToWeapon(pw);
                weap = pw;
                break;
            }
        }
    }

    // ammo_mode: 0 = Normal (reloads & uses real stock), 1 = Infinite stock (still reloads), 2 = Bottomless clip (no reload)
    mode = isDefined(level.hd_bot_ammo_mode) ? level.hd_bot_ammo_mode : 1;
    if (mode == 2)
    {
        clip_sz = weaponClipSize(weap);
        if (clip_sz > 0 && self getWeaponAmmoClip(weap) < clip_sz)
            self setWeaponAmmoClip(weap, clip_sz);
        if (self getWeaponAmmoStock(weap) < 25)
            self giveMaxAmmo(weap);
    }
    else if (mode == 1)
    {
        if (self getWeaponAmmoStock(weap) < 25)
            self giveMaxAmmo(weap);
    }
}

_bot_try_flee()
{
    now = getTime();
    if (self hasGoal("flee"))
    {
        if (self atGoal("flee") || now >= self.bot_flee_until)
            self cancelGoal("flee");
        return;
    }

    zombies = getAIArray("axis");
    if (!isDefined(zombies) || zombies.size == 0)
        return;

    recent_dmg = (now - self.bot_last_damage_time) < 900;
    near_count = 0;
    danger_close = false;
    threat_sum = (0, 0, 0);

    foreach (z in zombies)
    {
        if (!isDefined(z) || !isAlive(z))
            continue;
        d2 = distanceSquared(self.origin, z.origin);
        if (d2 <= 9025) // 95^2
            danger_close = true;
        if (d2 <= 25600) // 160^2
        {
            near_count++;
            threat_sum += z.origin;
        }
    }

    if (!danger_close && near_count < 2 && !(recent_dmg && near_count >= 1))
        return;

    nodes = getNodesInRadiusSorted(self.origin, 750, 180, 512);
    if (!isDefined(nodes) || nodes.size == 0)
        return;

    // Pick the reachable node furthest away from the average threat direction
    threat_center = (near_count > 0) ? (threat_sum / near_count) : self.origin;
    best_node = undefined;
    best_score = -1;

    checked = 0;
    foreach (node in nodes)
    {
        if (abs(node.origin[2] - self.origin[2]) > 96)
            continue;
        if (findPath(self.origin, node.origin, undefined, 0, 1))
        {
            sc = distanceSquared(node.origin, threat_center);
            if (sc > best_score)
            {
                best_score = sc;
                best_node = node;
            }
            checked++;
            if (checked >= 6)
                break;
        }
    }

    if (isDefined(best_node))
    {
        self clearLookAt();
        self.bot_idle_looking = false;
        self.bot_flee_until = now + 2200;
        self addGoal(best_node.origin, 28, 4, "flee");
    }
}

_bot_follow_owner(owner, did_combat)
{
    if (!isDefined(owner) || !isAlive(owner))
        return;

    dist = distance(self.origin, owner.origin);
    if (dist > 1650 && owner isOnGround())
    {
        safe_node = getNearestNode(owner.origin);
        if (isDefined(safe_node) && sightTracePassed(safe_node.origin + (0, 0, 20), owner.origin + (0, 0, 20), false, self))
            self setOrigin(safe_node.origin);
        else
            self setOrigin(owner.origin + (randomIntRange(-50, 50), randomIntRange(-50, 50), 5));

        self _bot_cancel_all_goals();
        return;
    }

    if (dist > 190)
    {
        if (!self hasGoal("wander") || distance(self getGoal("wander"), owner.origin) > 200)
            self addGoal(owner.origin, 140, 1, "wander");
    }
    else if (self hasGoal("wander") && self atGoal("wander"))
    {
        self cancelGoal("wander");
    }

    if (did_combat)
        return;

    // Smooth idle lookAt without calling lookAt/clearLookAt every frame
    if (isDefined(self getLookAheadDir()))
    {
        if (self.bot_idle_looking)
        {
            self clearLookAt();
            self.bot_idle_looking = false;
        }
    }
    else if (getTime() >= self.bot_next_idle_lookat)
    {
        self lookAt(owner.origin + (0, 0, 48));
        self.bot_idle_looking = true;
        self.bot_next_idle_lookat = getTime() + randomIntRange(1500, 3000);
    }
}

_bot_avoid_player_blocking(owner)
{
    if (!isDefined(owner) || !isAlive(owner))
        return;

    if (distanceSquared(self.origin, owner.origin) < 1444) // 38^2
    {
        if (!self hasGoal("avoid_player"))
        {
            dir = vectorNormalize(self.origin - owner.origin);
            try_pos = self.origin + (dir[0] * 90, dir[1] * 90, 0);
            if (findPath(self.origin, try_pos, undefined, 0, 1))
            {
                self addGoal(try_pos, 24, 3, "avoid_player");
            }
            else
            {
                nodes = getNodesInRadius(self.origin, 220, 60);
                if (isDefined(nodes) && nodes.size > 0)
                    self addGoal(nodes[0].origin, 24, 3, "avoid_player");
            }
        }
    }
    else if (self hasGoal("avoid_player"))
    {
        self cancelGoal("avoid_player");
    }
}

_bot_update_failsafe()
{
    now = getTime();
    if (now < self.bot_next_failsafe_time)
        return;

    self.bot_next_failsafe_time = now + 3500;

    if (!self atGoal() && distance2DSquared(self.bot_prev_origin, self.origin) < 256)
    {
        self _bot_cancel_all_goals();
        nodes = getNodesInRadius(self.origin, 320, 40);
        if (isDefined(nodes) && nodes.size > 0)
        {
            nodes = array_randomize(nodes);
            foreach (node in nodes)
            {
                if (abs(node.origin[2] - self.origin[2]) <= 40 && findPath(self.origin, node.origin, undefined, 0, 1))
                {
                    self addGoal(node.origin, 24, 3, "flee");
                    break;
                }
            }
        }
    }
    self.bot_prev_origin = self.origin;
}

_bot_try_revive()
{
    if (!isDefined(level.players))
        return false;

    downed = undefined;
    best_dist = 2400;
    foreach (p in level.players)
    {
        if (!isDefined(p) || p == self)
            continue;
        if (p maps\mp\zombies\_zm_laststand::player_is_in_laststand())
        {
            d = distance(self.origin, p.origin);
            if (d < best_dist)
            {
                best_dist = d;
                downed = p;
            }
        }
    }

    if (!isDefined(downed))
    {
        if (self hasGoal("revive"))
            self cancelGoal("revive");
        return false;
    }

    if (self hasGoal("flee"))
        self cancelGoal("flee");

    if (!self hasGoal("revive") || distance(self getGoal("revive"), downed.origin) > 65)
        self addGoal(downed.origin, 55, 5, "revive");

    if (self atGoal("revive") || distance2D(self.origin, downed.origin) <= 85)
    {
        self allowAttack(0);
        self pressAds(0);
        self lookAt(downed.origin + (0, 0, 24));
        if (isDefined(downed.revivetrigger))
            downed.revivetrigger disable_trigger();
        wait 0.65;
        if (isDefined(downed) && isDefined(downed.revivetrigger))
            downed.revivetrigger enable_trigger();

        if (isDefined(self) && isAlive(self) && !self maps\mp\zombies\_zm_laststand::player_is_in_laststand() && isDefined(downed) && downed maps\mp\zombies\_zm_laststand::player_is_in_laststand())
        {
            downed maps\mp\zombies\_zm_laststand::auto_revive(self);
            self.score += 500;
            if (isDefined(downed.name))
                iPrintLn("^2[BOT] ^7" + self.name + " revivio a ^2" + downed.name);
        }
        self cancelGoal("revive");
    }
    return true;
}

_bot_on_target(aim_target, radius)
{
    angles = self getPlayerAngles();
    forward = anglesToForward(angles);
    origin = self getPlayerCameraPos();
    len = distance(aim_target, origin);
    end = origin + (forward[0] * len, forward[1] * len, forward[2] * len);
    return (distance2DSquared(aim_target, end) < (radius * radius));
}

_bot_should_hip_fire(weap, dist)
{
    if (!isDefined(weap) || weap == "" || weap == "none")
        return false;
    if (weaponIsDualWield(weap))
        return true;

    cls = weaponClass(weap);
    if (cls == "spread")
        return (dist < 400);
    if (cls == "smg")
        return (dist < 300);
    if (cls == "pistol")
        return (dist < 220);
    if (cls == "mg" || cls == "rifle")
        return (dist < 250);
    return (dist < 240);
}

_bot_try_combat()
{
    if (self hasGoal("flee"))
    {
        self allowAttack(0);
        self pressAds(0);
        return false;
    }

    zombies = getAIArray("axis");
    if (!isDefined(zombies) || zombies.size == 0)
    {
        self allowAttack(0);
        self pressAds(0);
        return false;
    }

    eye = self getEye();
    best_z = undefined;
    best_dist = 1150;

    foreach (z in zombies)
    {
        if (!isDefined(z) || !isAlive(z))
            continue;
        d = distance(self.origin, z.origin);
        if (d < best_dist)
        {
            tpos = z.origin + (0, 0, 50);
            if (sightTracePassed(eye, tpos, false, self))
            {
                best_dist = d;
                best_z = z;
            }
        }
    }

    if (!isDefined(best_z))
    {
        self allowAttack(0);
        self pressAds(0);
        return false;
    }

    aim_mode = isDefined(level.hd_bot_aim_mode) ? level.hd_bot_aim_mode : 0;
    if (aim_mode == 0)
    {
        head_pos = best_z getTagOrigin("j_head");
        aim_pos = isDefined(head_pos) ? head_pos : (best_z.origin + (0, 0, 54));
    }
    else if (aim_mode == 1)
    {
        aim_pos = best_z.origin + (0, 0, 40);
    }
    else
    {
        aim_pos = best_z.origin + (randomIntRange(-18, 18), randomIntRange(-18, 18), randomIntRange(28, 52));
    }

    now = getTime();
    if (now >= self.bot_next_aim_time)
    {
        self.bot_next_aim_time = now + 180;
        self lookAt(aim_pos);
        self.bot_idle_looking = true;
    }

    // Tactical grenade at zombie clusters (>= 3 zombies within 165u)
    if (level.hd_bot_can_grenades && now >= self.bot_next_grenade_time && best_dist >= 220 && best_dist <= 650)
    {
        cluster = 0;
        foreach (z2 in zombies)
        {
            if (isDefined(z2) && isAlive(z2) && distance(best_z.origin, z2.origin) <= 165)
                cluster++;
        }
        if (cluster >= 3)
        {
            self.bot_next_grenade_time = now + 12000;
            self thread _bot_throw_grenade(best_z.origin + (0, 0, 20));
        }
    }

    weap = self getCurrentWeapon();
    if (!self isReloading() && !_bot_should_hip_fire(weap, best_dist))
        self pressAds(1);
    else
        self pressAds(0);

    if (self _bot_on_target(aim_pos, 42))
        self allowAttack(1);
    else
        self allowAttack(0);

    return true;
}

_bot_throw_grenade(target_pos)
{
    self endon("disconnect");

    nade = spawn("script_model", self getEye());
    if (!isDefined(nade))
        return;

    nade setModel("t6_wpn_grenade_frag_world");
    nade moveTo(target_pos, 0.55, 0.1, 0.1);
    wait 0.65;

    if (isDefined(nade))
    {
        pos = nade.origin;
        nade playsound("wpn_grenade_explode");
        if (isDefined(level._effect) && isDefined(level._effect["def_explosion"]))
            playFX(level._effect["def_explosion"], pos);
        radiusDamage(pos, 220, 650, 150, self);
        nade delete();
    }
}

_bot_try_pickup_powerup()
{
    if (getTime() < self.bot_next_powerup_time)
        return false;
    if (!isDefined(level.active_powerups) || level.active_powerups.size == 0)
    {
        if (self hasGoal("powerup"))
            self cancelGoal("powerup");
        return false;
    }

    best_pu = undefined;
    best_dist = 520;
    foreach (pu in level.active_powerups)
    {
        if (!isDefined(pu))
            continue;
        d = distance(self.origin, pu.origin);
        if (d < best_dist && findPath(self.origin, pu.origin, undefined, 0, 1))
        {
            best_dist = d;
            best_pu = pu;
        }
    }

    if (!isDefined(best_pu))
    {
        if (self hasGoal("powerup"))
            self cancelGoal("powerup");
        return false;
    }

    if (!self hasGoal("powerup") || distance(self getGoal("powerup"), best_pu.origin) > 40)
        self addGoal(best_pu.origin, 28, 2, "powerup");

    self.bot_next_powerup_time = getTime() + 400;
    return true;
}

_bot_try_buy_perks()
{
    if (!isDefined(self.score) || self.score < 1500)
        return false;

    machines = getEntArray("zombie_vending", "targetname");
    if (!isDefined(machines) || machines.size == 0)
        return false;

    perks = array("specialty_armorvest", "specialty_quickrevive", "specialty_fastreload", "specialty_rof", "specialty_longersprint", "specialty_deadshot", "specialty_additionalprimaryweapon");
    costs = array(2500, 1500, 3000, 2000, 2000, 1500, 4000);
    power_on = flag("power_on");

    best_machine = undefined;
    best_perk = undefined;
    best_cost = 0;
    best_score = 999999;

    foreach (m in machines)
    {
        if (!isDefined(m) || !isDefined(m.script_noteworthy))
            continue;
        if (m.script_noteworthy == "specialty_weapupgrade")
            continue;
        if (isDefined(m.is_locked) && m.is_locked)
            continue;
        if (!power_on && m.script_noteworthy != "specialty_quickrevive")
            continue;

        for (i = 0; i < perks.size; i++)
        {
            if (m.script_noteworthy == perks[i])
            {
                if (!self hasPerk(perks[i]) && self.score >= costs[i])
                {
                    d = distance(self.origin, m.origin);
                    if (d <= 750 && findPath(self.origin, m.origin, undefined, 0, 1))
                    {
                        // Prioritize Juggernog strongly
                        prio_d = (perks[i] == "specialty_armorvest") ? (d * 0.4) : d;
                        if (prio_d < best_score)
                        {
                            best_score = prio_d;
                            best_machine = m;
                            best_perk = perks[i];
                            best_cost = costs[i];
                        }
                    }
                }
                break;
            }
        }
    }

    if (!isDefined(best_machine))
    {
        if (self hasGoal("perkBuy"))
            self cancelGoal("perkBuy");
        return false;
    }

    if (!self hasGoal("perkBuy") || distance(self getGoal("perkBuy"), best_machine.origin) > 50)
        self addGoal(best_machine.origin, 65, 2, "perkBuy");

    if (self atGoal("perkBuy") || distance(self.origin, best_machine.origin) <= 95)
    {
        self lookAt(best_machine.origin + (0, 0, 40));
        if (self.score >= best_cost && !self hasPerk(best_perk))
        {
            self maps\mp\zombies\_zm_score::minus_to_player_score(best_cost);
            self thread maps\mp\zombies\_zm_perks::give_perk(best_perk);
            self playsound("zmb_cha_ching");
            self.bot_next_perk_time = getTime() + 4000;
        }
        self cancelGoal("perkBuy");
    }
    return true;
}

_bot_try_pap()
{
    if (!isDefined(self.score) || self.score < 5000)
        return false;
    if (isDefined(level.round_number) && level.round_number < 2)
        return false;

    cur = self getCurrentWeapon();
    if (_bot_is_starter_pistol(cur) || maps\mp\zombies\_zm_weapons::is_weapon_upgraded(cur))
    {
        if (self hasGoal("papBuy"))
            self cancelGoal("papBuy");
        return false;
    }

    upg = maps\mp\zombies\_zm_weapons::get_upgrade_weapon(cur);
    if (!isDefined(upg) || upg == "" || upg == "none" || upg == cur)
        return false;

    machines = getEntArray("zombie_vending", "targetname");
    if (!isDefined(machines) || machines.size == 0)
        return false;

    best_pap = undefined;
    best_dist = 800;
    foreach (m in machines)
    {
        if (!isDefined(m) || !isDefined(m.script_noteworthy))
            continue;
        if (m.script_noteworthy != "specialty_weapupgrade")
            continue;
        if (isDefined(m.is_locked) && m.is_locked)
            continue;
        d = distance(self.origin, m.origin);
        if (d < best_dist && findPath(self.origin, m.origin, undefined, 0, 1))
        {
            best_dist = d;
            best_pap = m;
        }
    }

    if (!isDefined(best_pap))
    {
        if (self hasGoal("papBuy"))
            self cancelGoal("papBuy");
        return false;
    }

    if (!self hasGoal("papBuy") || distance(self getGoal("papBuy"), best_pap.origin) > 50)
        self addGoal(best_pap.origin, 65, 2, "papBuy");

    if (self atGoal("papBuy") || best_dist <= 95)
    {
        self lookAt(best_pap.origin + (0, 0, 40));
        if (self.score >= 5000 && !maps\mp\zombies\_zm_weapons::is_weapon_upgraded(cur))
        {
            self maps\mp\zombies\_zm_score::minus_to_player_score(5000);
            self takeWeapon(cur);
            self giveWeapon(upg);
            self switchToWeapon(upg);
            self setSpawnWeapon(upg);
            self giveMaxAmmo(upg);
            self playsound("zmb_cha_ching");
            self.bot_next_pap_time = getTime() + 15000;
        }
        self cancelGoal("papBuy");
    }
    return true;
}

_bot_try_buy_door()
{
    if (!isDefined(self.score) || self.score < 1250)
        return false;
    if (isDefined(level.hd_bot_door_time) && getTime() < level.hd_bot_door_time)
        return false;

    doors = getEntArray("zombie_door", "targetname");
    debris = getEntArray("zombie_debris", "targetname");
    all_doors = [];
    if (isDefined(doors))
    {
        foreach (d in doors) all_doors[all_doors.size] = d;
    }
    if (isDefined(debris))
    {
        foreach (d in debris) all_doors[all_doors.size] = d;
    }

    if (all_doors.size == 0)
        return false;

    power_on = flag("power_on");
    best_door = undefined;
    best_dist = 300;

    foreach (door in all_doors)
    {
        if (!isDefined(door) || !isDefined(door.origin))
            continue;
        if ((isDefined(door._door_open) && door._door_open) || (isDefined(door.has_been_opened) && door.has_been_opened))
            continue;
        if (isDefined(door.script_noteworthy) && (door.script_noteworthy == "electric_door" || door.script_noteworthy == "local_electric_door") && !power_on)
            continue;

        cost = isDefined(door.zombie_cost) ? door.zombie_cost : 1000;
        if (self.score < (cost + 400))
            continue;

        dist = distance(self.origin, door.origin);
        if (dist < best_dist)
        {
            best_dist = dist;
            best_door = door;
        }
    }

    if (!isDefined(best_door))
    {
        if (self hasGoal("doorBuy"))
            self cancelGoal("doorBuy");
        return false;
    }

    if (!self hasGoal("doorBuy") || distance(self getGoal("doorBuy"), best_door.origin) > 50)
        self addGoal(best_door.origin, 65, 2, "doorBuy");

    if (self atGoal("doorBuy") || best_dist <= 95)
    {
        cost = isDefined(best_door.zombie_cost) ? best_door.zombie_cost : 1000;
        if (self.score >= cost && !(isDefined(best_door.has_been_opened) && best_door.has_been_opened))
        {
            self lookAt(best_door.origin + (0, 0, 20));
            level.hd_bot_door_time = getTime() + 8000;
            self.bot_next_door_time = getTime() + 10000;
            self maps\mp\zombies\_zm_score::minus_to_player_score(cost);
            if (isDefined(best_door.door_buy))
                best_door thread [[best_door.door_buy]]();
            else
                best_door thread maps\mp\zombies\_zm_blockers::door_opened(cost);
            best_door._door_open = 1;
            best_door.has_been_opened = 1;
            self playsound("zmb_cha_ching");
        }
        self cancelGoal("doorBuy");
    }
    return true;
}

_bot_try_repair_window()
{
    if (!isDefined(level.exterior_goals) || level.exterior_goals.size == 0)
        return false;

    best_goal = undefined;
    best_dist = 450;
    best_piece = -1;

    foreach (goal in level.exterior_goals)
    {
        if (!isDefined(goal) || !isDefined(goal.zbarrier))
            continue;
        d = distance(self.origin, goal.origin);
        if (d < best_dist)
        {
            num = goal.zbarrier getNumZBarrierPieces();
            for (i = 0; i < num; i++)
            {
                if (goal.zbarrier getZBarrierPieceState(i) == "open" && findPath(self.origin, goal.origin, undefined, 0, 1))
                {
                    best_dist = d;
                    best_goal = goal;
                    best_piece = i;
                    break;
                }
            }
        }
    }

    if (!isDefined(best_goal) || best_piece < 0)
    {
        if (self hasGoal("repair"))
            self cancelGoal("repair");
        return false;
    }

    if (!self hasGoal("repair") || distance(self getGoal("repair"), best_goal.origin) > 50)
        self addGoal(best_goal.origin, 65, 2, "repair");

    if (self atGoal("repair") || best_dist <= 85)
    {
        self lookAt(best_goal.origin + (0, 0, 35));
        best_goal.zbarrier setZBarrierPieceState(best_piece, "closed");
        self playsound("zmb_repair_board");
        self.score += 10;
        self.bot_next_repair_time = getTime() + 900;
        self cancelGoal("repair");
    }
    return true;
}

_bot_try_buy_wallbuy()
{
    if (!isDefined(self.score) || self.score < 1200)
        return false;

    cur = self getCurrentWeapon();
    primaries = self getWeaponsListPrimaries();
    has_only_starter = (_bot_is_starter_pistol(cur) && (!isDefined(primaries) || primaries.size <= 1));
    if (!has_only_starter)
    {
        if (self hasGoal("wallbuy"))
            self cancelGoal("wallbuy");
        return false;
    }

    wallbuys = isDefined(level._spawned_wallbuys) ? level._spawned_wallbuys : getentarray("weapon_upgrade", "targetname");
    if (!isDefined(wallbuys) || wallbuys.size == 0)
        return false;

    best_wb = undefined;
    best_dist = 700;
    foreach (wb in wallbuys)
    {
        if (!isDefined(wb) || !isDefined(wb.zombie_weapon_upgrade))
            continue;
        d = distance(self.origin, wb.origin);
        if (d < best_dist && findPath(self.origin, wb.origin, undefined, 0, 1))
        {
            best_dist = d;
            best_wb = wb;
        }
    }

    if (!isDefined(best_wb))
    {
        if (self hasGoal("wallbuy"))
            self cancelGoal("wallbuy");
        return false;
    }

    if (!self hasGoal("wallbuy") || distance(self getGoal("wallbuy"), best_wb.origin) > 50)
        self addGoal(best_wb.origin, 70, 2, "wallbuy");

    if (self atGoal("wallbuy") || best_dist <= 95)
    {
        self lookAt(best_wb.origin + (0, 0, 20));
        cost = isDefined(best_wb.cost) ? best_wb.cost : 1200;
        if (self.score >= cost)
        {
            self maps\mp\zombies\_zm_score::minus_to_player_score(cost);
            self _bot_give_weapon_smart(best_wb.zombie_weapon_upgrade);
            self playsound("zmb_cha_ching");
            self.bot_next_wallbuy_time = getTime() + 15000;
        }
        self cancelGoal("wallbuy");
    }
    return true;
}

_bot_try_mystery_box()
{
    cost = isDefined(level.zombie_treasure_chest_cost) ? level.zombie_treasure_chest_cost : 950;
    if (!isDefined(self.score) || self.score < (cost + 500))
        return false;
    if (!isDefined(level.chests) || level.chests.size == 0)
        return false;

    // Don't spam box if already holding 2 strong / upgraded / wonder weapons unless rich
    primaries = self getWeaponsListPrimaries();
    strong_count = 0;
    if (isDefined(primaries))
    {
        foreach (pw in primaries)
        {
            if (_bot_is_wonder_weapon(pw) || maps\mp\zombies\_zm_weapons::is_weapon_upgraded(pw))
                strong_count++;
        }
    }
    if (strong_count >= 2 && self.score < 5000)
        return false;

    active_chest = undefined;
    foreach (c in level.chests)
    {
        if (isDefined(c) && (!isDefined(c.hidden) || !c.hidden) && findPath(self.origin, c.origin, undefined, 0, 1))
        {
            active_chest = c;
            break;
        }
    }

    if (!isDefined(active_chest))
    {
        if (self hasGoal("boxBuy"))
            self cancelGoal("boxBuy");
        return false;
    }

    d = distance(self.origin, active_chest.origin);
    if (d > 800)
        return false;

    if (!self hasGoal("boxBuy") || distance(self getGoal("boxBuy"), active_chest.origin) > 50)
        self addGoal(active_chest.origin, 70, 2, "boxBuy");

    if (self atGoal("boxBuy") || d <= 95)
    {
        self lookAt(active_chest.origin + (0, 0, 20));
        if (isDefined(level.weaponList) && level.weaponList.size > 0)
        {
            self maps\mp\zombies\_zm_score::minus_to_player_score(cost);
            rw = level.weaponList[randomInt(level.weaponList.size)];
            if (isDefined(rw) && rw != "" && rw != "none")
            {
                self _bot_give_weapon_smart(rw);
                self playsound("zmb_cha_ching");
            }
            self.bot_next_box_time = getTime() + 20000;
       }
        self cancelGoal("boxBuy");
    }
    return true;
}

kick_one_bot_action()
{
    bots = _get_active_bots();
    if (bots.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fb_3", self));
        return;
    }

    target = bots[bots.size - 1];
    kick(target getEntityNumber());
    wait 0.2;
    self _refresh_bots_count_label();

    self iPrintLnBold(scripts\zm\lang\lang::tr("fb_4", self));
}

kick_all_bots_action()
{
    bots = _get_active_bots();
    if (bots.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fb_3", self));
        return;
    }

    foreach (b in bots)
    {
        if (isDefined(b))
            kick(b getEntityNumber());
    }
    wait 0.2;
    self _refresh_bots_count_label();

    self iPrintLnBold(scripts\zm\lang\lang::tr("fb_5", self));
}

teleport_bots_to_me()
{
    bots = _get_active_bots();
    if (bots.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fb_3", self));
        return;
    }

    moved = 0;
    foreach (b in bots)
    {
        if (isDefined(b) && isAlive(b))
        {
            offset = (randomIntRange(-60, 60), randomIntRange(-60, 60), 5);
            b setOrigin(self.origin + offset);
            moved++;
        }
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fb_6", moved, self));
}

toggle_bots_godmode()
{
    if (!isDefined(level.hd_bots_godmode))
        level.hd_bots_godmode = false;

    level.hd_bots_godmode = !level.hd_bots_godmode;
    bots = _get_active_bots();

    foreach (b in bots)
    {
        if (isDefined(b))
        {
            if (level.hd_bots_godmode) b enableInvulnerability();
            else                       b disableInvulnerability();
        }
    }

    status = level.hd_bots_godmode ? "ON" : "OFF";
    lbl = (scripts\zm\lang\lang::tr("fb_12", self)) + status;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bots_godmode, lbl);
}

give_bots_points()
{
    bots = _get_active_bots();
    if (bots.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fb_3", self));
        return;
    }

    foreach (b in bots)
    {
        if (isDefined(b))
            b.score += 10000;
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr("fb_7", self));
}

give_bots_current_weapon()
{
    bots = _get_active_bots();
    if (bots.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fb_3", self));
        return;
    }

    weap = self getCurrentWeapon();
    if (!isDefined(weap) || weap == "" || weap == "none")
        return;

    foreach (b in bots)
    {
        if (isDefined(b) && isAlive(b))
        {
            b giveWeapon(weap);
            b switchToWeapon(weap);
            b giveMaxAmmo(weap);
        }
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr("fb_8", self));
}

revive_all_bots()
{
    bots = _get_active_bots();
    if (bots.size == 0)
    {
        self iPrintLnBold(scripts\zm\lang\lang::tr("fb_3", self));
        return;
    }

    revived = 0;
    foreach (b in bots)
    {
        if (!isDefined(b))
            continue;

        if (b maps\mp\zombies\_zm_laststand::player_is_in_laststand())
        {
            b maps\mp\zombies\_zm_laststand::auto_revive(b);
            revived++;
        }
        else if (!isAlive(b) && isDefined(level.spawnPlayer))
        {
            b [[level.spawnPlayer]]();
            revived++;
        }
    }

    self iPrintLnBold(scripts\zm\lang\lang::tr1("fb_9", revived, self));
}

_bot_ensure_settings()
{
    if (!isDefined(level.hd_bot_max_health))   level.hd_bot_max_health = 100;
    if (!isDefined(level.hd_bot_ammo_mode))    level.hd_bot_ammo_mode = 1;
    if (!isDefined(level.hd_bot_speed_scale))  level.hd_bot_speed_scale = 1.0;
    if (!isDefined(level.hd_bot_aim_mode))     level.hd_bot_aim_mode = 0;
    if (!isDefined(level.hd_bot_can_revive))   level.hd_bot_can_revive = true;
    if (!isDefined(level.hd_bot_can_perks))    level.hd_bot_can_perks = true;
    if (!isDefined(level.hd_bot_can_pap))      level.hd_bot_can_pap = true;
    if (!isDefined(level.hd_bot_can_weapons))  level.hd_bot_can_weapons = true;
    if (!isDefined(level.hd_bot_can_doors))    level.hd_bot_can_doors = true;
    if (!isDefined(level.hd_bot_can_repair))   level.hd_bot_can_repair = true;
    if (!isDefined(level.hd_bot_can_grenades)) level.hd_bot_can_grenades = true;
    if (!isDefined(level.hd_bot_can_powerups)) level.hd_bot_can_powerups = true;
    if (!isDefined(level.hd_bot_follow_owner)) level.hd_bot_follow_owner = true;
    if (!isDefined(level.hd_bot_can_flee))     level.hd_bot_can_flee = true;
}

_bot_apply_live_stats(bot)
{
    if (!isDefined(bot))
        return;
    _bot_ensure_settings();
    if (isAlive(bot))
    {
        bot.maxhealth = level.hd_bot_max_health;
        bot.health = level.hd_bot_max_health;
        bot setMoveSpeedScale(level.hd_bot_speed_scale);
    }
}

cycle_bot_health()
{
    _bot_ensure_settings();
    vals = array(100, 150, 250, 500, 1000, 2500, 5000);
    idx = 0;
    for (i = 0; i < vals.size; i++)
    {
        if (vals[i] == level.hd_bot_max_health)
        {
            idx = (i + 1) % vals.size;
            break;
        }
    }
    level.hd_bot_max_health = vals[idx];
    foreach (b in _get_active_bots())
        _bot_apply_live_stats(b);

    lbl = (scripts\zm\lang\lang::tr("fb_13", self)) + level.hd_bot_max_health;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_bot_health, lbl);
}

cycle_bot_ammo_mode()
{
    _bot_ensure_settings();
    level.hd_bot_ammo_mode = (level.hd_bot_ammo_mode + 1) % 3;
    lbl = _bot_get_ammo_mode_label(scripts\zm\lang\lang::get_lang_code(self));
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_bot_ammo_mode, lbl);
}

_bot_get_ammo_mode_label(lang)
{
    _bot_ensure_settings();
    return scripts\zm\lang\lang::tr_by_code(lang, "bot_ammo_" + level.hd_bot_ammo_mode);
}

cycle_bot_speed()
{
    _bot_ensure_settings();
    vals = array(1.0, 1.25, 1.5, 2.0);
    idx = 0;
    for (i = 0; i < vals.size; i++)
    {
        if (abs(vals[i] - level.hd_bot_speed_scale) < 0.05)
        {
            idx = (i + 1) % vals.size;
            break;
        }
    }
    level.hd_bot_speed_scale = vals[idx];
    foreach (b in _get_active_bots())
    {
        if (isDefined(b) && isAlive(b))
            b setMoveSpeedScale(level.hd_bot_speed_scale);
    }

    lbl = (scripts\zm\lang\lang::tr("fb_14", self)) + level.hd_bot_speed_scale + "x";
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_bot_speed, lbl);
}

cycle_bot_aim_mode()
{
    _bot_ensure_settings();
    level.hd_bot_aim_mode = (level.hd_bot_aim_mode + 1) % 3;
    if (level.hd_bot_aim_mode == 0)      setDvar("bot_YawSpeed", "5");
    else if (level.hd_bot_aim_mode == 1) setDvar("bot_YawSpeed", "4");
    else                                 setDvar("bot_YawSpeed", "2");

    lbl = _bot_get_aim_mode_label(scripts\zm\lang\lang::get_lang_code(self));
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::cycle_bot_aim_mode, lbl);
}

_bot_get_aim_mode_label(lang)
{
    _bot_ensure_settings();
    return scripts\zm\lang\lang::tr_by_code(lang, "bot_aim_" + level.hd_bot_aim_mode);
}

_bot_toggle_flag_lbl(val, lang_key)
{
    st = val ? "^2ON" : "^1OFF";
    return scripts\zm\lang\lang::tr(lang_key, self) + ": " + st;
}

toggle_bot_can_revive()
{
    _bot_ensure_settings();
    level.hd_bot_can_revive = !level.hd_bot_can_revive;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_revive, self _bot_toggle_flag_lbl(level.hd_bot_can_revive, "bot_flag_revive"));
}

toggle_bot_can_perks()
{
    _bot_ensure_settings();
    level.hd_bot_can_perks = !level.hd_bot_can_perks;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_perks, self _bot_toggle_flag_lbl(level.hd_bot_can_perks, "bot_flag_perks"));
}

toggle_bot_can_pap()
{
    _bot_ensure_settings();
    level.hd_bot_can_pap = !level.hd_bot_can_pap;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_pap, self _bot_toggle_flag_lbl(level.hd_bot_can_pap, "bot_flag_pap"));
}

toggle_bot_can_weapons()
{
    _bot_ensure_settings();
    level.hd_bot_can_weapons = !level.hd_bot_can_weapons;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_weapons, self _bot_toggle_flag_lbl(level.hd_bot_can_weapons, "bot_flag_weapons"));
}

toggle_bot_can_doors()
{
    _bot_ensure_settings();
    level.hd_bot_can_doors = !level.hd_bot_can_doors;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_doors, self _bot_toggle_flag_lbl(level.hd_bot_can_doors, "bot_flag_doors"));
}

toggle_bot_can_repair()
{
    _bot_ensure_settings();
    level.hd_bot_can_repair = !level.hd_bot_can_repair;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_repair, self _bot_toggle_flag_lbl(level.hd_bot_can_repair, "bot_flag_repair"));
}

toggle_bot_can_grenades()
{
    _bot_ensure_settings();
    level.hd_bot_can_grenades = !level.hd_bot_can_grenades;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_grenades, self _bot_toggle_flag_lbl(level.hd_bot_can_grenades, "bot_flag_grenades"));
}

toggle_bot_can_powerups()
{
    _bot_ensure_settings();
    level.hd_bot_can_powerups = !level.hd_bot_can_powerups;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_powerups, self _bot_toggle_flag_lbl(level.hd_bot_can_powerups, "bot_flag_powerups"));
}

toggle_bot_follow_owner()
{
    _bot_ensure_settings();
    level.hd_bot_follow_owner = !level.hd_bot_follow_owner;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_follow_owner, self _bot_toggle_flag_lbl(level.hd_bot_follow_owner, "bot_flag_follow"));
}

toggle_bot_can_flee()
{
    _bot_ensure_settings();
    level.hd_bot_can_flee = !level.hd_bot_can_flee;
    self scripts\zm\funciones\funciones_core::_refresh_menu_item_label(::toggle_bot_can_flee, self _bot_toggle_flag_lbl(level.hd_bot_can_flee, "bot_flag_flee"));
}
