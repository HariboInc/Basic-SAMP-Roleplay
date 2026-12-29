/* This GameMode is made by Spydah / Haribo Inc
				You may:
				        Edit the script
				        Use the script
				You may not:
				            Delete the credits
				            Claim this script as yours

			Spydah(TM) is a trademark of Spydah / Haribo Inc.
			Keep the name and the credits in every copy of this gamemode.
*/

// Two builds from this one file: compile rrp.pwn for SA-MP 0.3.7, or rrp_openmp.pwn for open.mp.
#if defined SPYDAH_OPENMP
	#include <open.mp>
#else
	#include <a_samp>
	// The SA-MP include declares its text parameters without const (warning 239 on every literal).
	#pragma warning disable 239

	// open.mp names and tags the code below uses, for the older include.
	#define WEAPON:
	#define PLAYER_STATE:
	#define WEAPON_FIST             0
	#define TEXT_DRAW_FONT_1        1
	#define TextDrawColour          TextDrawColor
	#define TextDrawBackgroundColour TextDrawBackgroundColor
#endif
#include <sii>
#include <zcmd>
#include <sscanf2>
#include <streamer>
#include <foreach>
// defines

#define SPYDAH_TRADEMARK    "Spydah(TM)"
#define SERVER_MOTD         "Welcome to Basic Roleplay! Have fun."
#define MAX_GANGS              7

// Dialog Defines

#define DIALOG_REGISTER     1
#define DIALOG_LOGIN        2
#define DIALOG_GENDER       3
#define DIALOG_AGE          4
#define DIALOG_HELP         5
#define DIALOG_MSG       8888
#define DIALOG_BUGS         6
#define DIALOG_UPDATES      7

// Money and hospital
#define SALARY_CIVILIAN 500
#define SALARY_FACTION  1000
#define PAY_MINUTES     60
#define DMV_FEE         100
#define HOSPITAL_BILL   500
#define HOSPITAL_TIME   30
#define HOSPITAL_X      -1514.6587
#define HOSPITAL_Y      2520.3618
#define HOSPITAL_Z      55.8500

// Color Defines

#define GREY            0xCECECEFF
#define WHITE           0xFFFFFFFF
#define RED             0xAA3333AA
#define GOLD            0xFFD700FF
#define ACTION_COLOR 	0xC2A2DAAA
#define GREEN           0x33AA33AA
#define ORANGE          0xFF9900AA
#define GUARDS_RADIO	0x0000BBAA
#define DOCTORS_RADIO   0xFFC0CBAA
#define COLOR_DMV       0x33CCFFFF

// new's

// Others

forward NewPlayerData(playerid);
forward SavePlayerData(playerid);
forward LoadPlayerData(playerid);
forward ShowStatsForPlayer(playerid,targetid);
forward ServerSettings();
forward SendNearByMessage(playerid, color, const str[], Float:radius);
forward LoadObjects();
forward SendFactionMessage(playerid, color, const str[]);
forward SendGangMessage(playerid, color, const str[]);
forward LoadGangs();
forward PayTimer();
forward LeaveHospital(playerid);

// Player Stats

enum PlayerInfo
{
	 Password[128],
	 Logged,
	 Gender,
	 Age,
	 Money,
	 Bank,
	 PayMinutes,
	 LastSkin,
	 AdminLevel,
	 Banned,
	 TimesKicked,
	 TimesBanned,
	 LastIP[21],
	 WrongPw,
	 FullyRegistered,
	 Spawned,
	 FactionID,
	 FactionRank,
	 BeingInvitedToFaction,
	 CopDuty,
	 InHospital,
	 Tased,
	 Cuffed,
	 Dead,
	 BeingDragged,
	 GangID,
	 GangRank,
	 BeingInvitedToGang,
	 CarLic,
	 Float: Health,
	 Float: Armour,
	 Float: LastX,
	 Float: LastY,
	 Float: LastZ,
	 Float: LastA,
}
new PlayerStat[MAX_PLAYERS][PlayerInfo];

new Text:AreaMotd;
new bool:RestoreVitals[MAX_PLAYERS]; // saved health and armour, set at the first spawn

new LastCar[MAX_PLAYERS];
new HospitalTimer[MAX_PLAYERS];
new VehicleLock[MAX_VEHICLES]; // player ID + 1 of who locked it, 0 = open

new SDCar[20];
new EMSCar[20];
new GOVCar[10];
// DMV
new DMVCar[5];
new LicenseTest[MAX_PLAYERS];
new CP[MAX_PLAYERS]; // next point of the driving test, counted from 1; 0 = no test

// Driving test, around Fort Carson and back
new const Float:DrivingRoute[][3] =
{
	{-1260.7194, 2694.6663, 49.8266},
	{-1317.6917, 2660.4553, 49.9034},
	{-1374.3701, 2610.0176, 53.8429},
	{-1413.9224, 2603.1677, 55.4211},
	{-1439.6835, 2673.0615, 55.4306},
	{-1483.0125, 2673.7649, 55.4350},
	{-1532.4152, 2673.7100, 55.4324},
	{-1548.4847, 2612.7024, 55.4332},
	{-1527.3284, 2548.5583, 55.4337},
	{-1493.8063, 2586.9353, 55.4354},
	{-1438.9851, 2598.8762, 55.4351},
	{-1391.0577, 2599.1448, 55.2371},
	{-1422.2595, 2510.6897, 61.6368},
	{-1408.8035, 2293.3911, 54.7593},
	{-1345.4774, 2115.6318, 48.5341},
	{-1326.6051, 1981.4150, 50.9583},
	{-1183.9515, 1807.6354, 40.4953},
	{-1045.7943, 1843.8173, 55.6865},
	{-893.6824, 1790.1135, 59.8250},
	{-870.5801, 1929.3770, 59.8574},
	{-497.8629, 1985.6002, 59.9409},
	{-401.4277, 2077.2068, 61.4113},
	{-459.3476, 1979.6223, 79.9793},
	{-470.2452, 1784.1230, 74.0922},
	{-430.1774, 1871.5712, 62.1439},
	{-404.9424, 1744.2050, 41.7759},
	{-377.3472, 1293.5734, 24.5122},
	{-110.0201, 1251.7935, 15.9808},
	{173.5700, 1143.9146, 13.9842},
	{255.5711, 1214.2163, 15.3655},
	{376.8543, 1492.8822, 8.9911},
	{505.5781, 1659.4467, 13.1762},
	{584.1212, 1819.5228, 13.6795},
	{608.7386, 2048.9285, 36.2321},
	{509.9402, 2357.4634, 29.8565},
	{273.9745, 2288.2498, 24.7684},
	{-13.2794, 2302.7749, 24.5106},
	{-521.4971, 2428.2092, 58.3551},
	{-730.0899, 2615.9016, 67.4429},
	{-696.9487, 2684.7356, 56.3441},
	{-761.1194, 2696.5459, 47.9677},
	{-775.5515, 2720.2551, 45.0647},
	{-1049.2953, 2709.6973, 45.6144},
	{-1270.4656, 2671.1289, 48.4106},
	{-1267.1816, 2697.7236, 49.8040}
};

enum GangInfo
{
    GangFile[60],
    GangName[60],
    Leader[60],
    Members,
	Rank1[128],
	Rank2[128],
	Rank3[128],
	Rank4[128],
	Rank5[128],
	Rank6[128],
	MOTD[128],
	Color,
}
new GangStat[MAX_GANGS][GangInfo];


main()
{
	print("----------------------------------");
	print(" Basic Roleplay by " SPYDAH_TRADEMARK);
	print("----------------------------------");
}

public OnGameModeInit()
{
	SetGameModeText("B:RP v1.1 by Spydah");
	EnableStuntBonusForAll(false);
	DisableInteriorEnterExits();
	ShowPlayerMarkers(PLAYER_MARKERS_MODE_OFF);
	AllowInteriorWeapons(true);
	
	//textdraws
	AreaMotd = TextDrawCreate(170.000000, 330.000000, "Basic Roleplay V1.1 by " SPYDAH_TRADEMARK);
	TextDrawBackgroundColour(AreaMotd, 255);
	TextDrawFont(AreaMotd, TEXT_DRAW_FONT_1);
	TextDrawLetterSize(AreaMotd, 0.500000, 2.000000);
	TextDrawColour(AreaMotd, -1);
	TextDrawSetOutline(AreaMotd, 0);
	TextDrawSetProportional(AreaMotd, true);
	TextDrawSetShadow(AreaMotd, 2);
	
	LoadObjects();
	LoadGangs();
	LoadStaticVehicles();
	ManualVehicleEngineAndLights(); // engines are started with /engine
	SetTimer("PayTimer", 60000, true);
	return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
	SetPlayerCameraPos(playerid, -1499.7142, 2769.0830, 97.1839);
	SetPlayerCameraLookAt(playerid, -1499.5210, 2768.0774, 96.8166);
	return EnterWorld(playerid);
}

public OnPlayerConnect(playerid)
{
	ResetPlayer(playerid);

	// El Quabrados Additions.
    RemoveBuildingForPlayer(playerid, 3297, -1493.8359, 2688.9922, 56.6484, 0.25);
	RemoveBuildingForPlayer(playerid, 3299, -1518.0313, 2698.5938, 55.2109, 0.25);
	RemoveBuildingForPlayer(playerid, 3300, -1534.4453, 2689.2734, 56.6484, 0.25);
	RemoveBuildingForPlayer(playerid, 11600, -1520.9766, 2620.0938, 57.4453, 0.25);
	RemoveBuildingForPlayer(playerid, 3341, -1482.3672, 2704.8047, 54.8047, 0.25);
	RemoveBuildingForPlayer(playerid, 3341, -1446.4531, 2639.3516, 54.8047, 0.25);
	RemoveBuildingForPlayer(playerid, 3339, -1510.3516, 2646.6563, 54.7266, 0.25);
	RemoveBuildingForPlayer(playerid, 3342, -1447.2344, 2653.3047, 54.8203, 0.25);
	RemoveBuildingForPlayer(playerid, 11673, -1461.1563, 2627.6797, 62.3516, 0.25);
	RemoveBuildingForPlayer(playerid, 1522, -1509.6563, 2611.1172, 54.8750, 0.25);
	RemoveBuildingForPlayer(playerid, 11449, -1520.9766, 2620.0938, 57.4453, 0.25);
	RemoveBuildingForPlayer(playerid, 669, -1515.2578, 2635.2188, 55.2422, 0.25);
	RemoveBuildingForPlayer(playerid, 3169, -1510.3516, 2646.6563, 54.7266, 0.25);
	RemoveBuildingForPlayer(playerid, 956, -1455.1172, 2591.6641, 55.2344, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1479.6953, 2611.3984, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1483.6484, 2611.3984, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 11479, -1460.9141, 2613.7813, 54.9688, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2613.5938, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2617.6250, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2621.6250, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 11543, -1461.1563, 2627.6797, 62.3516, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2625.6094, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2629.4688, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2633.3281, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 672, -1454.2734, 2640.1406, 55.8281, 0.25);
	RemoveBuildingForPlayer(playerid, 11461, -1466.0313, 2637.5938, 54.3906, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2637.1797, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 3278, -1485.7188, 2641.0391, 59.6172, 0.25);
	RemoveBuildingForPlayer(playerid, 669, -1457.8672, 2648.9922, 55.2422, 0.25);
	RemoveBuildingForPlayer(playerid, 11544, -1483.2813, 2642.3828, 56.6953, 0.25);
	RemoveBuildingForPlayer(playerid, 3170, -1446.4531, 2639.3516, 54.8047, 0.25);
	RemoveBuildingForPlayer(playerid, 3283, -1518.0313, 2698.5938, 55.2109, 0.25);
	RemoveBuildingForPlayer(playerid, 3285, -1534.4453, 2689.2734, 56.6484, 0.25);
	RemoveBuildingForPlayer(playerid, 669, -1504.0859, 2704.5859, 55.2422, 0.25);
	RemoveBuildingForPlayer(playerid, 3173, -1447.2344, 2653.3047, 54.8203, 0.25);
	RemoveBuildingForPlayer(playerid, 3242, -1493.8359, 2688.9922, 56.6484, 0.25);
	RemoveBuildingForPlayer(playerid, 3170, -1482.3672, 2704.8047, 54.8047, 0.25);
	RemoveBuildingForPlayer(playerid, 16004, -843.8359, 2746.0078, 47.7109, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -864.7656, 2747.5547, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -878.2344, 2746.2656, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -815.8672, 2751.4141, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -827.1328, 2750.7422, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -865.9219, 2763.5469, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -878.8594, 2762.5156, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -828.8672, 2766.4609, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -817.5625, 2767.2656, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -840.3516, 2763.8359, 45.1406, 0.25);
	RemoveBuildingForPlayer(playerid, 3243, -850.4375, 2763.0313, 45.1406, 0.25);
	//end
	TextDrawShowForPlayer(playerid,AreaMotd);
	if(!IsPlayerNPC(playerid))
    	{

        if(!IsValidName(playerid))
        {
		    SendClientMessage(playerid, GREY, "You have been kicked for having a Non-RP name.");
		    
		    Kick(playerid);
	    }
        else if(fexist(Accounts(playerid)))
        {
            GetPlayerIp(playerid, PlayerStat[playerid][LastIP], 21);

      		

            ClearChatForPlayer(playerid);

            SendClientMessage(playerid, GREEN, "--------------------------------------------------------------------------------");
            SendClientMessage(playerid, WHITE, "                Welcome back to Basic Roleplay                      ");
            SendClientMessage(playerid, WHITE, "            Type the account's password below to login.                  ");
            SendClientMessage(playerid, WHITE, "          Don't forget to visit our website tobechanged.com                 ");
            SendClientMessage(playerid, GREEN, "--------------------------------------------------------------------------------");

            ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,"Login","Welcome to Basic Roleplay.\nInput your password below to login.","Login","Quit");
        }
        else
        {
            GetPlayerIp(playerid, PlayerStat[playerid][LastIP], 21);

            ClearChatForPlayer(playerid);

            SendClientMessage(playerid, GREEN, "--------------------------------------------------------------------------------");
            SendClientMessage(playerid, WHITE, "                 Welcome to Basic Roleplay                           ");
            SendClientMessage(playerid, WHITE, "           Type a password below to register a new account.               ");
            SendClientMessage(playerid, WHITE, "          Don't forget to visit our website tobechanged.com                  ");
            SendClientMessage(playerid, GREEN, "--------------------------------------------------------------------------------");

		    ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_INPUT,"Registering","Welcome to Basic Roleplay.\nInput your password below to register a new account.","Register","Quit");
		}
        SetPlayerColor(playerid, GREY);
    }
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
	SavePlayerData(playerid);
	if(HospitalTimer[playerid])
	{
		KillTimer(HospitalTimer[playerid]);
		HospitalTimer[playerid] = 0;
	}
	for(new v = 1; v < MAX_VEHICLES; v++)
	{
		if(VehicleLock[v] == playerid + 1) SetVehicleLock(v, 0);
	}
	static const reasons[][] = {"Timeout", "Leaving", "Kicked/Banned"};
	if(0 <= reason < sizeof(reasons))
	{
		new str[128];
		format(str, sizeof(str), "%s has left the server (%s).", GetOOCName(playerid), reasons[reason]);
		SendNearByMessage(playerid, WHITE, str, 4.0);
	}
	return 1;
}

