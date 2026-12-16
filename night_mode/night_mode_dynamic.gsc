#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes_zm\_hud_util;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\zombies\_zm;
#include maps\mp\zombies\_zm_perks;
#include maps\mp\zombies\_zm_powerups;
#include maps\mp\gametypes_zm\spawnlogic;
#include maps\mp\gametypes_zm\_hostmigration;



rotate_skydome()
{
	if ( level.script == "zm_tomb" || level.script == "zm_prison" )
	{
		return;
	}
	
	x = 360;
	
	level endon( "game_ended" );
	self endon( "disconnect" );
    self endon( "disable_nightmode" );
    self endon( "stop_night_threads" );
	
	for(;;)
	{
		x -= 0.025;

		if ( x < 0 )
		{
			x += 360;
		}

		self setclientdvar( "r_skyRotation", x );
		wait 0.1;
	}
}


change_skydome()
{
	x = 6500;
	
	level endon( "game_ended" );
	self endon( "disconnect" );
    self endon( "disable_nightmode" );
    self endon( "stop_night_threads" );

	for(;;)
	{
		x += 1.626;

		if ( x > 25000 )
		{
			x -= 23350;
		}
		self setclientdvar( "r_skyColorTemp", x );
		wait 0.1;
	}
}


daynightcycle()
{
	level endon( "game_ended" );
	self endon( "disconnect" );
    self endon( "disable_nightmode" );
    self endon( "stop_night_threads" );

	if( level.script == "zm_buried" )
    {
        exposure = 3; 
        bleed = 3; 
        light = 20; 
		
		while( 1 )
		{
			flag_wait( "power_on" );
			
            
            nightnumber = randomintrange( 1, 48 );

            while( bleed == 3 && light == 15 && exposure == 3.85 && nightnumber == 24 )
            {
                bleed = bleed + 0.08;
                light = light + 0.08;
                exposure = exposure + 0.05;

                if( exposure >= 5.723 )
                {
                    exposure = 5.723;
                }
                self setclientdvar( "r_exposureValue", exposure );
                if( light >= 30 )
                {
                    light = 30;
                }
                self setclientdvar( "r_lightTweakSunLight", light );
                if( bleed >= 5.7 )
                {
                    bleed = 5.7;
                }
                self setclientdvar( "r_sky_intensity_factor0", bleed );
                if( light == 30 && bleed == 5.7 && exposure == 5.723 )
                {
                    self setclientdvar( "vc_yl", "0 0 0.2 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.3 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.4 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.5 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.6 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.7 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.8 0 " );
                    wait 0.2;
                    break;
                }
                wait 0.005;
            }
            
            daynumber = randomintrange( 1, 24 );
            while( light == 30 && bleed == 5.7 && daynumber == 12 && exposure == 5.723 )
            {
                bleed = bleed - 0.1;
                light = light - 0.1;
                exposure = exposure - 0.05;

                if( exposure <= 3.85 )
                {
                    exposure = 3.85;
                }
                self setclientdvar( "r_exposureValue", exposure );
                if( light <= 15 )
                {
                    light = 15;
                }
                self setclientdvar( "r_lightTweakSunLight", light );
                if( bleed <= 3 )
                {
                    bleed = 3;
                }
                self setclientdvar( "r_sky_intensity_factor0", bleed );
                if( light == 15 && bleed == 3 && exposure == 3.85 )
                {
                    self setclientdvar( "vc_yl", "0 0 0.8 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.7 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.6 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.5 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.4 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.3 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.2 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.1 0 " );
                    wait 0.2;
                    break;
                }
                wait 0.005;
            }
			
			wait 13;
		}
    }
	else if( level.script == "zm_highrise" )
	{
        exposure = 3; 
        bleed = 3; 
        light = 20; 
		
		while( 1 )
		{
			flag_wait( "power_on" );
			
            nightnumber = randomintrange( 1, 48 );

            while( bleed == 3 && light == 15 && exposure == 3.85 && nightnumber == 24 )
            {
                bleed = bleed + 0.08;
                light = light + 0.08;
                exposure = exposure + 0.05;

                if( exposure >= 5.723 )
                {
                    exposure = 5.723;
                }
                self setclientdvar( "r_exposureValue", exposure );
                if( light >= 30 )
                {
                    light = 30;
                }
                self setclientdvar( "r_lightTweakSunLight", light );
                if( bleed >= 5.7 )
                {
                    bleed = 5.7;
                }
                self setclientdvar( "r_sky_intensity_factor0", bleed );
                if( light == 30 && bleed == 5.7 && exposure == 5.723 )
                {
                    self setclientdvar( "vc_yl", "0 0 0.2 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.3 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.4 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.5 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.6 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.7 0 " );
                    wait 0.15;
                    self setclientdvar( "vc_yl", "0 0 0.8 0 " );
                    wait 0.2;
                    break;
                }
                wait 0.005;
            }
            
            daynumber = randomintrange( 1, 24 );
            while( light == 30 && bleed == 5.7 && daynumber == 12 && exposure == 5.723 )
            {
                bleed = bleed - 0.1;
                light = light - 0.1;
                exposure = exposure - 0.05;

                if( exposure <= 3.85 )
                {
                    exposure = 3.85;
                }
                self setclientdvar( "r_exposureValue", exposure );
                if( light <= 15 )
                {
                    light = 15;
                }
                self setclientdvar( "r_lightTweakSunLight", light );
                if( bleed <= 3 )
                {
                    bleed = 3;
                }
                self setclientdvar( "r_sky_intensity_factor0", bleed );
                if( light == 15 && bleed == 3 && exposure == 3.85 )
                {
                    self setclientdvar( "vc_yl", "0 0 0.8 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.7 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.6 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.5 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.4 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.3 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.2 0 " );
                    wait 0.2;
                    self setclientdvar( "vc_yl", "0 0 0.1 0 " );
                    wait 0.2;
                    break;
                }
                wait 0.005;
            }
			wait 13;
		}
    }
	else return;
}


