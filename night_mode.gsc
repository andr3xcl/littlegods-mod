#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm\_hud_util;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\zombies\_zm;
#include maps\mp\zombies\_zm_perks;
#include maps\mp\zombies\_zm_powerups;
#include maps\mp\gametypes_zm\spawnlogic;
#include maps\mp\gametypes_zm\_hostmigration;



init()
{
    level thread scripts\zm\night_mode\night_mode_core::init();
}

night_mode_toggle(i)
{
    self thread scripts\zm\night_mode\night_mode_core::night_mode_toggle(i);
}

disable_night_mode()
{
    self thread scripts\zm\night_mode\night_mode_core::disable_night_mode();
}

reset_all_night_mode_dvars()
{
    self thread scripts\zm\night_mode\night_mode_core::reset_all_night_mode_dvars();
}

apply_night_vision_exposure(value)
{
    self scripts\zm\night_mode\night_mode_core::apply_night_vision_exposure(value);
}

fog()
{
    self thread scripts\zm\night_mode\night_mode_core::fog();
}

_apply_fog_state(disable_fog)
{
    self scripts\zm\night_mode\night_mode_core::_apply_fog_state(disable_fog);
}

toggle_fog_saved()
{
    self scripts\zm\night_mode\night_mode_core::toggle_fog_saved();
}