public OnPlayerSpawn(playerid)
{
	SetPlayerColor(playerid, WHITE);
 	TogglePlayerControllable(playerid, false);
 	TextDrawHideForPlayer(playerid,AreaMotd);
	if(RestoreVitals[playerid])
	{
		RestoreVitals[playerid] = false;
		if(PlayerStat[playerid][Health] >= 1.0) SetPlayerHealth(playerid, PlayerStat[playerid][Health]);
		SetPlayerArmour(playerid, PlayerStat[playerid][Armour]);
	}
	if(PlayerStat[playerid][Dead]) SendToHospital(playerid);
	else if(!PlayerStat[playerid][InHospital]) SetTimerEx("FreezeTimer", 1500, false, "i", playerid);
	return 1;
}

forward FreezeTimer(playerid);
public FreezeTimer(playerid)
{
	TogglePlayerControllable(playerid, true);
	return 1;
}
public OnPlayerDeath(playerid, killerid, WEAPON:reason)
{
	if(PlayerStat[playerid][Spawned]) PlayerStat[playerid][Dead] = 1;

	return 1;
}

public OnVehicleSpawn(vehicleid)
{
	VehicleLock[vehicleid] = 0;

	return 1;
}

public SendNearByMessage(playerid, color, const str[], Float:radius)
{
	if(!PlayerStat[playerid][Spawned]) return 1;
	new Float:x, Float:y, Float:z;
	GetPlayerPos(playerid, x, y, z);
	new world = GetPlayerVirtualWorld(playerid), interior = GetPlayerInterior(playerid);
	foreach(new i : Player)
	{
		if(IsPlayerInRangeOfPoint(i, radius, x, y, z) && GetPlayerVirtualWorld(i) == world && GetPlayerInterior(i) == interior)
			SendClientMessage(i, color, str);
	}
	return 1;
}

// zcmd calls this before every command; returning 0 blocks it.
public OnPlayerCommandReceived(playerid, cmdtext[])
{
	if(PlayerStat[playerid][Logged] == 0)
	{
		SendClientMessage(playerid, GREY, "You must be logged in.");
		return 0;
	}
	if(PlayerStat[playerid][FullyRegistered] == 0)
	{
		SendClientMessage(playerid, GREY, "You must enter your character information before using commands.");
		return 0;
	}
	if(PlayerStat[playerid][Spawned] == 0)
	{
		SendClientMessage(playerid, GREY, "You must be spawned.");
		return 0;
	}
	return 1;
}

COMMAND:stats(playerid, params[])
{
	ShowStatsForPlayer(playerid, playerid);
	return 1;
}

COMMAND:me(playerid, params[])
{
	new message[128], str[128];
    if(sscanf(params,"s[128]", message))return SendClientMessage(playerid, GREY, "USAGE: /me [action]");
	format(str, sizeof(str), "* %s %s", GetICName(playerid), message);
    SendNearByMessage(playerid, ACTION_COLOR, str, 10);
    ICLog(str);
    return 1;
}

COMMAND:do(playerid, params[])
{
	new message[128], str[128];
    if(sscanf(params,"s[128]", message))return SendClientMessage(playerid, GREY, "USAGE: /do [action]");
	format(str, sizeof(str), "* %s ((%s))",message, GetICName(playerid));
    SendNearByMessage(playerid, ACTION_COLOR, str, 5);
    ICLog(str);
    return 1;
}

COMMAND:b(playerid, params[])
{
	new message[128], str[128];
    if(sscanf(params,"s[128]", message))return SendClientMessage(playerid, GREY, "USAGE: /b [message]");
	format(str, sizeof(str), "(( %s: %s ))", GetOOCName(playerid), message);
    SendNearByMessage(playerid, GREY, str, 4);
    OOCLog(str);
    return 1;
}

CMD:low(playerid, params[]) return cmd_l(playerid, params);

COMMAND:l(playerid, params[])
{
    if(PlayerStat[playerid][Dead] == 1 || PlayerStat[playerid][InHospital] == 1) return SendClientMessage(playerid, GREY, "You are unconscious.");
	new message[128], str[128];
    if(sscanf(params,"s[128]", message))return SendClientMessage(playerid, GREY, "USAGE: /l{ow} [message]");
    if(strlen(message) < 1) return SendClientMessage(playerid, GREY, "Message is too short.");
    if(strlen(message) > 100) return SendClientMessage(playerid, GREY, "Message is too long.");
	format(str, sizeof(str), "[LOW]%s says: %s", GetICName(playerid),  message);
    SendNearByMessage(playerid, GREY, str, 3);
    ICLog(str);
    return 1;
}

COMMAND:s(playerid, params[])
{
    if(PlayerStat[playerid][Dead] == 1 || PlayerStat[playerid][InHospital] == 1) return SendClientMessage(playerid, GREY, "You are unconscious.");
	new message[128], str[128];
    if(sscanf(params,"s[128]", message))return SendClientMessage(playerid, GREY, "USAGE: /s{hout} [message]");
    if(strlen(message) < 1) return SendClientMessage(playerid, GREY, "Message is too short.");
    if(strlen(message) > 100) return SendClientMessage(playerid, GREY, "Message is too long.");
	format(str, sizeof(str), "%s shouts: %s!", GetICName(playerid), message);
    SendNearByMessage(playerid, WHITE, str, 7);
    ICLog(str);
    return 1;
}

CMD:shout(playerid, params[]) return cmd_s(playerid, params);

COMMAND:w(playerid, params[])
{
    if(PlayerStat[playerid][Dead] == 1 || PlayerStat[playerid][InHospital] == 1) return SendClientMessage(playerid, GREY, "You are unconscious.");
	new targetid, message[128], str[128];
    if(sscanf(params,"us[128]", targetid, message))return SendClientMessage(playerid, GREY, "USAGE: /w{hisper} [playerid] [message]");
    if(targetid == playerid) return SendClientMessage(playerid, GREY, "You can't send a whisper to yourself.");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
    if(!IsPlayerInRangeOfPlayer(3.0, playerid, targetid)) return SendClientMessage(playerid, GREY, "Target ID is too far away.");
    if(strlen(message) < 1) return SendClientMessage(playerid, GREY, "Message is too short.");
    if(strlen(message) > 100) return SendClientMessage(playerid, GREY, "Message is too long.");
	format(str, sizeof(str), "%s whispers to you: %s", GetICName(playerid), message);
    SendClientMessage(targetid, WHITE, str);
    format(str, sizeof(str), "You whispered to %s: %s", GetICName(targetid), message);
    SendClientMessage(playerid, WHITE, str);
    format(str, sizeof(str), "* %s whispers something to %s.",GetICName(playerid), GetICName(targetid));
    SendNearByMessage(playerid, ACTION_COLOR, str, 5);
    return 1;
}

CMD:whisper(playerid, params[]) return cmd_w(playerid, params);

COMMAND:ahelp(playerid, params[])
{
	new level = PlayerStat[playerid][AdminLevel];
	if(level < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	SendClientMessage(playerid, RED, "==== Administrator Commands ====");
	SendClientMessage(playerid, WHITE, "1: /a /kick /ban /goto /get /setvirtualworld /slap");
	if(level >= 2) SendClientMessage(playerid, WHITE, "2: /freeze /unfreeze /announce");
	if(level >= 3) SendClientMessage(playerid, WHITE, "3: /gotopos /unban");
	if(level >= 4) SendClientMessage(playerid, WHITE, "4: /makegangleader /makeleader /resetgang");
	if(level >= 5) SendClientMessage(playerid, WHITE, "5: /makeadmin /set /kickall /gmx");
	return 1;
}
CMD:credits(playerid, params[])
{
	SendClientMessage(playerid, GOLD, "Basic Roleplay by " SPYDAH_TRADEMARK " / Haribo Inc.");
	SendClientMessage(playerid, WHITE, "El Quebrados mapping additions are part of this gamemode.");
	return 1;
}

COMMAND:help(playerid, params[])
{
    ShowPlayerDialog(playerid, DIALOG_HELP, DIALOG_STYLE_LIST, "Help menu", "General Commands\nBugs\nUpdates", "Select", "Quit");
    return 1;
}

COMMAND:admins(playerid, params[])
{
	new str[128];
	SendClientMessage(playerid, WHITE, "-------------------------");
	SendClientMessage(playerid, RED, "Online Basic Roleplay Staff Team:");
	for(new i = 0; i < MAX_PLAYERS; i++)
    {
		if(IsPlayerConnected(i) && PlayerStat[i][AdminLevel] >= 1)
		{
            format(str, sizeof(str), "%s %s.", GetAdminRank(i), GetOOCName(i));
            SendClientMessage(playerid, RED, str);
        }
	}
    SendClientMessage(playerid, WHITE, "-------------------------");
    return 1;
}

// Money

CMD:pay(playerid, params[])
{
	new targetid, amount, str[128];
	if(IsDown(playerid)) return SendClientMessage(playerid, GREY, "You are unconscious.");
	if(sscanf(params, "ud", targetid, amount)) return SendClientMessage(playerid, GREY, "USAGE: /pay [playerid] [amount]");
	if(!IsPlayerConnected(targetid) || !PlayerStat[targetid][Spawned]) return SendClientMessage(playerid, GREY, "Target ID not found.");
	if(targetid == playerid) return SendClientMessage(playerid, GREY, "You can't pay yourself.");
	if(!IsPlayerInRangeOfPlayer(3.0, playerid, targetid)) return SendClientMessage(playerid, GREY, "Target ID is too far away.");
	if(amount < 1 || amount > PlayerStat[playerid][Money]) return SendClientMessage(playerid, GREY, "You don't have that much cash.");
	GiveMoney(playerid, -amount);
	GiveMoney(targetid, amount);
	format(str, sizeof(str), "You paid $%d to %s.", amount, GetICName(targetid));
	SendClientMessage(playerid, GREEN, str);
	format(str, sizeof(str), "%s paid you $%d.", GetICName(playerid), amount);
	SendClientMessage(targetid, GREEN, str);
	return 1;
}

CMD:bank(playerid, params[]) return ShowBank(playerid);

stock ShowBank(playerid)
{
	new str[128];
	format(str, sizeof(str), "Bank: $%d | Cash: $%d | /deposit and /withdraw [amount]", PlayerStat[playerid][Bank], PlayerStat[playerid][Money]);
	SendClientMessage(playerid, GREEN, str);
	return 1;
}

CMD:deposit(playerid, params[])
{
	new amount;
	if(IsDown(playerid)) return SendClientMessage(playerid, GREY, "You are unconscious.");
	if(sscanf(params, "d", amount)) return SendClientMessage(playerid, GREY, "USAGE: /deposit [amount]");
	if(amount < 1 || amount > PlayerStat[playerid][Money]) return SendClientMessage(playerid, GREY, "You don't have that much cash.");
	GiveMoney(playerid, -amount);
	PlayerStat[playerid][Bank] += amount;
	return ShowBank(playerid);
}

CMD:withdraw(playerid, params[])
{
	new amount;
	if(IsDown(playerid)) return SendClientMessage(playerid, GREY, "You are unconscious.");
	if(sscanf(params, "d", amount)) return SendClientMessage(playerid, GREY, "USAGE: /withdraw [amount]");
	if(amount < 1 || amount > PlayerStat[playerid][Bank]) return SendClientMessage(playerid, GREY, "You don't have that much in the bank.");
	PlayerStat[playerid][Bank] -= amount;
	GiveMoney(playerid, amount);
	return ShowBank(playerid);
}

// Faction and gang: rank 5 and 6 lead

CMD:invite(playerid, params[])
{
	new targetid, str[128];
	if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, GREY, "USAGE: /invite [playerid]");
	if(!IsPlayerConnected(targetid) || !PlayerStat[targetid][Spawned] || targetid == playerid) return SendClientMessage(playerid, GREY, "Target ID not found.");
	if(PlayerStat[targetid][FactionID] || PlayerStat[targetid][GangID]) return SendClientMessage(playerid, GREY, "That player is already in a faction or gang.");
	if(PlayerStat[playerid][FactionID] && PlayerStat[playerid][FactionRank] >= 5)
	{
		PlayerStat[targetid][BeingInvitedToFaction] = PlayerStat[playerid][FactionID];
		format(str, sizeof(str), "%s invited you to the %s. Type /accept faction.", GetOOCName(playerid), GetFactionName(playerid));
	}
	else if(PlayerStat[playerid][GangID] && PlayerStat[playerid][GangRank] >= 5)
	{
		PlayerStat[targetid][BeingInvitedToGang] = PlayerStat[playerid][GangID];
		format(str, sizeof(str), "%s invited you to a gang. Type /accept gang.", GetOOCName(playerid));
	}
	else return SendClientMessage(playerid, GREY, "You need rank 5 or 6 in a faction or gang.");
	SendClientMessage(targetid, GOLD, str);
	SendClientMessage(playerid, GOLD, "Invitation sent.");
	return 1;
}