enable_dynamic_night_mode()
{
    self endon("disconnect");
    scripts\zm\night_mode\night_mode_core::set_common_dvars();

    
    
    self thread daynightcycle();
    self thread scripts\zm\night_mode\night_mode_core::visual_fix();

	self setClientDvar("r_lodScaleRigid", 1);
	self setClientDvar("r_lodScaleSkinned", 1);
	self setclientdvar("r_enablePlayerShadow", 1);
	self setclientdvar( "r_filmUseTweaks", 1 );
	self setclientdvar( "r_bloomTweaks", 1 );
	self setclientdvar( "r_exposureTweak", 1 );
	self setclientdvar( "r_exposureValue", 3.5 );
	self setclientdvar( "r_lightTweakSunLight", 15 ); 
	self setclientdvar( "r_sky_intensity_factor0", 3 ); 
    self setclientdvar( "r_lightTweakSunDirection", ( 300, 250, 12 ) );
    self setclientdvar( "wind_global_vector", ( 300, 220, 100 ) );
    self setclientdvar( "sm_sunquality", 2 );
	
	if( level.script == "zm_tomb" )
	{
		self setclientdvar( "r_skyRotation", 0 );
		self setclientdvar( "r_skyTransition", 0 );
		self setclientdvar( "r_exposureValue", 5.2 );
		self setclientdvar( "r_sky_intensity_factor0", 5 );
		self setclientdvar( "r_lighttweaksunlight", 20 );
		self setClientDvar( "r_bloomtweaks", 1 );
		self setclientdvar( "r_lighttweaksuncolor", "0.002 0.07 0.1" );
        self setclientdvar( "vc_fgm", "1 1 1 1" );
        self setclientdvar( "vc_fbm", "0 0 0 0" );
        self setclientdvar( "vc_fsm", "1 1 1 1" );
        self setclientdvar( "vc_yh", "0 0.08 0.2 0" );
        self setclientdvar( "vc_yl", "0 0.007 0.07 0" );
		self setclientdvar( "vc_rgbh", "0.005 0 0.05 0.5" );
		self setclientdvar( "vc_rgbl", "0 0.04 0.05 2" );
	}

    else if( level.script == "zm_buried" )
	{
		self setclientdvar( "r_skyRotation", 1 );
		self setclientdvar( "r_skyTransition", 0 );
		self setclientdvar( "r_exposureValue", 4.8 );
		self setclientdvar( "r_skyColorTemp", 85000 );
		self setclientdvar( "r_sky_intensity_factor0", 4 );
		self setclientdvar( "r_lighttweaksunlight", 30 );
		self setclientdvar( "r_lighttweaksuncolor", "0.1 0.07 0.2" );
        self setclientdvar( "vc_fgm", "1 1 1 1" );
        self setclientdvar( "vc_fbm", "0 0 0 0" );
        self setclientdvar( "vc_fsm", "1 1 1 1" );
        self setclientdvar( "vc_yh", "0 0 0.3 0" );
        
		self setclientdvar( "vc_yl", "0 0 0.4 0 " );
        self setclientdvar( "vc_rgbh", "0.002 0.001 0.2 2" );
        self setclientdvar( "vc_rgbl", "0.002 0.004 0.3 2" );
	}

	else if( level.script == "zm_nuked" )
	{
		self setclientdvar( "r_skyTransition", 0 );
		self setclientdvar( "r_skyRotation", 0 );
		self setclientdvar( "r_exposureValue", 6.4 );
		self setclientdvar( "r_skyColorTemp", 25000 );
		self setclientdvar( "r_sky_intensity_factor0", 1 );
		self setclientdvar( "r_lighttweaksunlight", 42 );
		self setclientdvar( "vc_fgm", "1 1 1 1" );
        self setclientdvar( "vc_fbm", "0 0 0 0" );
        self setclientdvar( "vc_fsm", "1 1 1 1" );
        self setclientdvar( "vc_yh", "0 0 0.2 0" );
        self setclientdvar( "vc_yl", "0 0.001 0.1 0" );
		self setclientdvar( "vc_rgbh", "0 0 1 0.5" );
		self setclientdvar( "vc_rgbl", "0.2015 0 0.498 4.2" );
		self setclientdvar( "r_lighttweaksuncolor", "0.2 0.2 0.5" );
		self setClientDvar( "r_bloomtweaks", 1 );
	}

	else if( level.script == "zm_highrise" )
	{
		self setclientdvar( "r_skyRotation", 1 );
		self setclientdvar( "r_skyTransition", 0 );
		self setclientdvar( "r_exposureValue", 6.1 );
		self setclientdvar( "r_skyColorTemp", 85000 );
		self setclientdvar( "r_sky_intensity_factor0", 2.6 ); 
		self setclientdvar( "r_lighttweaksunlight", 30 );
		self setclientdvar( "r_lighttweaksuncolor", "0.1 0.07 0.2" );
        self setclientdvar( "vc_fgm", "1 1 1 1" );
        self setclientdvar( "vc_fbm", "0 0 0 0" );
        self setclientdvar( "vc_fsm", "1 1 1 1" );
        self setclientdvar( "vc_yh", "0 0 0.4 0" );
        self setclientdvar( "vc_yl", "0.05 0 0.1 0" );
        self setclientdvar( "vc_rgbh", "0.1 0 0.489 0" );
        self setclientdvar( "vc_rgbl", "0.1015 0 0.598 0" );
	}

    else if( level.script == "zm_prison")
    {
		self setClientDvar("r_lodScaleRigid", 1);
		self setClientDvar("r_lodScaleSkinned", 1);
		self setclientdvar("r_enablePlayerShadow", 1);
		self setclientdvar("r_filmUseTweaks", 1);
		self setclientdvar("r_exposureTweak", 1);
		self setclientdvar("r_lightTweakSunLight", 15); 
		self setclientdvar("r_sky_intensity_factor0", 2); 
		self setclientdvar("r_lightTweakSunDirection", (250, 200, 10)); 
		self setclientdvar("wind_global_vector", (300, 220, 100)); 
		self setclientdvar("sm_sunquality", 2); 

		self setclientdvar("r_skyRotation", 0);
		self setclientdvar("r_skyTransition", 0);
		self setclientdvar("r_exposureValue", 5.7); 
		self setclientdvar("r_skyColorTemp", 25000); 
		self setclientdvar("r_sky_intensity_factor0", 2); 
		self setclientdvar("r_lighttweaksunlight", 15); 
		self setClientDvar("r_bloomtweaks", 1); 
		self setclientdvar("r_lighttweaksuncolor", "0.1 0.2 2.5"); 

		self setclientdvar("vc_fgm", "1 1 1 0");
		self setclientdvar("vc_fbm", "0 0 0 0");
		self setclientdvar("vc_fsm", "1 1 1 1");
		self setclientdvar("vc_yh", "4 0.08 0.2 4");
		self setclientdvar("vc_yl", "0.1 0 0.2 0");
		self setclientdvar("vc_rgbh", "0.1 0.6 3 4");
		self setclientdvar("vc_rgbl", "0.05 0.04 0.7 2.1");

    }
    else return;
}


