class DXRMapVariants extends DXRBase transient;

var name EndingFlag;
var int missions[14];
var string starts[14];

static function bool MirrorMapsAvailable()
{
    local GameDirectory mapDir;
    local bool ret;
    local int mapIndex;
    local String mapFileName;
    local vector v;

    // Create our Map Directory class
    mapDir = new(None) Class'GameDirectory';
    mapDir.SetDirType(mapDir.EGameDirectoryTypes.GD_Maps);
    mapDir.GetGameDirectory();

    for( mapIndex=0; mapIndex<mapDir.GetDirCount(); mapIndex++)
    {
        mapFileName = mapDir.GetDirFilename(mapIndex);
        v = GetCoordsMult(mapFileName);
        if(v.X<0 || v.Y<0) {
            ret = true;
            break;
        }
    }

    CriticalDelete( mapDir );
    mapDir = None;
    return ret;
}

static function bool _MapIsNormal(vector coordsMult)
{
    return coordsMult.X==1 && coordsMult.Y==1 && coordsMult.Z==1;
}

static function bool _MapIsMirrored(vector coordsMult)
{
    return coordsMult.X==-1 && coordsMult.Y==1 && coordsMult.Z==1;
}

static function bool MapIsNormal(string map)
{
    return _MapIsNormal(GetCoordsMult(map));
}

static function bool MapIsMirrored(string map)
{
    return _MapIsMirrored(GetCoordsMult(map));
}

static function string GetVariantName(string map)
{
    local vector coordsMult;

    coordsMult = GetCoordsMult(map);

    if (_MapIsNormal(coordsMult)) {
        return ""; //Normal
    } else if (_MapIsMirrored(coordsMult)) {
        return "Mirrored";
    }

    return coordsMult.X$","$coordsMult.Y$","$coordsMult.Z;
}

static function Texture GetTeleporterTexture(string map)
{
    local vector coordsMult;

    map = GetPureTeleporterMapName(map); //Strip off the teleporter destinations

    coordsMult = GetCoordsMult(map);

    if (_MapIsNormal(coordsMult)) {
        return Texture'S_TeleportRight'; //This is basically just a touched up version of the vanilla texture
    } else if (_MapIsMirrored(coordsMult)) {
        return Texture'S_TeleportLeft';
    }

    //Default to "The right way"
    return Texture'S_TeleportRight'; //This is basically just a touched up version of the vanilla texture
}

static function vector GetCoordsMult(string map)
{// DXRBase calls this in Init
    local vector v;
    local float f[3];
    local int a, b;
    local string s;

    b = Len(map);
    for(a=0; a <3 && b != -1; a++) {
        b = FindLast(Left(map, b), "_");
        if(b==-1) break;
        s = Mid(map, b+1);
        f[a] = float(s);
        if(f[a] ~= 0) break;
    }
    if(a==3) {
        v.X = f[2];
        v.Y = f[1];
        v.Z = f[0];
        return v;
    }

    return vect(1,1,1);
}

//Remove teleporter destinations or anything weird at the end of the map name
static function string GetPureTeleporterMapName(string mapName)
{
    local string mapNameOnly;
    local int pos;

    pos = InStr(mapName,".dx");
    if (pos!=-1){
        //".dx" in map name, so just get what's left of that
        return Left(mapName, pos);
    }

    pos = InStr(mapName,"#");
    if (pos!=-1){
        //"#" in map name, so just get what's left of that
        return Left(mapName, pos);
    }

    return mapName;
}

static function string GetMapPostfix(vector v)
{
    local string s;
    if(v.X!=1 || v.Y!=1 || v.Z!=1) {
        s = "_" $ TrimTrailingZeros(v.X);
        s = s $ "_" $ TrimTrailingZeros(v.Y);
        s = s $ "_" $ TrimTrailingZeros(v.Z);
    }
    return s;
}

static function string CleanupMapName(string mapName)
{// do this when entering a level, called by DXRBacktracking LevelInit
    local vector v;
    local string s, ret;
    v = GetCoordsMult(mapName);
    s = GetMapPostfix(v);
    ret = ReplaceText(mapName, s, "");
    //log("CleanupMapName ReplaceText("$mapName$", "$s$", \"\") == "$ret, 'DXRMapVariants');
    return ret;
}