CMD:uninvite(playerid, params[])
{
	new targetid;
	if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, GREY, "USAGE: /uninvite [playerid]");
	if(!IsPlayerConnected(targetid) || targetid == playerid) return SendClientMessage(playerid, GREY, "Target ID not found.");
	new faction = PlayerStat[playerid][FactionID], gang = PlayerStat[playerid][GangID];
	if(faction && PlayerStat[targetid][FactionID] == faction && PlayerStat[playerid][FactionRank] >= 5 && PlayerStat[targetid][FactionRank] < PlayerStat[playerid][FactionRank])
	{
		PlayerStat[targetid][FactionID] = 0;
		PlayerStat[targetid][FactionRank] = 0;
	}
	else if(gang && PlayerStat[targetid][GangID] == gang && PlayerStat[playerid][GangRank] >= 5 && PlayerStat[targetid][GangRank] < PlayerStat[playerid][GangRank])
	{
		PlayerStat[targetid][GangID] = 0;
		PlayerStat[targetid][GangRank] = 0;
		if(GangStat[gang][Members] > 0) GangStat[gang][Members]--;
		SaveGang(gang);
	}
	else return SendClientMessage(playerid, GREY, "You can't remove that player.");
	SendClientMessage(targetid, RED, "You have been removed from your faction or gang.");
	SendClientMessage(playerid, GOLD, "Player removed.");
	return 1;
}

CMD:rank(playerid, params[])
{
	new targetid, rank, str[128];
	if(sscanf(params, "ud", targetid, rank)) return SendClientMessage(playerid, GREY, "USAGE: /rank [playerid] [1-5]");
	if(!IsPlayerConnected(targetid) || targetid == playerid) return SendClientMessage(playerid, GREY, "Target ID not found.");
	if(rank < 1) return SendClientMessage(playerid, GREY, "Invalid rank.");
	new faction = PlayerStat[playerid][FactionID], gang = PlayerStat[playerid][GangID];
	if(faction && PlayerStat[targetid][FactionID] == faction && PlayerStat[playerid][FactionRank] >= 5 && PlayerStat[targetid][FactionRank] < PlayerStat[playerid][FactionRank] && rank < PlayerStat[playerid][FactionRank])
		PlayerStat[targetid][FactionRank] = rank;
	else if(gang && PlayerStat[targetid][GangID] == gang && PlayerStat[playerid][GangRank] >= 5 && PlayerStat[targetid][GangRank] < PlayerStat[playerid][GangRank] && rank < PlayerStat[playerid][GangRank])
		PlayerStat[targetid][GangRank] = rank;
	else return SendClientMessage(playerid, GREY, "You can't give that player this rank.");
	format(str, sizeof(str), "%s gave you rank %d.", GetOOCName(playerid), rank);
	SendClientMessage(targetid, GOLD, str);
	SendClientMessage(playerid, GOLD, "Rank changed.");
	return 1;
}

CMD:f(playerid, params[])
{
	new str[144];
	if(!PlayerStat[playerid][FactionID]) return SendClientMessage(playerid, GREY, "You are not in a faction.");
	if(isnull(params)) return SendClientMessage(playerid, GREY, "USAGE: /f [message]");
	format(str, sizeof(str), "** %s %s: %s", GetFactionRank(playerid), GetICName(playerid), params);
	SendFactionMessage(playerid, PlayerStat[playerid][FactionID] == 1 ? COLOR_DMV : DOCTORS_RADIO, str);
	return 1;
}

CMD:g(playerid, params[])
{
	new str[144];
	if(!PlayerStat[playerid][GangID]) return SendClientMessage(playerid, GREY, "You are not in a gang.");
	if(isnull(params)) return SendClientMessage(playerid, GREY, "USAGE: /g [message]");
	format(str, sizeof(str), "** (%d) %s: %s", PlayerStat[playerid][GangRank], GetICName(playerid), params);
	SendGangMessage(playerid, ORANGE, str);
	return 1;
}

// Vehicles

CMD:engine(playerid, params[])
{
	new vehicleid = GetPlayerVehicleID(playerid);
	if(IsDown(playerid) || GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return SendClientMessage(playerid, GREY, "You are not driving a vehicle.");
	new bool:engine, bool:lights, bool:alarm, bool:doors, bool:bonnet, bool:boot, bool:objective, str[64];
	GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
	SetEngine(vehicleid, engine != true);
	format(str, sizeof(str), "* %s %s the engine.", GetICName(playerid), engine == true ? ("stops") : ("starts"));
	SendNearByMessage(playerid, ACTION_COLOR, str, 10);
	return 1;
}

CMD:lock(playerid, params[])
{
	new vehicleid = IsPlayerInAnyVehicle(playerid) ? GetPlayerVehicleID(playerid) : LastCar[playerid];
	new Float:x, Float:y, Float:z;
	if(IsDown(playerid) || !vehicleid || !GetVehiclePos(vehicleid, x, y, z) || !IsPlayerInRangeOfPoint(playerid, 5.0, x, y, z))
		return SendClientMessage(playerid, GREY, "You are not near the vehicle you drove last.");
	if(IsDMVCar(vehicleid)) return SendClientMessage(playerid, GREY, "You can't lock a driving school car.");
	if(VehicleLock[vehicleid] && VehicleLock[vehicleid] != playerid + 1) return SendClientMessage(playerid, GREY, "You don't have the key.");
	new lock = VehicleLock[vehicleid] ? 0 : 1;
	SetVehicleLock(vehicleid, lock ? playerid + 1 : 0);
	SendClientMessage(playerid, GOLD, lock ? ("Vehicle locked.") : ("Vehicle unlocked."));
	return 1;
}

// DMV Commands

CMD:getlic(playerid, params[])
{
	new str[96];
	if(IsDown(playerid)) return SendClientMessage(playerid, GREY, "You are unconscious.");
	if(PlayerStat[playerid][CarLic]) return SendClientMessage(playerid, GREY, "You already have a drivers license.");
	if(LicenseTest[playerid]) return SendClientMessage(playerid, GREY, "You have already started the drivers license test.");
	if(PlayerStat[playerid][Money] < DMV_FEE)
	{
		format(str, sizeof(str), "You don't have enough money on you. ($%d)", DMV_FEE);
		return SendClientMessage(playerid, GREY, str);
	}
	GiveMoney(playerid, -DMV_FEE);
	LicenseTest[playerid] = 1;
	SendClientMessage(playerid, COLOR_DMV, "* Drivers Center: Get into a car outside to begin the test.");
	return 1;
}
// Admin Commands.
COMMAND:kickall(playerid, params[])
{
	new str[128];
	if(PlayerStat[playerid][AdminLevel] < 5) return SendClientMessage(playerid, GREY, "You can't use this command.");
	
	format(str, sizeof(str), "Admin %s has kicked everyone.", GetOOCName(playerid));
	SendClientMessageToAll(RED, str);
	AdminActionLog(str);
	KickAll();
    return 1;
}

COMMAND:setvirtualworld(playerid, params[])
{
	new targetid, virtualworld, str[128];
	if(PlayerStat[playerid][AdminLevel] < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params,"ud", targetid , virtualworld))return SendClientMessage(playerid, GREY, "USAGE: /setvirtualworld [playerid] [virtualworld]");
	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
	SetPlayerVirtualWorld(targetid, virtualworld);
	format(str, sizeof(str), "Your virtual world has been set to ~r~ %d ~w~ by an admin", virtualworld);
	GameTextForPlayer(targetid, str, 3000, 4);
	format(str, sizeof(str), "Admin %s has set %s's virtual world to %d", GetOOCName(playerid), GetOOCName(targetid),virtualworld);
	AdminActionLog(str);
    return 1;
}

COMMAND:get(playerid, params[])
{
	new targetid;
	if(PlayerStat[playerid][AdminLevel] < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params,"u", targetid))return SendClientMessage(playerid, GREY, "USAGE: /get [playerid]");
	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
	if(playerid == targetid) return SendClientMessage(playerid, GREY, "You can't get yourself.");
	new Float: PosX, Float: PosY, Float: PosZ;
	GetPlayerPos(playerid, PosX, PosY, PosZ);
	SetPlayerPos(targetid, PosX, PosY, PosZ + 0.5);
	SetPlayerInterior(targetid, GetPlayerInterior(playerid));
	SetPlayerVirtualWorld(targetid, GetPlayerVirtualWorld(playerid));
    return 1;
}

COMMAND:makeadmin(playerid, params[])
{
	new targetid, alevel, str[128];
	if(PlayerStat[playerid][AdminLevel] < 5) return SendClientMessage(playerid, GREY, "You can't use this command.");
    if(sscanf(params,"ud", targetid, alevel))return SendClientMessage(playerid, GREY, "USAGE: /makeadmin [playerid] [adminlevel]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
    if(alevel < 0) return SendClientMessage(playerid, GREY, "Invalid admin level.");
    if(PlayerStat[targetid][AdminLevel] <= alevel)
	{
        format(str, sizeof(str), "Admin %s has promoted %s to level %d admin.", GetOOCName(playerid), GetOOCName(targetid), alevel);
        SendClientMessageToAll(RED, str);
        AdminActionLog(str);
        PlayerStat[targetid][AdminLevel] = alevel;
    }
    if(PlayerStat[targetid][AdminLevel] > alevel)
	{
        format(str, sizeof(str), "Admin %s has demoted %s to level %d admin.", GetOOCName(playerid), GetOOCName(targetid), alevel);
        SendClientMessageToAll(RED, str);
        AdminActionLog(str);
        PlayerStat[targetid][AdminLevel] = alevel;
    }
    return 1;
}

COMMAND:kick(playerid, params[])
{
	new str[128], targetid, reason[128];
	if(PlayerStat[playerid][AdminLevel] < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params,"us[128]", targetid, reason)) return SendClientMessage(playerid, GREY, "USAGE: /kick [playerid] [reason]");
	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
	if(PlayerStat[targetid][AdminLevel] > PlayerStat[playerid][AdminLevel]) return SendClientMessage(playerid, GREY, "Target ID has a higher admin level.");
	PlayerStat[targetid][TimesKicked]++;
	format(str, sizeof(str), "Admin %s has kicked %s. Reason %s.", GetOOCName(playerid), GetOOCName(targetid), reason);
	SendClientMessageToAll(RED, str);
	AdminActionLog(str);
	Kick(targetid);
    return 1;
}

COMMAND:ban(playerid, params[])
{
	new str[128], targetid, reason[60];
	if(PlayerStat[playerid][AdminLevel] < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params,"us[60]", targetid, reason))return SendClientMessage(playerid, GREY, "USAGE: /ban [playerid] [reason]");
	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
	if(PlayerStat[targetid][AdminLevel] > PlayerStat[playerid][AdminLevel]) return SendClientMessage(playerid, GREY, "Target ID has a higher admin level.");
	PlayerStat[targetid][Banned] = 1;
	PlayerStat[targetid][TimesBanned]++;
	new Day, Month, Year;
	getdate(Year, Month, Day);
	format(str, sizeof(str), "Admin %s has banned %s, Date: %04d/%02d/%02d, Reason: %s.", GetOOCName(playerid), GetOOCName(targetid), Year, Month, Day, reason);
	SendClientMessageToAll(RED, str);
	AdminActionLog(str);
	format(str, sizeof(str), "%s Banned.", GetOOCName(targetid));
	BanLog(str);
    Kick(targetid);
    return 1;
}

COMMAND:gmx(playerid, params[])
{
	if(PlayerStat[playerid][AdminLevel] < 5) return SendClientMessage(playerid, GREY, "You are not authorized to use this command.");
	new str[128];
	format(str, sizeof(str), "%s %s has issued a server restart, it will occur in 30 seconds.", GetAdminRank(playerid), GetOOCName(playerid));
	SendClientMessageToAll(GOLD, str);
	SetTimer("RestartServer", 30000, false);
	return 1;
}
COMMAND:makegangleader(playerid, params[])
{
	new targetid, Gang, str[128];
	if(PlayerStat[playerid][AdminLevel] < 4) return SendClientMessage(playerid, GREY, "You can't use this command.");
    if(sscanf(params,"ud", targetid, Gang))return SendClientMessage(playerid, GREY, "USAGE: /makegangleader [playerid] [gangid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
    if(Gang <= 0) return SendClientMessage(playerid, GREY, "Invalid Gang ID.");
    if(Gang >= 7) return SendClientMessage(playerid, GREY, "Invalid Gang ID.");
    format(str, sizeof(str), "Admin %s has made %s leader of Gang ID %d.", GetOOCName(playerid), GetOOCName(targetid), Gang);
    SendClientMessageToAll(RED, str);
    AdminActionLog(str);
    PlayerStat[targetid][GangID] = Gang;
    PlayerStat[targetid][GangRank] = 6;
    PlayerStat[targetid][FactionID] = 0;
    PlayerStat[targetid][FactionRank] = 0;
    format(GangStat[Gang][Leader], 60, "%s", GetOOCName(targetid));
    SaveGang(Gang);
    return 1;
}

COMMAND:makeleader(playerid, params[])
{
	new targetid, Faction, str[128];
	if(PlayerStat[playerid][AdminLevel] < 4) return SendClientMessage(playerid, GREY, "You can't use this command.");
    if(sscanf(params,"ud", targetid, Faction))return SendClientMessage(playerid, GREY, "USAGE: /makeleader [playerid] [factionid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
    if(Faction <= 0) return SendClientMessage(playerid, GREY, "Invalid Faction ID.");
    if(Faction >= 3) return SendClientMessage(playerid, GREY, "Invalid Faction ID.");
    if(Faction == 1)
    {
        format(str, sizeof(str), "Administrator %s has made %s leader of the El Quebrados Sheriff's Department.", GetOOCName(playerid), GetOOCName(targetid));
        SendClientMessageToAll(RED, str);
        AdminActionLog(str);
        PlayerStat[targetid][GangID] = 0;
        PlayerStat[targetid][GangRank] = 0;
        PlayerStat[targetid][FactionID] = 1;
        PlayerStat[targetid][FactionRank] = 6;
    }
    else if(Faction == 2)
    {
        format(str, sizeof(str), "Administrator %s has made %s leader of the El Quebrados Medical Department.", GetOOCName(playerid), GetOOCName(targetid));
        SendClientMessageToAll(RED, str);
        AdminActionLog(str);
        PlayerStat[targetid][GangID] = 0;
        PlayerStat[targetid][GangRank] = 0;
        PlayerStat[targetid][FactionID] = 2;
        PlayerStat[targetid][FactionRank] = 6;
    }
    return 1;
}

COMMAND:resetgang(playerid, params[])
{
	new Gang, str[128];
	if(PlayerStat[playerid][AdminLevel] < 4) return SendClientMessage(playerid, GREY, "You can't use this command.");
    if(sscanf(params,"d", Gang))return SendClientMessage(playerid, GREY, "USAGE: /resetgang [gangid]");
    if(Gang <= 0) return SendClientMessage(playerid, GREY, "Invalid Gang ID.");
    if(Gang >= 7) return SendClientMessage(playerid, GREY, "Invalid Gang ID.");
    format(GangStat[Gang][GangFile], 60, "Gangs/Gang %d.ini", Gang);
    if(INI_Open(GangStat[Gang][GangFile]))
    {
		format(GangStat[Gang][Leader], 60, "Nobody");
		format(GangStat[Gang][GangName], 60, "Nothing");
		format(GangStat[Gang][Rank1], 60, "None");
		format(GangStat[Gang][Rank2], 60, "None");
		format(GangStat[Gang][Rank3], 60, "None");
		format(GangStat[Gang][Rank4], 60, "None");
		format(GangStat[Gang][Rank5], 60, "None");
		format(GangStat[Gang][Rank6], 60, "None");
		format(GangStat[Gang][MOTD], 128, "None.");
		GangStat[Gang][Members] = 0;

		SaveGang(Gang);

		format(str, sizeof(str), "Admin %s has re-settedn Gang ID %d.", GetOOCName(playerid), Gang);
        SendClientMessageToAll(RED, str);
        AdminActionLog(str);

		for(new i = 0; i < MAX_PLAYERS; i++)
	    {
			if(IsPlayerConnected(i) && PlayerStat[i][GangID] == Gang)
			{
				SendClientMessage(i, RED, "You have been kicked from your gang by an admin");
			    PlayerStat[i][GangID] = 0;
                PlayerStat[i][GangRank] = 0;
            }
        }
	}
	return 1;
}

COMMAND:goto(playerid, params[])
{
	new str[128], targetid;
	if(PlayerStat[playerid][AdminLevel] < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params,"u", targetid))return SendClientMessage(playerid, GREY, "USAGE: /goto [playerid]");
	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
	if(playerid == targetid) return SendClientMessage(playerid, GREY, "You can't teleport to yourself.");
	new Float: PosX, Float: PosY, Float: PosZ;
	GetPlayerPos(targetid, PosX, PosY, PosZ);
	SetPlayerPos(playerid, PosX, PosY, PosZ + 0.5);
	SetPlayerInterior(playerid, GetPlayerInterior(targetid));
	SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(targetid));
	format(str, sizeof(str), "Teleported to %s.", GetOOCName(targetid));
	SendClientMessage(playerid, WHITE, str);
    return 1;
}

COMMAND:gotopos(playerid,params[])
{
    new Float: PosX, Float: PosY, Float: PosZ, Interior, str[128];
    if(PlayerStat[playerid][AdminLevel] < 3) return SendClientMessage(playerid, GREY, "You can't use this command.");
    if(sscanf(params,"fffd" ,PosX, PosY, PosZ, Interior))return SendClientMessage(playerid, GREY, "USAGE: /gotopos [PosX] [PosY] [PosZ] [Interior]");
    SetPlayerPos(playerid ,PosX, PosY, PosZ);
	SetPlayerInterior(playerid, Interior);
	format(str, sizeof(str), "Teleported to X: %f, Y: %f, Z: %f and Interior: %d.", PosX, PosY, PosZ, Interior);
	SendClientMessage(playerid, RED, str);
    return 1;
}

COMMAND:set(playerid, params[])
{
    new targetid, item[30], quantity, str[128];
    if(PlayerStat[playerid][AdminLevel] < 5) return SendClientMessage(playerid, GREY, "You can't use this command.");
    if(sscanf(params,"us[20]d", targetid, item, quantity))
	{
	    SendClientMessage(playerid, GREY, "USAGE: /set [playerid] [item] [quantity]");
	    SendClientMessage(playerid, GREY, "Items: Money, Age, Skin, Health, Armour, Sex.");
	    return 1;
	}
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, GREY, "Target ID not found.");
    else if(!strcmp(item, "money", true))
    {
		SetMoney(targetid, quantity);
		format(str, sizeof(str), "You have changed %s's money to $%d.", GetOOCName(targetid), quantity);
		SendClientMessage(playerid, RED, str);
		format(str, sizeof(str), "An admin has set your money to $%d.", quantity);
		SendClientMessage(targetid, RED, str);
    }
    else if(!strcmp(item, "age", true))
    {
		if(18 <= quantity <= 70)
		{
		    PlayerStat[targetid][Age] = quantity;
		    format(str, sizeof(str), "You have changed %s's age to %d years.", GetOOCName(targetid), quantity);
	    	SendClientMessage(playerid, RED, str);
		    format(str, sizeof(str), "An admin has set your age to %d years old.", quantity);
	    	SendClientMessage(targetid, RED, str);
	    }
	    else return SendClientMessage(playerid, GREY, "Age must be between 18 and 70.");
    }
    else if(!strcmp(item, "skin", true))
    {
		SetSkin(targetid, quantity);
		format(str, sizeof(str), "You have changed %s's skin to %d.", GetOOCName(targetid), quantity);
		SendClientMessage(playerid, RED, str);
		format(str, sizeof(str), "An admin has set your skin to %d.", quantity);
		SendClientMessage(targetid, RED, str);
    }
    else if(!strcmp(item, "health", true))
    {
		SetHealth(targetid, float(quantity));
		format(str, sizeof(str), "You have changed %s's health to %d.", GetOOCName(targetid), quantity);
		SendClientMessage(playerid, RED, str);
		format(str, sizeof(str), "An admin has set your health to %d.", quantity);
		SendClientMessage(targetid, RED, str);
    }
    else if(!strcmp(item, "armour", true))
    {
		SetArmour(targetid, float(quantity));
		format(str, sizeof(str), "You have changed %s's armour to %d.", GetOOCName(targetid), quantity);
		SendClientMessage(playerid, RED, str);
		format(str, sizeof(str), "An admin has set your armour to %d.", quantity);
		SendClientMessage(targetid, RED, str);
    }
    else if(!strcmp(item, "sex", true))
    {
		PlayerStat[targetid][Gender] = quantity;
		format(str, sizeof(str), "You have changed %s's Sex to %d.", GetOOCName(targetid), quantity);
		SendClientMessage(playerid, RED, str);
		format(str, sizeof(str), "An admin has set your Sex to %d.", quantity);
		SendClientMessage(targetid, RED, str);
    }
    else return SendClientMessage(playerid, GREY, "Invalid Item.");
    return 1;
}
CMD:a(playerid, params[])
{
	new str[144];
	if(PlayerStat[playerid][AdminLevel] < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(isnull(params)) return SendClientMessage(playerid, GREY, "USAGE: /a [message]");
	format(str, sizeof(str), "[Admin] %s %s: %s", GetAdminRank(playerid), GetOOCName(playerid), params);
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i) && PlayerStat[i][Logged] && PlayerStat[i][AdminLevel] >= 1) SendClientMessage(i, ORANGE, str);
	}
	return 1;
}

CMD:slap(playerid, params[])
{
	new targetid, str[128], Float:x, Float:y, Float:z;
	if(PlayerStat[playerid][AdminLevel] < 1) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, GREY, "USAGE: /slap [playerid]");
	if(!IsAdminTarget(playerid, targetid)) return 1;
	GetPlayerPos(targetid, x, y, z);
	SetPlayerPos(targetid, x, y, z + 5.0);
	format(str, sizeof(str), "Admin %s has slapped %s.", GetOOCName(playerid), GetOOCName(targetid));
	SendClientMessageToAll(RED, str);
	AdminActionLog(str);
	return 1;
}

CMD:freeze(playerid, params[])
{
	new targetid;
	if(PlayerStat[playerid][AdminLevel] < 2) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, GREY, "USAGE: /freeze [playerid]");
	return SetFrozenByAdmin(playerid, targetid, 1);
}

CMD:unfreeze(playerid, params[])
{
	new targetid;
	if(PlayerStat[playerid][AdminLevel] < 2) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, GREY, "USAGE: /unfreeze [playerid]");
	return SetFrozenByAdmin(playerid, targetid, 0);
}

CMD:announce(playerid, params[])
{
	new str[144];
	if(PlayerStat[playerid][AdminLevel] < 2) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(isnull(params)) return SendClientMessage(playerid, GREY, "USAGE: /announce [message]");
	format(str, sizeof(str), "[Announcement] %s", params);
	SendClientMessageToAll(GOLD, str);
	AdminActionLog(str);
	return 1;
}

CMD:unban(playerid, params[])
{
	new name[MAX_PLAYER_NAME], path[64], str[128];
	if(PlayerStat[playerid][AdminLevel] < 3) return SendClientMessage(playerid, GREY, "You can't use this command.");
	if(sscanf(params, "s[24]", name)) return SendClientMessage(playerid, GREY, "USAGE: /unban [Firstname_Lastname]");
	// The name becomes a file name: nothing that could leave the Accounts folder.
	if(strfind(name, ".") != -1 || strfind(name, "/") != -1 || strfind(name, "\\") != -1) return SendClientMessage(playerid, GREY, "Invalid name.");
	format(path, sizeof(path), "Accounts/%s.ini", name);
	if(!fexist(path) || !INI_Open(path)) return SendClientMessage(playerid, GREY, "There is no account with that name.");
	INI_WriteInt("Banned", 0);
	INI_Save();
	INI_Close();
	format(str, sizeof(str), "Admin %s has unbanned %s.", GetOOCName(playerid), name);
	SendClientMessage(playerid, RED, str);
	AdminActionLog(str);
	return 1;
}
// End Admin Commands