static function string GetDirtyMapName(string map, vector v)
{
    local string post;
    post = GetMapPostfix(v);
    if(InStr(map, post) == -1)
        return map $ post;
    return map;
}


static function bool IsRevisionMaps(#var(PlayerPawn) player, optional Bool init)
{
#ifdef revision
    local RevMenuChoice_Maps mapMenu;
    local Bool rc;
    local int ver;
    local DXRando dxr;

    dxr = class'DXRando'.default.dxr;

    if (init){
        mapMenu = new(None) class'RevMenuChoice_Maps';
        mapMenu.player = player;
        mapMenu.LoadSetting();

        //Check to see if Revision is using Revision or Vanilla maps...
        ver = mapMenu.GetValue();
        if (ver==0){
            //0 = Vanilla
            rc = False;
        } else {
            //1 = original Revision maps
            //2 = "Echelon" Revision maps
            rc = True;
        }
        dxr.RevisionMapsVersion = ver; //Save the version of the maps being used for later reference
        CriticalDelete(mapMenu);
        //player.ClientMessage("RevisionMapsInit: "$rc);
    } else {
        rc = dxr.RevisionMaps;
        //player.ClientMessage("RevisionMapsCache: "$rc);
    }
    return rc;
#elseif vmd2
    return class'DeusEx.VMDStaticFunctions'.Static.GetIntendedMapStyle(player)==1;
#else
    return False;
#endif
}

static function int RevisionMapVersion(#var(PlayerPawn) player)
{
#ifdef revision
    local DXRando dxr;

    dxr = class'DXRando'.default.dxr;

    //This should have been initialized in the init version of IsRevisionMaps above
    return dxr.RevisionMapsVersion;
#elseif vmd2
    if (class'DeusEx.VMDStaticFunctions'.Static.GetIntendedMapStyle(player)==1){
        return 1;
    }
    return 0;
#else
    return 0;
#endif
}

//GMDX maps are basically vanilla, but there are some tweaks that sometimes matter
static function bool IsGMDXMaps(#var(PlayerPawn) player)
{
    if("#var(vanillamaps)"=="2") return true; //vanillamaps 2 is GMDX.  Still basically vanilla, but different
    //if(#defined(vmd2)) return false; //Maybe it would support them one day?
    return false;
}

static function bool IsVanillaMaps(#var(PlayerPawn) player)
{
#ifdef vmd2
    return class'DeusEx.VMDStaticFunctions'.Static.GetIntendedMapStyle(player)==0;
#endif
    if(#defined(vanillamaps)) return true;
    if(#defined(revision)) return !IsRevisionMaps(player);
    return false;
}

static function int GetNumMaps(#var(PlayerPawn) player)
{
    if(IsRevisionMaps(player)){
        return 76;
    } else {
        return 72;
    }
}

static function int GetNumAugCans(#var(PlayerPawn) player)
{
    if(#defined(gmdx) || IsRevisionMaps(player)){
        return 21;
    } else {
        return 20;
    }
}

static function int GetNumAugUpgrades(#var(PlayerPawn) player)
{
    if(IsRevisionMaps(player)){
        return 24; //Kind of in-between reality - 19 total loose (2 extra underground in graveyard, 1 extra in A51 Final, some extras at lower difficulty, less on higher), 9 in corpses and containers
    } else if (#defined(gmdx)){
        return 21; //17 loose (2 are "overdrive", but one is inaccessible), 5 in containers and corpses.
    } else {
        return 17; //13 loose, 4 in corpses
    }
}

function int GetMirrorMapsSetting()
{
#ifndef injections
    return -1; //Ignore the mirroredmaps setting, since we don't support them without injections
#endif
    return dxr.flags.mirroredmaps;
}

function string GetEnding()
{
    switch (dxr.flagbase.GetInt(EndingFlag)) {
        case 1:
            return "99_ENDGAME1";
        case 2:
            return "99_ENDGAME2";
        case 3:
            return "99_ENDGAME3";
        default:
            return "99_ENDGAME4";
    }
}

function CheckConfig()
{
    local int i, slot, tempi, len;
    local float totalMinutes, minMinutes;
    local string temp;

    Super.CheckConfig();

    if (dxr.flags.moresettings.shuffle_missions == 0) {
        return;
    }

    SetGlobalSeedNew("SpeedrunShuffle maps");

    len = ArrayCount(starts)-1;
    if(dxr.flags.moresettings.entrance_rando > 0) { // entrance rando combines 10+11 and 12+14
        starts[9] = starts[10];
        starts[10] = starts[12];

        missions[9] = missions[10];
        missions[10] = missions[12];

        len -= 2;
    }
    for(i=len-1; i>0; i--) {
        slot = rng(i+1);

        temp = starts[i];
        starts[i] = starts[slot];
        starts[slot] = temp;

        tempi = missions[i];
        missions[i] = missions[slot];
        missions[slot] = tempi;
    }
    if(dxr.flags.moresettings.shuffle_missions < 13 && dxr.flags.moresettings.shuffle_missions > 0) {
        len = dxr.flags.moresettings.shuffle_missions; // use number of missions instead of estimated duration
    }
    else if(dxr.flags.moresettings.shuffle_missions > 0) {
        minMinutes = dxr.flags.moresettings.shuffle_missions * 0.85; // duration in minutes
        for(i=0; i<len; i++) {
            if(totalMinutes >= minMinutes) {
                len = i;
                break;
            }
            totalMinutes += GetMissionParTimeMinutes(missions[i], i);
        }
    }
    starts[len] = GetEnding();
    missions[len] = 99;
    if(dxr.flags.moresettings.shuffle_missions > 0) {
        for(i=0; i<len+1; i++) {
            l("speedshuffle " $ i @ starts[i]);
        }
    }
}

function int GetMissionParTimeMinutes(int mission, int index, optional bool display) {
    local float mult;
    if(index == 0) mult = 1.2;
    else if(index > 3) mult = 0.9;
    else mult = 1;

    switch(mission) {
        case 1:  return 8 * mult;
        case 3:  return 12 * mult;
        case 6:  // Hong Kong is weird, it takes a long time but loads you up for future missions
            if(display) return 17 * mult;
            return 16 * mult;
        case 8:  return 3 * mult;
        case 9:  return 13 * mult;
        case 10: return 7 * mult;
        case 14: return 18 * mult;
        case 15: return 15 * mult;
    }
    return 9 * mult;
}

simulated function FirstEntry()
{
    local Teleporter t;
    local MapExit me;
    local string s;
    local int i;
    local bool isStartMap;

    s = CleanupMapName(dxr.dxInfo.mapName);
    dxr.dxInfo.mapName = GetDirtyMapName(s, coords_mult);

    foreach AllActors(class'Teleporter', t) {
        t.URL = VaryURL(t.URL);
        t.Texture = class'DXRMapVariants'.static.GetTeleporterTexture(t.URL);
    }
    foreach AllActors(class'MapExit', me) {
        me.DestMap = VaryURL(me.DestMap);
        //me.Texture = class'DXRMapVariants'.static.GetTeleporterTexture(me.DestMap);
    }

    if(dxr.flags.moresettings.shuffle_missions > 0) {
        for(i=0; i<ArrayCount(starts); i++) {
            if(dxr.localURL ~= starts[i]) {
                isStartMap = true; // only if we're in a starting map
                break;
            }
        }
        if(dxr.dxInfo.MissionNumber != 4 && dxr.flagbase.GetInt('Rando_lastmission')==4) {
            class'DXRPlayerStats'.static.PartialHeal(player(), dxr.flags.settings.health);
        }
    }
    if(isStartMap) { // for speedrun shuffle mode, do these things when entering these missions
        dxr.flagbase.DeleteFlag('MS_DL_Played', FLAG_Bool); //commonly used flag
        if(dxr.dxInfo.MissionNumber == 1 || dxr.dxInfo.MissionNumber == 3 || dxr.dxInfo.MissionNumber == 4) {
            BackupFlag('JosephManderley_Dead', FLAG_Bool);
            BackupFlag('JosephManderley_Unconscious', FLAG_Bool);
            BackupFlag('PaulDenton_Dead', FLAG_Bool);
            BackupFlag('PaulDenton_Unconscious', FLAG_Bool);
        } else {
            RestoreFlag('JosephManderley_Dead', FLAG_Bool);
            RestoreFlag('JosephManderley_Unconscious', FLAG_Bool);
            RestoreFlag('PaulDenton_Dead', FLAG_Bool);
            RestoreFlag('PaulDenton_Unconscious', FLAG_Bool);
        }
        if(dxr.dxInfo.MissionNumber == 4) {
            BackupFlag('GuntherHermann_Dead', FLAG_Bool);
            BackupFlag('GuntherHermann_Unconscious', FLAG_Bool);
        } else {
            RestoreFlag('GuntherHermann_Dead', FLAG_Bool);
            RestoreFlag('GuntherHermann_Unconscious', FLAG_Bool);
        }
        if(dxr.dxInfo.MissionNumber == 3) {
            BackupFlag('WaltonSimons_Dead', FLAG_Bool);
            BackupFlag('WaltonSimons_Unconscious', FLAG_Bool);
            dxr.flagbase.DeleteFlag('JuanLebedev_Dead', FLAG_Bool);
            dxr.flagbase.DeleteFlag('JuanLebedev_Unconscious', FLAG_Bool);
        } else {
            RestoreFlag('WaltonSimons_Dead', FLAG_Bool);
            RestoreFlag('WaltonSimons_Unconscious', FLAG_Bool);
        }
        if(dxr.dxInfo.MissionNumber == 9 || dxr.dxInfo.MissionNumber == 14) {
            dxr.flagbase.DeleteFlag('MS_UnhideHelicopter', FLAG_Bool);
        }
        if(dxr.dxInfo.MissionNumber == 6 || dxr.dxInfo.MissionNumber ==  10 || dxr.dxInfo.MissionNumber == 15) {
            dxr.flagbase.DeleteFlag('MS_CommandosUnhidden', FLAG_Bool);
        }
    }
}

simulated function AnyEntry()
{
    l(GetURLMap() @ coords_mult);
}

static function int SplitMapName(string url)
{
    local int i, t;

    i = Len(url);
    if(i==0) return 0;

    t = InStr(url, "?");
    if(t != -1 && t < i)
        i = t;
    t = InStr(url, "#");
    if(t != -1 && t < i)
        i = t;
    t = InStr(url, ".");
    if(t != -1 && t < i)
        i = t;

    return i;
}

function string VaryURL(string url)
{
    local string map, after;
    local int speedShuffled; // can't do out bool params
    local int i;

    i = SplitMapName(url);
    map = Left(url, i);
    after = Mid(url, i);
    l("VaryURL url=="$url$", map=="$map$", after=="$after);
    map = VaryMap(map, speedShuffled);
    if(speedShuffled==1 && after!="") after = "#";
    l("VaryURL newmap=="$map$", after=="$after$", speedShuffled == "$speedShuffled);
    return map $ after;
}

function string VaryMap(string map, optional out int speedShuffled)
{
    local int chance, i;
    local bool isStartMap;
    local string nextMap;
    map = CleanupMapName(map);

    switch (map){
        case "DX":
        case "DXONLY":
            //Never go to the mirrored versions of the intro screen
            //It's unnecessary, and the camera rotation is messed up
            return map;
    }

    if(dxr.flags.moresettings.shuffle_missions > 0) {
        for(i=0; i<ArrayCount(starts); i++) {
            if(missions[i] == dxr.dxInfo.MissionNumber) nextMap = starts[i+1];
            if(map ~= default.starts[i] && dxr.dxInfo.MissionNumber != default.missions[i]) isStartMap = true; // only if this teleporter is going to a starting map
            if(Left(map, 3) == "99_") isStartMap = true; // the start maps for mission 99...
        }
        if(isStartMap) {
            if(dxr.dxInfo.MissionNumber == 98) nextMap = starts[0]; // coming from the intro
            if(nextMap != "") {
                if(Left(map, 3) != "99_" || Left(nextMap, 3) != "99_") map = nextMap; // don't change a 99_ map to 99_ENDGAME4
                speedShuffled = 1;
            }
        }
    }

    chance = GetMirrorMapsSetting();
    SetGlobalSeed( "VaryURL " $ Caps(map) );
    if(chance_single(chance))
        return map $"_-1_1_1";
    return map;
}

static function int MissionNumFromMapName(string mapname)
{
    local string num,underscore;

    num = Left(mapname,2);
    underscore = Mid(mapname,2,1);

    if (underscore!="_") return -1;

    return int(num);
}

function TestCoords(string mapName, string map, float x, float y, float z)
{
    local vector v;
    v = GetCoordsMult(map);
    testfloat(v.X, x, map $ " X");
    testfloat(v.Y, y, map $ " Y");
    testfloat(v.Z, z, map $ " Z");

    teststring(CleanupMapName(map), mapName, "CleanupMapName "$mapName);
}

function ExtendedTests()
{
    local vector v;
    local int oldmirroredmaps;
    v = GetCoordsMult(GetURLMap());
    l(GetURLMap() @ v);

    TestCoords("02_NYC_BatteryPark.dx", "02_NYC_BatteryPark_-1_1_1.dx", -1, 1, 1);
    TestCoords("02_NYC_BatteryPark#tele", "02_NYC_BatteryPark_-1_1_1#tele", -1, 1, 1);
    TestCoords("DX.dx", "DX.dx", 1,1,1);
    TestCoords("02_NYC_BatteryPark.dx", "02_NYC_BatteryPark.dx", 1,1,1);
    TestCoords("02_NYC_BatteryPark_Test.dx", "02_NYC_BatteryPark_Test.dx", 1,1,1);
    TestCoords("02_NYC_BatteryPark.dx", "02_NYC_BatteryPark_1_2_1.dx", 1,2,1);
    TestCoords("02_NYC_BatteryPark.dx", "02_NYC_BatteryPark_0.1_1.2_-1.3.dx", 0.1, 1.2, -1.3);

    #ifdef injections
    oldmirroredmaps = dxr.flags.mirroredmaps;
    dxr.flags.mirroredmaps = 100;
    teststring(VaryURL("test#"), "test_-1_1_1#", "VaryURL 1");
    teststring(VaryURL("test#tele"), "test_-1_1_1#tele", "VaryURL 2");
    teststring(VaryURL("test"), "test_-1_1_1", "VaryURL 3");
    teststring(VaryURL("test.dx"), "test_-1_1_1.dx", "VaryURL 4");
    teststring(VaryURL("test?query=param"), "test_-1_1_1?query=param", "VaryURL 5");

    //DX and DXONLY shouldn't ever return mirrored versions
    teststring(VaryURL("DX.dx"), "DX.dx", "VaryURL 6");
    teststring(VaryURL("DX"), "DX", "VaryURL 7");
    teststring(VaryURL("DXOnly.dx"), "DXOnly.dx", "VaryURL 8");
    teststring(VaryURL("DXOnly"), "DXOnly", "VaryURL 9");
    dxr.flags.mirroredmaps = oldmirroredmaps;
    #endif

    testint(MissionNumFromMapName("99_Test"),99,"mission number test 99_Test");
    testint(MissionNumFromMapName("99Test"),-1,"mission number test 99Test");
    testint(MissionNumFromMapName("DX.dx"),-1,"mission number test DX.dx");
    testint(MissionNumFromMapName("02_NYC_BatteryPark"),2,"mission number test 02_NYC_BatteryPark");
    testint(MissionNumFromMapName("10_Paris_Chateau_-1_1_1"),10,"mission number test 10_Paris_Chateau_-1_1_1");
    testint(MissionNumFromMapName("14_OceanLab_UC"),14,"mission number test 14_OceanLab_UC");
    testint(MissionNumFromMapName("99_Endgame4"),99,"mission number test 99_Endgame4");
    testint(MissionNumFromMapName("DXOnly"),-1,"mission number test DXOnly");
    testint(MissionNumFromMapName("DXMP_Area51Bunker"),-1,"mission number test DXMP_Area51Bunker");
}

defaultproperties
{
    EndingFlag=DXRando_Ending

    starts(0)="01_NYC_UNATCOIsland"
    starts(1)="02_NYC_BatteryPark"
    starts(2)="03_NYC_UNATCOIsland"
    starts(3)="04_NYC_UNATCOIsland"
    starts(4)="05_NYC_UNATCOMJ12lab"
    starts(5)="06_HongKong_Helibase"
    starts(6)="08_NYC_Street"
    starts(7)="09_NYC_Dockyard"
    starts(8)="10_Paris_Catacombs"
    starts(9)="11_Paris_Cathedral"
    starts(10)="12_Vandenberg_Cmd"
    starts(11)="14_Vandenberg_Sub"
    starts(12)="15_Area51_Bunker"
    missions(0)=1
    missions(1)=2
    missions(2)=3
    missions(3)=4
    missions(4)=5
    missions(5)=6
    missions(6)=8
    missions(7)=9
    missions(8)=10
    missions(9)=11
    missions(10)=12
    missions(11)=14
    missions(12)=15
    missions(13)=99
}