COMMAND:accept(playerid, params[])
{
    if(PlayerStat[playerid][InHospital] == 1 || PlayerStat[playerid][Tased] == 1 || PlayerStat[playerid][Cuffed] == 1) return SendClientMessage(playerid, GREY, "You can't use this command right now.");
    if(isnull(params)) return SendClientMessage(playerid, GREY, "USAGE: /accept [gang/faction]");
	else if(!strcmp(params, "faction", true))
	{
        if(PlayerStat[playerid][Dead] == 1 || PlayerStat[playerid][InHospital] == 1) return SendClientMessage(playerid, GREY, "You are unconscious.");
		new str[128];
		if(PlayerStat[playerid][BeingInvitedToFaction] == 0) return SendClientMessage(playerid, GREY, "Nobody invited you to join a faction.");
		PlayerStat[playerid][FactionID] = PlayerStat[playerid][BeingInvitedToFaction];
		PlayerStat[playerid][FactionRank] = 1;
		PlayerStat[playerid][BeingInvitedToFaction] = 0;

        if(PlayerStat[playerid][FactionID] == 1)
	    {
	        format(str, sizeof(str), "%s has accepted to join the Department of Corrections, welcome!", GetOOCName(playerid));
	        SendFactionMessage(playerid, GUARDS_RADIO, str);
	    }
        else if(PlayerStat[playerid][FactionID] == 2)
	    {
	        format(str, sizeof(str), "%s has accepted to join the San Andreas Prison Infirmary, welcome!", GetOOCName(playerid));
	        SendFactionMessage(playerid, DOCTORS_RADIO, str);
        }
	}
	else if(!strcmp(params, "gang", true))
	{
        if(PlayerStat[playerid][Dead] == 1 || PlayerStat[playerid][InHospital] == 1) return SendClientMessage(playerid, GREY, "You are unconscious.");
		new str[128];
		if(PlayerStat[playerid][BeingInvitedToGang] == 0) return SendClientMessage(playerid, GREY, "Nobody invited you to join a gang.");
		PlayerStat[playerid][GangID] = PlayerStat[playerid][BeingInvitedToGang];
		PlayerStat[playerid][GangRank] = 1;
		PlayerStat[playerid][BeingInvitedToGang] = 0;

		format(str, sizeof(str), "%s has accepted to join %s, Welcome!", GetOOCName(playerid), GangStat[PlayerStat[playerid][GangID]][GangName]);
        SendGangMessage(playerid, GangStat[PlayerStat[playerid][GangID]][Color], str);
        GangStat[PlayerStat[playerid][GangID]][Members] += 1;
        format(GangStat[PlayerStat[playerid][GangID]][GangFile], 60, "Gangs/Gang %d.ini", PlayerStat[playerid][GangID]);
        if(INI_Open(GangStat[PlayerStat[playerid][GangID]][GangFile]))
        {
            INI_WriteInt("Members", GangStat[PlayerStat[playerid][GangID]][Members]);
            INI_Save();
            INI_Close();
        }
	}
	return 1;
}

forward RestartServer();
public RestartServer()
{
	foreach(new i : Player) SavePlayerData(i);
	for(new g = 1; g < MAX_GANGS; g++) SaveGang(g);
	SendRconCommand("gmx");
}

public OnPlayerEnterVehicle(playerid, vehicleid, ispassenger)
{
		if(IsDMVCar(vehicleid))
		{
		    if(!LicenseTest[playerid])
		    {
			    new Float:pos[3];
			    GetPlayerPos(playerid, pos[0], pos[1], pos[2]);
			    SetPlayerPos(playerid, pos[0], pos[1], pos[2]);
		        SendClientMessage(playerid, GREY, "You are not taking a drivers license test.");
		    }
		    else
		    {
		        SendClientMessage(playerid, COLOR_DMV, "* GPS: Finish the test by driving through all of the checkpoints,around fort carson back to the DMV.");
		        ShowRoutePoint(playerid, 0);
		        SendClientMessage(playerid, RED, "Do not exit your car otherwise your test will be failed and will have to be re-done");
		    }
		}
		else if(IsSDCar(vehicleid) && PlayerStat[playerid][FactionID] != 1) KeepOut(playerid, "This vehicle is restricted to the EQSD faction.");
		else if(IsEMSCar(vehicleid) && PlayerStat[playerid][FactionID] != 2) KeepOut(playerid, "This vehicle is restricted to the EQ-EMS faction.");
		else if(IsGOVCar(vehicleid) && PlayerStat[playerid][FactionID] != 3) KeepOut(playerid, "This vehicle is restricted to the Government faction.");
		return 1;
}
public OnPlayerExitVehicle(playerid, vehicleid)
{
	if(LicenseTest[playerid])
	{
		EndDrivingTest(playerid, vehicleid);
		SendClientMessage(playerid, COLOR_DMV, "* Driving Center: You have left your car, therefore your test has been failed.");
	}
	LastCar[playerid] = vehicleid;
	return 1;
}

public OnPlayerStateChange(playerid, PLAYER_STATE:newstate, PLAYER_STATE:oldstate)
{
	if(newstate == PLAYER_STATE_DRIVER)
	{
		new vehicleid = GetPlayerVehicleID(playerid);
		if(IsBicycle(vehicleid)) SetEngine(vehicleid, true);
		else SendClientMessage(playerid, GREY, "Use /engine to start or stop the engine.");
		LastCar[playerid] = vehicleid;
	}

	return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
	new step = CP[playerid] - 1;
	if(step < 0) return 1;
	if(!IsPlayerInRangeOfPoint(playerid, 5.0, DrivingRoute[step][0], DrivingRoute[step][1], DrivingRoute[step][2])) return 1;
	if(step < sizeof(DrivingRoute) - 1)
	{
		ShowRoutePoint(playerid, step + 1);
		return 1;
	}

	new vehicleid = GetPlayerVehicleID(playerid), Float:health;
	GetVehicleHealth(vehicleid, health);
	if(health > 900.0)
	{
		PlayerStat[playerid][CarLic] = 1;
		SendClientMessage(playerid, COLOR_DMV, "* Driving Center: You have successfully passed the test and received your license.");
	}
	else SendClientMessage(playerid, COLOR_DMV, "* Driving Center: Your vehicle is badly damaged, therefore you failed the test.");
	EndDrivingTest(playerid, vehicleid);
	return 1;
}

public OnPlayerRequestSpawn(playerid)
{
	SetPlayerCameraPos(playerid, -1356.9288, 2561.1094, 110.3804);
	SetPlayerCameraLookAt(playerid, -1357.8594, 2561.5381, 109.9032);
	return EnterWorld(playerid);
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_REGISTER)
    {
        if(PlayerStat[playerid][Logged]) return 1;
        if(!response)
        {
            SendClientMessage(playerid, GREY, "You didn't register.");
		    Kick(playerid);
		}
        else if(response)
        {
            if(!strlen(inputtext))
            {
				SendClientMessage(playerid, GREY, "You can't have an empty password.");
				ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_INPUT, "Registering","You have entered an invalid password.\nPlease input a password below to register an account.","Register","Quit");
			}
			else if(strlen(inputtext) < 3)
			{
                SendClientMessage(playerid, GREY, "Your password mustn't be under 3 characters.");
                ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_INPUT, "Registering","You have entered an invalid password.\nPlease input a password below to register an account.","Register","Quit");
			}
			else if(strlen(inputtext) > 20)
			{
                SendClientMessage(playerid, GREY, "Your password mustn't be more than 20 characters.");
                ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_INPUT, "Registering","You have entered an invalid password.\nPlease input a password below to register an account.","Register","Quit");
			}
            else if(INI_Open(Accounts(playerid)))
			{
				if(HasPassword())
				{
					INI_Close();
					return Kick(playerid);
				}
				StorePassword(inputtext);
				INI_Save();
				INI_Close();
                SendClientMessage(playerid, GREY, "You have successfully created an account and auto logged in.");
                NewPlayerData(playerid);
				PlayerStat[playerid][Logged] = 1;
				TogglePlayerControllable(playerid, false);
				SetPlayerInterior(playerid, 0);
                SetPlayerVirtualWorld(playerid, playerid+0);
                SetSpawn(playerid, 0, -1418.7278, 2655.7954, 55.8359, 0.0); // Spawn after register.
                SpawnPlayer(playerid);
                SetPlayerCameraPos(playerid, -1414.0009, 2602.2549, 65.1973);
				SetPlayerCameraLookAt(playerid, -1415.0255, 2602.2366, 64.9850);
	            ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST, "Are you a male or a female?","Male\nFemale","Next","Quit");
            }
        }
    }
    if(dialogid == DIALOG_LOGIN)
    {
        if(PlayerStat[playerid][Logged]) return 1;
        if(!response)
        {
            SendClientMessage(playerid, GREY, "You didn't log in.");
            return Kick(playerid);
        }
        // strcmp() calls an empty string equal to anything, so it must stop here.
        if(!strlen(inputtext))
        {
            return ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, "Log In","You have entered an invalid password.\nPlease input this account password to log in.","Login","Quit");
        }
        if(INI_Open(Accounts(playerid)))
        {
            if(!HasPassword())
            {
                // A file without a password is not an account yet.
                INI_Close();
                return ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_INPUT,"Registering","Welcome to Basic Roleplay.\nInput your password below to register a new account.","Register","Quit");
            }
            new good = CheckPassword(inputtext);
            if(good) INI_Save();
            INI_Close();

            if(!good)
            {
                if(PlayerStat[playerid][WrongPw] == 1)
                {
                    SendClientMessage(playerid, GREY, "You have been kicked for not entering the correct password.");
                    Kick(playerid);
                }
                else
                {
                    ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, "Log In","You have entered an incorrect password.\nPlease input this account password to log in.","Login","Quit");
                    SendClientMessage(playerid, GREY, "You only have one last chance to enter this account password or you'll get kicked.");
                    PlayerStat[playerid][WrongPw] = 1;
                    TogglePlayerControllable(playerid, false);
                    SetPlayerInterior(playerid, 0);
                    SetPlayerVirtualWorld(playerid, playerid+0);
                    SetSpawn(playerid, 0, -1418.7278, 2655.7954, 55.8359, 0.0);
                    SpawnPlayer(playerid);
                    SetPlayerCameraPos(playerid, -1495.7522, 2677.9976, 65.7733);
                    SetPlayerCameraLookAt(playerid, -1495.7023, 2676.9744, 65.5859);
                }
            }
            else
            {
                new str[128];
                format(str, sizeof(str), "Welcome Back %s.", GetOOCName(playerid));
                SendClientMessage(playerid, GREEN, str);
                format(str, sizeof(str), "~w~Welcome Back ~n~~y~ %s", GetOOCName(playerid));
                GameTextForPlayer(playerid, str, 3000, 1);
                SendClientMessage(playerid, GREEN, SERVER_MOTD);

                PlayerStat[playerid][Logged] = 1;
                LoadPlayerData(playerid);

                // After loading: only now the gang of this player is known.
                if(PlayerStat[playerid][GangID] >= 1)
                {
                    format(str, sizeof(str), "Gang MOTD: %s", GangStat[PlayerStat[playerid][GangID]][MOTD]);
                    SendClientMessage(playerid, GangStat[PlayerStat[playerid][GangID]][Color], str);
                }
            }
        }
    }
    if(dialogid == DIALOG_GENDER)
    {
        if(!PlayerStat[playerid][Logged]) return 1;
        if(!response)
        {
            SendClientMessage(playerid, GREY, "Please select 'Male' or 'Female' ");
            ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST, "Are you a male or a female?","Male\nFemale","Next","Quit");
		}
        else if(response)
        {
            switch(listitem)
        	{
        	    case 0:
        	    {
			        SendClientMessage(playerid, GREY, "So, you are a male.");
        	        PlayerStat[playerid][Gender] = 0;
        	        PlayerStat[playerid][LastSkin] = 50;
        	        ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "How old are you?", "Input your age below.", "Next", "Quit");
        	    }
        	    case 1:
        	    {
			        SendClientMessage(playerid, GREY, "So, you are a female.");
        	        PlayerStat[playerid][Gender] = 1;
        	        PlayerStat[playerid][LastSkin] = 191;
        	        ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "How old are you?", "Input your age below.", "Next", "Quit");
        	    }
        	}
        }
    }
    if(dialogid == DIALOG_AGE)
    {
        if(!PlayerStat[playerid][Logged]) return 1;
        if(!response)
        {
            SendClientMessage(playerid, GREY, "You need to type your age and press on 'Next'");
            ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "How old are you?", "Input your age below.", "Next", "Quit");
		}
        else if(response)
		{
            if(!strlen(inputtext))
            {
				SendClientMessage(playerid, GREY, "You must enter your age below.");
				ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "How old are you?", "Input your age below.", "Next", "Quit");
			}
			else if(strval(inputtext) < 18)
			{
                SendClientMessage(playerid, GREY, "Your age musn't be under 18.");
                ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "How old are you?", "Input your age below.", "Next", "Quit");
			}
			else if(strval(inputtext) > 80)
			{
                SendClientMessage(playerid, GREY, "Your age mustn't be over 80.");
                ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "How old are you?", "Input your age below.", "Next", "Quit");
			}
            else if(INI_Open(Accounts(playerid)))
			{
                INI_WriteInt("Age", strval(inputtext));
                INI_WriteInt("Gender", PlayerStat[playerid][Gender]);
                INI_WriteInt("LastSkin", PlayerStat[playerid][LastSkin]);
                INI_WriteInt("FullyRegistered", 1);
				SendClientMessage(playerid, GREY, "Alright, you can spawn now, Have fun roleplaying and don't forget to check our website tobechanged.com.");
				INI_Save();
				INI_Close();
				LoadPlayerData(playerid);
            }
        }
    }
    if(dialogid == DIALOG_HELP)
    {
        if(!response) return 1;
        else if(response)
        {
            switch(listitem)
        	{
				case 0:
				{
                    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "General Commands", "/stats /admins /me /do /w /s /l /b\n/pay /bank /deposit /withdraw\n/invite /accept /uninvite /rank /f /g\n/engine /lock /getlic /credits", "Select", "Quit");
				}
				case 1:
				{
                    ShowPlayerDialog(playerid, DIALOG_BUGS, DIALOG_STYLE_LIST, "Bugs", "GMX Spawn.", "Select", "Quit");
				}
				case 2:
				{
                    ShowPlayerDialog(playerid, DIALOG_UPDATES, DIALOG_STYLE_LIST, "Updates", "Login/Register System\nNew Spawn\nHelp Menu\nAdmin Commands added/command to see them.", "Select", "Quit");
				}
        	}
        }
    }
    if(dialogid == DIALOG_UPDATES)
    {
        if(!response) return 1;
        else if(response)
        {
            switch(listitem)
        	{
				case 0:
				{
                    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "Login/Register System", "We've made a working Login/Register System\nAlso with admin levels, but no commands for admins yet.\nThe only current command in this system is /stats", "Select", "Quit");
				}
				case 1:
				{
                    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "New Spawn", "Changed to Angel Pine.\n\n\n\nMappings will be added.", "Select", "Quit");
				}
				case 2:
				{
                    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "Help Menu", "Working Help Menu.", "Select", "Quit");
				}
				case 3:
				    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "Admin Changes", "1.  working on more commands.\n2. Added /ahelp (ONLY FOR ADMINISTRATORS)\n3. Added /admins with ranknames.", "Select", "Quit");
        	}
        }
    }
    if(dialogid == DIALOG_BUGS)
    {
        if(!response) return 1;
        else if(response)
        {
            switch(listitem)
        	{
				case 0:
				{
                    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "GMX Spawn", "Fixed: /gmx saves every player and gang.", "Select", "Quit");
				}
				case 1:
				{
                    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "Bugs", "None yet.", "Select", "Quit");
				}
				case 2:
				{
                    ShowPlayerDialog(playerid, DIALOG_MSG, DIALOG_STYLE_MSGBOX, "Updates", "Login System\nNew Spawn\nTest\nTest", "Select", "Quit");
				}
        	}
        }
    }

	return 1;
}

public LoadObjects()
{
	//El Quebrados Additions
	CreateDynamicObject(16070, -1517.93079, 2617.64282, 60.48250,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(974, -1522.54321, 2611.49878, 57.54810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1430, -1525.17847, 2618.72681, 55.15010,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(849, -1520.98853, 2619.04395, 55.10810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1484, -1525.39600, 2614.88110, 55.42210,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1358, -1524.46924, 2625.69971, 56.01210,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1347, -1522.39331, 2615.46167, 55.39000,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1543, -1525.19019, 2617.77515, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1544, -1525.34753, 2617.75220, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1712, -1523.91736, 2612.73633, 54.81010,   0.00000, 0.00000, 127.26000);
	CreateDynamicObject(1712, -1520.06335, 2613.72021, 54.81010,   0.00000, 0.00000, -127.26000);
	CreateDynamicObject(1712, -1519.94092, 2616.64746, 54.81010,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1712, -1525.18884, 2615.17139, 54.81010,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1544, -1525.28064, 2617.84155, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1544, -1525.20862, 2617.66357, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1544, -1525.11865, 2617.87549, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1543, -1525.07617, 2617.77319, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1543, -1525.05225, 2617.55713, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1543, -1525.32019, 2617.67114, 54.81810,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18266, -1500.55322, 2692.35107, 59.18150,   0.00000, 0.00000, 90.46000);
	CreateDynamicObject(17542, -884.86517, 2758.70581, 48.97850,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(12951, -819.41718, 2770.66943, 44.79850,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(12944, -1529.41736, 2637.37744, 54.82450,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(974, -1535.89966, 2570.37622, 56.94610,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(974, -1505.97107, 2578.81982, 56.94610,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(5820, -1510.18005, 2577.58008, 56.26440,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(12949, -1479.47607, 2616.07910, 54.80650,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1687, -1475.15771, 2617.02051, 60.62250,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1439.81360, 2596.11572, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1473.09363, 2596.11572, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(983, -1457.06763, 2596.12451, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1448.78125, 2606.19263, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1472.79529, 2606.19263, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1430.97986, 2636.47485, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1430.97986, 2614.46509, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1430.97986, 2652.47998, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1430.97986, 2657.28394, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19425, -1428.09705, 2611.02783, 54.68330,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1352, -1430.98206, 2611.36523, 54.81130,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(19425, -1434.29443, 2598.89990, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1352, -1417.37537, 2606.54907, 54.81130,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1416.79834, 2603.46533, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1352, -1433.50085, 2596.14136, 54.81130,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(12951, -1466.20984, 2617.33472, 54.82850,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(12944, -1453.18152, 2617.53760, 54.80650,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(3170, -1479.30566, 2651.50977, 54.80470,   356.85840, 0.00000, -45.00000);
	CreateDynamicObject(672, -1440.97314, 2613.56348, 55.82813,   356.85840, 0.00000, 3.14159);
	CreateDynamicObject(3173, -1454.73389, 2631.03516, 54.82030,   356.85840, 0.00000, -225.00000);
	CreateDynamicObject(3285, -1481.95801, 2635.84180, 56.64840,   3.14160, 0.00000, 180.00000);
	CreateDynamicObject(669, -1453.91321, 2657.21069, 55.24219,   356.85840, 0.00000, 3.14159);
	CreateDynamicObject(11461, -1468.09729, 2629.60913, 54.39063,   356.85840, 0.00000, 3.14159);
	CreateDynamicObject(3173, -1451.87244, 2651.25830, 54.82030,   356.85840, 0.00000, 225.00000);
	CreateDynamicObject(983, -1445.55750, 2611.18945, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(983, -1439.15051, 2611.18945, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(983, -1435.95593, 2614.37231, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(982, -1435.95593, 2636.47485, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1435.95593, 2652.47998, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(672, -1440.51343, 2658.22925, 55.82813,   356.85840, 0.00000, 3.14159);
	CreateDynamicObject(983, -1435.95593, 2657.28394, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(982, -1448.78418, 2660.47119, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1473.11621, 2660.47314, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1485.90930, 2647.67773, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(982, -1485.91125, 2625.26563, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19425, -1436.02698, 2621.99097, 54.83530,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1436.02698, 2619.25708, 54.83330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(983, -1420.89392, 2614.46509, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1420.89392, 2620.86108, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1420.89392, 2627.25708, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1420.89185, 2630.45898, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1420.89185, 2651.72705, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1420.89185, 2658.12305, 55.49640,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(983, -1421.56775, 2664.46704, 55.49640,   0.00000, 0.00000, 11.85600);
	CreateDynamicObject(983, -1424.11572, 2670.08301, 55.54840,   0.00000, 0.00000, 35.98400);
	CreateDynamicObject(983, -1428.79565, 2674.24292, 55.54840,   0.00000, 0.00000, 60.94400);
	CreateDynamicObject(983, -1434.77698, 2676.11499, 55.54840,   0.00000, 0.00000, 83.81200);
	CreateDynamicObject(982, -1457.15125, 2676.25269, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(983, -1441.14197, 2676.34692, 55.54840,   0.00000, 0.00000, 91.97600);
	CreateDynamicObject(982, -1491.45044, 2676.25073, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1460.35315, 2676.25073, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1517.04236, 2676.25073, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1542.67444, 2676.25073, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1518.62634, 2606.19458, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(983, -1533.03137, 2606.19653, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(982, -1518.62634, 2596.11572, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(983, -1533.03137, 2596.11377, 55.49640,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1505.61035, 2598.89990, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1485.95435, 2603.43579, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1493.76636, 2590.65381, 54.68330,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19425, -1493.66101, 2660.67603, 54.68330,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1352, -1505.92090, 2596.14136, 54.81130,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1352, -1485.46741, 2606.18311, 54.81130,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1352, -1501.15283, 2610.77661, 54.81130,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(1352, -1490.74524, 2590.93213, 54.81130,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19425, -1498.14636, 2611.38379, 54.68330,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19425, -1486.15039, 2673.35254, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1556.50562, 2669.00122, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1506.82080, 2668.89575, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1534.94812, 2673.27246, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1543.58032, 2660.55933, 54.68330,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19425, -1548.19336, 2611.10620, 54.68330,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19425, -1535.44836, 2603.36328, 54.68330,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19425, -1543.71472, 2591.62500, 54.68330,   0.00000, 0.00000, 0.00000);
	// END
	return 1;
}

stock IsValidName(playerid)
{
    new CheckName[MAX_PLAYER_NAME];
    if(IsPlayerConnected(playerid))
    {
        GetPlayerName(playerid, CheckName, sizeof(CheckName));
        for(new i = 0; i < MAX_PLAYER_NAME; i++)
        {
            if (CheckName[i] == '_') return 1;
            if (CheckName[i] == ']' || CheckName[i] == '[') return 0;
        }
    }
    return 0;
}

stock Accounts(playerid)
{
  new PlayerAcc[128];
  format(PlayerAcc,128,"Accounts/%s.ini",GetOOCName(playerid));
  return PlayerAcc;
}

// The three functions below work on the account file that is open.
stock HasPassword()
{
    new value[128];
    if(INI_ReadString(value, "PasswordHash") && strlen(value) == 64) return 1;
    if(INI_ReadString(value, "Password") && strlen(value) >= 3) return 1;
    return 0;
}

#pragma warning push
#pragma warning disable 214, 234
stock StorePassword(password[])
{
    new salt[17], hash[65];
    for(new i = 0; i < 16; i++)
    {
        new r = random(36);
        salt[i] = r < 10 ? '0' + r : 'a' + r - 10;
    }
    SHA256_PassHash(password, salt, hash, sizeof(hash));
    INI_WriteString("Salt", salt);
    INI_WriteString("PasswordHash", hash);
    INI_RemoveEntry("Password");
}

// An account from before the hashes is converted at its first good login.
stock CheckPassword(password[])
{
    new stored[128], salt[128], hash[65];
    if(INI_ReadString(stored, "PasswordHash") && strlen(stored) == 64)
    {
        INI_ReadString(salt, "Salt");
        SHA256_PassHash(password, salt, hash, sizeof(hash));
        return !strcmp(hash, stored, false);
    }
    if(INI_ReadString(stored, "Password") && strlen(stored) >= 3 && !strcmp(password, stored, false))
    {
        StorePassword(password);
        return 1;
    }
    return 0;
}
#pragma warning pop

stock IsDown(playerid)
{
    return PlayerStat[playerid][Dead] || PlayerStat[playerid][InHospital] || PlayerStat[playerid][Tased] || PlayerStat[playerid][Cuffed];
}

stock SendToHospital(playerid)
{
    PlayerStat[playerid][Dead] = 0;
    PlayerStat[playerid][InHospital] = 1;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, HOSPITAL_X, HOSPITAL_Y, HOSPITAL_Z);
    SetCameraBehindPlayer(playerid);
    SetMoney(playerid, PlayerStat[playerid][Money]);
    TogglePlayerControllable(playerid, false);
    SendClientMessage(playerid, GREY, "You are recovering in the hospital. This takes 30 seconds.");
    HospitalTimer[playerid] = SetTimerEx("LeaveHospital", HOSPITAL_TIME * 1000, false, "i", playerid);
}

public LeaveHospital(playerid)
{
    HospitalTimer[playerid] = 0;
    if(!IsPlayerConnected(playerid) || !PlayerStat[playerid][InHospital]) return 1;
    PlayerStat[playerid][InHospital] = 0;

    // Cash first, then the bank; never below zero.
    new cash = PlayerStat[playerid][Money] < HOSPITAL_BILL ? PlayerStat[playerid][Money] : HOSPITAL_BILL;
    if(cash < 0) cash = 0;
    new rest = HOSPITAL_BILL - cash;
    if(rest > PlayerStat[playerid][Bank]) rest = PlayerStat[playerid][Bank];
    GiveMoney(playerid, -cash);
    PlayerStat[playerid][Bank] -= rest;

    SetHealth(playerid, 100.0);
    TogglePlayerControllable(playerid, true);
    new str[64];
    format(str, sizeof(str), "You are discharged. Hospital bill: $%d.", cash + rest);
    SendClientMessage(playerid, GREEN, str);
    return 1;
}

public PayTimer()
{
    new str[96];
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || !PlayerStat[i][Spawned]) continue;
        if(++PlayerStat[i][PayMinutes] < PAY_MINUTES) continue;
        PlayerStat[i][PayMinutes] = 0;
        new salary = PlayerStat[i][FactionID] ? SALARY_FACTION : SALARY_CIVILIAN;
        PlayerStat[i][Bank] += salary;
        format(str, sizeof(str), "Paycheck: $%d has been added to your bank account.", salary);
        SendClientMessage(i, GREEN, str);
    }
    return 1;
}

stock SetEngine(vehicleid, bool:on)
{
    new bool:engine, bool:lights, bool:alarm, bool:doors, bool:bonnet, bool:boot, bool:objective;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    SetVehicleParamsEx(vehicleid, on, lights, alarm, doors, bonnet, boot, objective);
}

stock SetVehicleLock(vehicleid, owner)
{
    new bool:engine, bool:lights, bool:alarm, bool:doors, bool:bonnet, bool:boot, bool:objective;
    VehicleLock[vehicleid] = owner;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    SetVehicleParamsEx(vehicleid, engine, lights, alarm, owner != 0, bonnet, boot, objective);
}

stock IsBicycle(vehicleid)
{
    new model = GetVehicleModel(vehicleid);
    return model == 481 || model == 509 || model == 510;
}

// Connected, and not a higher admin than yourself; says why not.
stock IsAdminTarget(playerid, targetid)
{
    if(!IsPlayerConnected(targetid))
    {
        SendClientMessage(playerid, GREY, "Target ID not found.");
        return 0;
    }
    if(PlayerStat[targetid][AdminLevel] > PlayerStat[playerid][AdminLevel])
    {
        SendClientMessage(playerid, GREY, "Target ID has a higher admin level.");
        return 0;
    }
    return 1;
}

stock SetFrozenByAdmin(playerid, targetid, frozen)
{
    new str[128];
    if(!IsAdminTarget(playerid, targetid)) return 1;
    TogglePlayerControllable(targetid, frozen == 0);
    format(str, sizeof(str), "Admin %s has %s %s.", GetOOCName(playerid), frozen ? ("frozen") : ("unfrozen"), GetOOCName(targetid));
    SendClientMessage(playerid, RED, str);
    SendClientMessage(targetid, RED, str);
    AdminActionLog(str);
    return 1;
}

// Already in the game: spawn with what is in memory.
stock RespawnLoaded(playerid)
{
    SetSpawn(playerid, PlayerStat[playerid][LastSkin], PlayerStat[playerid][LastX], PlayerStat[playerid][LastY], PlayerStat[playerid][LastZ], PlayerStat[playerid][LastA]);
    SetPlayerVirtualWorld(playerid, 0);
    SpawnPlayer(playerid);
    return 1;
}

// Behind class selection: in the game already, or load the account that just logged in.
stock EnterWorld(playerid)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, playerid);
    TogglePlayerControllable(playerid, false);
    if(PlayerStat[playerid][Spawned]) return RespawnLoaded(playerid);
    if(PlayerStat[playerid][Logged] == 1 && PlayerStat[playerid][FullyRegistered] == 1) return LoadPlayerData(playerid);
    return 1;
}

stock SetSpawn(playerid, skin, Float:x, Float:y, Float:z, Float:angle)
{
    SetSpawnInfo(playerid, 0, skin, x, y, z, angle, WEAPON_FIST, 0, WEAPON_FIST, 0, WEAPON_FIST, 0);
}

stock ClearChatForPlayer(playerid)
{
    for (new c = 0; c < 150; c++)
    {
        SendClientMessage(playerid, WHITE, " ");
    }
}
stock GetOOCName(playerid)
{
    new OOCName[MAX_PLAYER_NAME];
    if(IsPlayerConnected(playerid))
    {
		GetPlayerName(playerid, OOCName, sizeof(OOCName));
	}
	else
	{
	    OOCName = "None";
	}

	return OOCName;
}

// Player IDs are reused: nothing of the previous player may stay behind.
stock ResetPlayer(playerid)
{
    new empty[PlayerInfo];
    PlayerStat[playerid] = empty;
    LicenseTest[playerid] = 0;
    CP[playerid] = 0;
    LastCar[playerid] = 0;
    RestoreVitals[playerid] = false;
    return 1;
}

stock SetMoney(playerid, money)
{
    PlayerStat[playerid][Money] = money;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, money);
    return 1;
}

stock GetICName(playerid)
{
    new ICName[MAX_PLAYER_NAME];
    if(IsPlayerConnected(playerid))
    {
        GetPlayerName(playerid, ICName, sizeof(ICName));
        for(new i = 0; i < MAX_PLAYER_NAME; i++)
        {
            if(ICName[i] == '_') ICName[i] = ' ';
        }
	}
	else
	{
	    ICName = "None";
	}

	return ICName;
}

stock GiveMoney(playerid, money)
{
    PlayerStat[playerid][Money] += money;
    GivePlayerMoney(playerid, money);
    return 1;
}

stock GetAdminRank(playerid)
{
    static const ranks[][] = {"None", "Moderator", "Administrator", "Administrator", "Head Administrator", "Management"};
    new rank[24], level = PlayerStat[playerid][AdminLevel];
    if(level < 0) level = 0;
    if(level >= sizeof(ranks)) level = sizeof(ranks) - 1;
    strcat(rank, ranks[level]);
    return rank;
}
stock GetGender(playerid)
{
	new PlayerGender[60];
    if(PlayerStat[playerid][Gender] == 0)
    {
        PlayerGender = "Male";
	}
	else
	{
	    PlayerGender = "Female";
	}

	return PlayerGender;
}

stock WriteLog(const file[], const str[])
{
    new File:handle = fopen(file, io_append);
    if(!handle) return 0; // no Logs folder
    new line[178], year, month, day, hour, minute, second;
    getdate(year, month, day);
    gettime(hour, minute, second);
    format(line, sizeof(line), "[%02d/%02d/%d %02d:%02d:%02d] %s\r\n", day, month, year, hour, minute, second, str);
    fwrite(handle, line);
    fclose(handle);
    return 1;
}

stock AdminActionLog(const str[]) return WriteLog("Logs/Admin Actions Log.txt", str);
stock BanLog(const str[]) return WriteLog("Logs/Ban Log.txt", str);
stock ICLog(const str[]) return WriteLog("Logs/ICLog.txt", str);
stock OOCLog(const str[]) return WriteLog("Logs/OOCLog.txt", str);
stock FactionChatLog(const str[]) return WriteLog("Logs/Faction Chat Log.txt", str);
stock GangChatLog(const str[]) return WriteLog("Logs/Gang Chat Log.txt", str);
stock IsPlayerInRangeOfPlayer(Float:radius,playerid,targetid)
{
	if(IsPlayerConnected(playerid) && IsPlayerConnected(targetid))
	{
		new Float:posx, Float:posy, Float:posz;
		GetPlayerPos(playerid, posx, posy, posz);
		if(IsPlayerInRangeOfPoint(targetid,radius,posx,posy,posz))
		{
		    return 1;
  		}
	}
	return 0;
}

stock GetGangRank(playerid)
{
	new Rank[60];
    if(PlayerStat[playerid][GangID] >= 1)
    {
       if(PlayerStat[playerid][GangRank] == 1) format(Rank, sizeof(Rank), "%s", GangStat[PlayerStat[playerid][GangID]][Rank1]);
       if(PlayerStat[playerid][GangRank] == 2) format(Rank, sizeof(Rank), "%s", GangStat[PlayerStat[playerid][GangID]][Rank2]);
       if(PlayerStat[playerid][GangRank] == 3) format(Rank, sizeof(Rank), "%s", GangStat[PlayerStat[playerid][GangID]][Rank3]);
       if(PlayerStat[playerid][GangRank] == 4) format(Rank, sizeof(Rank), "%s", GangStat[PlayerStat[playerid][GangID]][Rank4]);
       if(PlayerStat[playerid][GangRank] == 5) format(Rank, sizeof(Rank), "%s", GangStat[PlayerStat[playerid][GangID]][Rank5]);
       if(PlayerStat[playerid][GangRank] == 6) format(Rank, sizeof(Rank), "%s", GangStat[PlayerStat[playerid][GangID]][Rank6]);
	}
	else
	{
	    Rank = "None";
	}
	return Rank;
}

stock SetSkin(playerid, skin)
{
    PlayerStat[playerid][LastSkin] = skin;
    SetPlayerSkin(playerid, skin);
    return 1;
}

stock SetHealth(playerid, Float: health)
{
    PlayerStat[playerid][Health] = health;
    SetPlayerHealth(playerid, health);
    return 1;
}

stock SetArmour(playerid, Float: armour)
{
    PlayerStat[playerid][Armour] = armour;
    SetPlayerArmour(playerid, armour);
    return 1;
}

stock GetGangName(playerid)
{
	new Gang[60];
    if(PlayerStat[playerid][GangID] >= 1)
    {
       format(Gang, sizeof(Gang), "%s", GangStat[PlayerStat[playerid][GangID]][GangName]);
	}
	else
	{
	    Gang = "None";
	}
	return Gang;
}

stock GetFactionName(playerid)
{
    static const names[][] = {"None", "El Quebrados Sheriff's Department", "El Quebrados Medical Department", "El Quebrados Government"};
    new name[60], faction = PlayerStat[playerid][FactionID];
    if(faction < 0 || faction >= sizeof(names)) faction = 0;
    strcat(name, names[faction]);
    return name;
}

stock GetFactionRank(playerid)
{
    static const ranks[3][6][] =
    {
        {"Cadet", "Officer", "Sergeant", "Lieutenant", "Deputy Sheriff III", "Sheriff"},
        {"Trial Doctor", "Junior Doctor", "Doctor", "Senior Doctor", "Head Doctor", "Senior Head Doctor"},
        {"City Council Employee", "City Hall Security", "City Tax Employee", "Bodyguard", "Deputy Mayor", "Mayor"}
    };
    new rank[24] = "None", faction = PlayerStat[playerid][FactionID], step = PlayerStat[playerid][FactionRank];
    if(1 <= faction <= 3 && 1 <= step <= 6)
    {
        rank[0] = '\0';
        strcat(rank, ranks[faction - 1][step - 1]);
    }
    return rank;
}
stock LoadStaticVehicles()
{
    // DMV Vehicles
	DMVCar[0] = CreateVehicle(492, -1274.6836, 2705.7974, 49.8084, 0.0000,6,1,300); // Car1
	DMVCar[1] = CreateVehicle(492, -1268.9010, 2708.9495, 49.8161, 0.0000,6,1,300); // Car2
	DMVCar[2] = CreateVehicle(492, -1263.0652, 2712.1360, 49.8067, 0.0000,6,1,300); // Car3
	DMVCar[3] = CreateVehicle(492, -1257.6036, 2715.8245, 49.8068, 0.0000,6,1,300); // Car4
	
	// PD Vehicles
	SDCar[0] = AddStaticVehicle(598,-1399.9590,2629.8613,55.5203,268.3433,141,1); // SDCar1
	SDCar[1] = AddStaticVehicle(598,-1401.1401,2635.8440,55.4478,267.8479,141,1); // SDCar2
	SDCar[2] = AddStaticVehicle(598,-1399.6370,2642.2539,55.4342,269.6583,141,1); // SDCar3
	SDCar[3] = AddStaticVehicle(598,-1400.8645,2647.7300,55.4299,273.5802,141,1); // SDCar4
	SDCar[4] = AddStaticVehicle(598,-1399.7461,2654.5640,55.4310,269.9458,141,1); // SDCar5
	SDCar[5] = AddStaticVehicle(598,-1411.6382,2658.4075,55.4144,180.6694,141,1); // SDCar6
	SDCar[6] = AddStaticVehicle(598,-1411.4790,2626.3538,55.4334,358.9143,141,1); // SDCar7
	
	AddStaticVehicleEx(598, -1356.9288, 2561.1094 ,105.4719, 0.0000, 141, 1, -1); // Police car on the roof of the class selection
	print("Static vehicles loaded.");
	return 1;
}

stock InList(vehicleid, const list[], size = sizeof(list))
{
    if(!vehicleid) return 0;
    for(new i = 0; i < size; i++)
    {
        if(vehicleid == list[i]) return 1;
    }
    return 0;
}

stock IsDMVCar(vehicleid) return InList(vehicleid, DMVCar);
stock IsSDCar(vehicleid) return InList(vehicleid, SDCar);
stock IsEMSCar(vehicleid) return InList(vehicleid, EMSCar);
stock IsGOVCar(vehicleid) return InList(vehicleid, GOVCar);

// Setting the position again cancels getting into the vehicle.
stock KeepOut(playerid, const reason[])
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    SetPlayerPos(playerid, x, y, z);
    SendClientMessage(playerid, GOLD, reason);
}

stock ShowRoutePoint(playerid, step)
{
    CP[playerid] = step + 1;
    SetPlayerCheckpoint(playerid, DrivingRoute[step][0], DrivingRoute[step][1], DrivingRoute[step][2], 5.0);
}

stock EndDrivingTest(playerid, vehicleid)
{
    DisablePlayerCheckpoint(playerid);
    LicenseTest[playerid] = 0;
    CP[playerid] = 0;
    if(vehicleid) SetVehicleToRespawn(vehicleid);
}
stock KickAll()
{
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(IsPlayerConnected(i)) Kick(i);
    }
    return 1;
}

public NewPlayerData(playerid)
{
    if(INI_Open(Accounts(playerid)))
    {
        INI_WriteInt("FullyRegistered",0);

        INI_WriteInt("Age",0);
        INI_WriteInt("Gender",0);
        INI_WriteInt("LastSkin",50);
        INI_WriteInt("Money",5000);
        INI_WriteInt("Bank",0);
        INI_WriteInt("PayMinutes",0);
        INI_WriteInt("Hospital",0);
        INI_WriteString("LastIP",PlayerStat[playerid][LastIP]);
        
        INI_WriteFloat("LastX",-1418.7278);
        INI_WriteFloat("LastY",2655.7954);
        INI_WriteFloat("LastZ",55.8359);
        INI_WriteFloat("LastA",90.4835);
        
        INI_WriteInt("GangID",PlayerStat[playerid][GangID]);
		INI_WriteInt("GangRank",PlayerStat[playerid][GangRank]);
		INI_WriteInt("FactionID",PlayerStat[playerid][FactionID]);
		INI_WriteInt("FactionRank",PlayerStat[playerid][FactionRank]);
		INI_WriteInt("CarLicense",PlayerStat[playerid][CarLic]);
		INI_WriteFloat("Health",PlayerStat[playerid][Health]);
		INI_WriteFloat("Armour",PlayerStat[playerid][Armour]);

        INI_WriteInt("AdminLevel",0);
		INI_WriteInt("Banned",0);
		INI_WriteInt("TimesKicked",0);
		INI_WriteInt("TimesBanned",0);


        INI_Save();
        INI_Close();
    }
	return 1;
}

stock SaveGang(gangid)
{
    format(GangStat[gangid][GangFile], 20, "Gangs/Gang %d.ini", gangid);
    if(INI_Open(GangStat[gangid][GangFile]))
    {

        INI_WriteString("Leader", GangStat[gangid][Leader]);
		INI_WriteString("Name", GangStat[gangid][GangName]);
		INI_WriteString("MOTD", GangStat[gangid][MOTD]);

		INI_WriteString("Rank1", GangStat[gangid][Rank1]);
		INI_WriteString("Rank2", GangStat[gangid][Rank2]);
		INI_WriteString("Rank3", GangStat[gangid][Rank3]);
		INI_WriteString("Rank4", GangStat[gangid][Rank4]);
		INI_WriteString("Rank5", GangStat[gangid][Rank5]);
		INI_WriteString("Rank6", GangStat[gangid][Rank6]);

		INI_WriteInt("Members", GangStat[gangid][Members]);

		INI_WriteInt("Color", GangStat[gangid][Color]);

		INI_Save();
		INI_Close();
    }
	return 1;
}

public SavePlayerData(playerid)
{
    // Only a player who logged in and whose account was loaded; else the file would get somebody else's data.
    if(!IsPlayerConnected(playerid) || PlayerStat[playerid][Logged] != 1 || PlayerStat[playerid][Spawned] != 1) return 1;

    if(INI_Open(Accounts(playerid)))
    {
		if(PlayerStat[playerid][FullyRegistered] == 1)
		{
            INI_WriteInt("Age",PlayerStat[playerid][Age]);
            INI_WriteInt("Gender",PlayerStat[playerid][Gender]);
            INI_WriteString("LastIP",PlayerStat[playerid][LastIP]);

            INI_WriteInt("Money",PlayerStat[playerid][Money]);
            INI_WriteInt("Bank",PlayerStat[playerid][Bank]);
            INI_WriteInt("PayMinutes",PlayerStat[playerid][PayMinutes]);
            INI_WriteInt("Hospital",PlayerStat[playerid][Dead] || PlayerStat[playerid][InHospital]);
            INI_WriteInt("LastSkin",PlayerStat[playerid][LastSkin]);

            GetPlayerPos(playerid, PlayerStat[playerid][LastX], PlayerStat[playerid][LastY], PlayerStat[playerid][LastZ]);
		    GetPlayerFacingAngle(playerid, PlayerStat[playerid][LastA]);

            INI_WriteFloat("LastX",PlayerStat[playerid][LastX]);
            INI_WriteFloat("LastY",PlayerStat[playerid][LastY]);
            INI_WriteFloat("LastZ",PlayerStat[playerid][LastZ]);
            INI_WriteFloat("LastA",PlayerStat[playerid][LastA]);
            GetPlayerHealth(playerid, PlayerStat[playerid][Health]);
            GetPlayerArmour(playerid, PlayerStat[playerid][Armour]);


            
            INI_WriteInt("GangID",PlayerStat[playerid][GangID]);
			INI_WriteInt("GangRank",PlayerStat[playerid][GangRank]);
			INI_WriteInt("FactionID",PlayerStat[playerid][FactionID]);
			INI_WriteInt("FactionRank",PlayerStat[playerid][FactionRank]);
			INI_WriteInt("CarLicense",PlayerStat[playerid][CarLic]);
			INI_WriteFloat("Health",PlayerStat[playerid][Health]);
			INI_WriteFloat("Armour",PlayerStat[playerid][Armour]);

            INI_WriteInt("FullyRegistered",PlayerStat[playerid][FullyRegistered]);

            INI_WriteInt("AdminLevel",PlayerStat[playerid][AdminLevel]);
			INI_WriteInt("Banned",PlayerStat[playerid][Banned]);
			INI_WriteInt("TimesKicked",PlayerStat[playerid][TimesKicked]);
		    INI_WriteInt("TimesBanned",PlayerStat[playerid][TimesBanned]);
            INI_Save();
            INI_Close();
        }
        else return 1;
    }
	return 1;
}

public LoadPlayerData(playerid)
{
    if(PlayerStat[playerid][Logged] == 0) return 0;
    if(INI_Open(Accounts(playerid)))
	{

        PlayerStat[playerid][Banned] = INI_ReadInt("Banned");
        PlayerStat[playerid][FullyRegistered] = INI_ReadInt("FullyRegistered");

        if(PlayerStat[playerid][Banned] == 1)
        {
		    SendClientMessage(playerid, WHITE, "You are banned from this server.");
	        Kick(playerid);
	    }

        else if(PlayerStat[playerid][FullyRegistered] == 0)
	    {
		    TogglePlayerControllable(playerid, false);

			SendClientMessage(playerid, GREY, "You are not fully registered, You must answer your gender and age.");
            ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST, "Are you a male or a female?","Male\nFemale","Next","Quit");
            SetPlayerInterior(playerid, 0);
            SetSpawn(playerid, 0, -1418.7278, 2655.7954, 55.8359, 0.0);
            SetPlayerVirtualWorld(playerid, playerid+0);
            SpawnPlayer(playerid);
            SetPlayerCameraPos(playerid, -2247.4417, -2195.0356, 82.7396);
   			SetPlayerCameraLookAt(playerid, -2246.8352, -2195.8284, 82.4949);
	    }
	    else
		{

            PlayerStat[playerid][Age] = INI_ReadInt("Age");
            PlayerStat[playerid][Gender] = INI_ReadInt("Gender");

            PlayerStat[playerid][Money] = INI_ReadInt("Money");
            PlayerStat[playerid][Bank] = INI_ReadInt("Bank");
            PlayerStat[playerid][PayMinutes] = INI_ReadInt("PayMinutes");
            PlayerStat[playerid][Dead] = INI_ReadInt("Hospital");
            PlayerStat[playerid][LastSkin] = INI_ReadInt("LastSkin");

            PlayerStat[playerid][AdminLevel] = INI_ReadInt("AdminLevel");
            PlayerStat[playerid][TimesBanned] = INI_ReadInt("TimesBanned");
            PlayerStat[playerid][TimesKicked] = INI_ReadInt("TimesKicked");
            
            PlayerStat[playerid][GangID] = INI_ReadInt("GangID");
            PlayerStat[playerid][GangRank] = INI_ReadInt("GangRank");
            PlayerStat[playerid][FactionID] = INI_ReadInt("FactionID");
            PlayerStat[playerid][FactionRank] = INI_ReadInt("FactionRank");
            PlayerStat[playerid][CarLic] = INI_ReadInt("CarLicense");
            PlayerStat[playerid][Health] = INI_ReadFloat("Health");
            PlayerStat[playerid][Armour] = INI_ReadFloat("Armour");
            
            PlayerStat[playerid][LastX] = INI_ReadFloat("LastX");
            PlayerStat[playerid][LastY] = INI_ReadFloat("LastY");
            PlayerStat[playerid][LastZ] = INI_ReadFloat("LastZ");
            PlayerStat[playerid][LastA] = INI_ReadFloat("LastA");

			SetSpawn(playerid, PlayerStat[playerid][LastSkin], PlayerStat[playerid][LastX], PlayerStat[playerid][LastY], PlayerStat[playerid][LastZ], PlayerStat[playerid][LastA]);
            SetPlayerVirtualWorld(playerid, 0);
            RestoreVitals[playerid] = true;
            SpawnPlayer(playerid);

            PlayerStat[playerid][Spawned] = 1;
            SetMoney(playerid, PlayerStat[playerid][Money]);
            SetCameraBehindPlayer(playerid);
            TogglePlayerControllable(playerid, false);
            

		}
        INI_Close();
    }
	return 1;
}

public ShowStatsForPlayer(playerid, targetid)
{
    new str[128];
	SendClientMessage(targetid, GREEN, "------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------");
	format(str, 128, "Name: %s | IP: %s | Gender: %s | Age: %d.", GetICName(playerid), PlayerStat[playerid][LastIP], GetGender(playerid), PlayerStat[playerid][Age]);
	SendClientMessage(targetid, GREY, str);
	format(str, 128, "Admin Level: %d ((%s)) | Times Kicked: %d | Times Banned: %d.", PlayerStat[playerid][AdminLevel], GetAdminRank(playerid), PlayerStat[playerid][TimesKicked], PlayerStat[playerid][TimesBanned]);
	SendClientMessage(targetid, GREY, str);
    format(str, 128, "Money $%d | Bank Account: $%d | Next Paycheck: %d min.", PlayerStat[playerid][Money], PlayerStat[playerid][Bank], PAY_MINUTES - PlayerStat[playerid][PayMinutes]);
	SendClientMessage(targetid, GREY, str);
	SendClientMessage(targetid, GREEN, "------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------");
}

public SendFactionMessage(playerid, color, const str[])
{
	new faction = PlayerStat[playerid][FactionID];
	if(!faction) return 1;
	foreach(new i : Player)
	{
		if(PlayerStat[i][FactionID] == faction) SendClientMessage(i, color, str);
	}
	FactionChatLog(str);
	return 1;
}

public LoadGangs()
{
    printf("Load Basic Roleplay Gangs.");
    for(new i = 1; i < MAX_GANGS; i++)
    {
        format(GangStat[i][GangFile], 60, "Gangs/Gang %d.ini", i);
        if(INI_Open(GangStat[i][GangFile]))
	    {
           INI_ReadString(GangStat[i][Leader],"Leader",60);
           INI_ReadString(GangStat[i][GangName],"Name",60);
           INI_ReadString(GangStat[i][MOTD],"MOTD", 128);

           INI_ReadString(GangStat[i][Rank1],"Rank1",60);
           INI_ReadString(GangStat[i][Rank2],"Rank2",60);
           INI_ReadString(GangStat[i][Rank3],"Rank3",60);
           INI_ReadString(GangStat[i][Rank4],"Rank4",60);
           INI_ReadString(GangStat[i][Rank5],"Rank5",60);
           INI_ReadString(GangStat[i][Rank6],"Rank6",60);

           GangStat[i][Members] = INI_ReadInt("Members");

           GangStat[i][Color] = INI_ReadInt("Color");

           INI_Close();
        }
    }
    printf("Gangs Loaded.");
	return 1;
}

public SendGangMessage(playerid, color, const str[])
{
	new gang = PlayerStat[playerid][GangID];
	if(!gang) return 1;
	foreach(new i : Player)
	{
		if(PlayerStat[i][GangID] == gang) SendClientMessage(i, color, str);
	}
	GangChatLog(str);
	return 1;
}
