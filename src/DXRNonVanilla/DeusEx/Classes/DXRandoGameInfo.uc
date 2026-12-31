#ifdef revision
class DXRandoGameInfo extends RevGameInfo config;
#else
class DXRandoGameInfo extends DeusExGameInfo config;
#endif
// unused in vanilla since we just hook in DeusExLevelInfo instead
// HXRando has its own custom GameInfo

var DXRando dxr;
var Inventory stolenInventory;
var AugmentationManager stolenAugs;

function DXRando GetDXR()
{
    local DeusExLevelInfo DeusExLevelInfo;

    if( dxr != None ) return dxr;
    foreach AllActors(class'DXRando', dxr) return dxr;

    foreach AllActors( Class'DeusExLevelInfo', DeusExLevelInfo )
        break;

    if (DeusExLevelInfo==None){
        //Revision ENDGAME4 has a DeusExLevelInfo already, so we can naively assume this is the vanilla map
        DeusExLevelInfo = SpawnDXLevelInfo("ENDGAME4",99,class'DXRMissionEndgame');
    }

    dxr = Spawn(class'DXRando');

    dxr.SetdxInfo(DeusExLevelInfo);
    log("GetDXR(), dxr: "$dxr, self.name);
    return dxr;
}

//To determine whether the player class is allowed in that mode or not
//Vanilla forces you to JCDentonMale if this is false
//Revision forces you to RevJCDentonMale if false
function bool ApproveClass( class<playerpawn> SpawnClass)
{
    log("DXRandoGameInfo ApproveClass "$SpawnClass);
    #ifdef hascustomplayer
    if (SpawnClass==class'#var(PlayerPawn)') return true;
    #endif
    return false;
}

event playerpawn Login(string Portal, string Options, out string Error, class<playerpawn> SpawnClass)
{
    #ifdef hascustomplayer
    SpawnClass=class'#var(PlayerPawn)'; //Force the player to the rando player class
    #endif

    return Super.Login(Portal,Options,Error,SpawnClass);
}
event InitGame( String Options, out String Error )
{
    Super.InitGame(Options, Error);

    stolenInventory = None;

    log("InitGame DXR", self.name);
    GetDXR();
}

event PostLogin(playerpawn NewPlayer)
{
    local #var(PlayerPawn) p;
    local DeusExLevelInfo dxLevelInfo;
    local bool localURLChanged;

    _PostLogin(NewPlayer);

    if( Role != ROLE_Authority ) return;

    p = #var(PlayerPawn)(NewPlayer);

    //Fix Endgame4, if that's where we are...  This could be either Revision itself or VMD2 using Revision maps
    foreach AllActors(class'DeusExLevelInfo',dxLevelInfo){break;}
    if (dxLevelInfo!=None && class'DXRMapVariants'.static.IsRevisionMaps(p) && dxLevelInfo.MapName~="ENDGAME4"){
        dxLevelInfo.MapName="ENDGAME4REV";
        localURLChanged=true;
    }

    GetDXR();
    if (localURLChanged){
        dxr.LocalURL=Caps(dxLevelInfo.MapName);
    }
    log("PostLogin("$NewPlayer$") server, dxr: "$dxr, self.name);
    dxr.PlayerLogin( p );
}

function bool PickupQuery( Pawn Other, Inventory item )
{
    local DXRLoadouts loadouts;
    local #var(PlayerPawn) player;

    player = #var(PlayerPawn)(Other);
    if(player != None && item != None) {
        loadouts = DXRLoadouts(dxr.FindModule(class'DXRLoadouts'));
        if( loadouts != None && loadouts.ban(player, item) ) {
            item.Destroy();
            return false;
        }
    }

    return Super.PickupQuery(Other, item);
}

function Killed( pawn Killer, pawn Other, name damageType )
{
    Super.Killed(Killer, Other, damageType);
    class'DXREvents'.static.AddDeath(Other, Killer, damageType);
}

function SendPlayer( PlayerPawn aPlayer, string URL )
{
    //Give back any stolen inventory or augs
    if (stolenInventory!=None){
        aPlayer.Inventory = stolenInventory;
        stolenInventory = None;
    }
    if (stolenAugs!=None){
        DeusExPlayer(aPlayer).AugmentationSystem = stolenAugs;
        stolenAugs = None;
    }

    Super.SendPlayer(aPlayer,URL);
}

#ifdef vmd
event _PostLogin(playerpawn NewPlayer)
{
    Super_PostLogin(NewPlayer);

    if (DeusExPlayer(NewPlayer) != None)
        ApplyGamemode(DeusExPlayer(NewPlayer));
}
#elseif gmdxnotae
event _PostLogin(playerpawn NewPlayer)
{
    Super_PostLogin(NewPlayer);
}
#else
event _PostLogin(playerpawn NewPlayer)
{
    Super.PostLogin(NewPlayer);
}
#endif

//
// Called after a successful login. This is the first place
// it is safe to call replicated functions on the PlayerPawn.
//
// replace the vanilla one so we can do our continuous music magic
event Super_PostLogin( playerpawn NewPlayer )
{
    local Pawn P;
    local DXRMusicPlayer m;
    local bool useDXRMusicPlayer;

    // Start player's music.
    useDXRMusicPlayer=True;

    #ifdef revision
    if (class'RevJCDentonMale'.Default.bUseRevisionSoundtrack){
        useDXRMusicPlayer=False;
    }
    #endif

    if(useDXRMusicPlayer)
        m = DXRMusicPlayer(GetDXR().LoadModule(class'DXRMusicPlayer'));// this can get called before the module is loaded
    if(m!=None)
        m.ClientSetMusic( NewPlayer, Level.Song, Level.SongSection, Level.CdTrack, MTRAN_Fade );
    else
        NewPlayer.ClientSetMusic( Level.Song, Level.SongSection, Level.CdTrack, MTRAN_Fade );

    if ( Level.NetMode != NM_Standalone )
    {
        // replicate skins
        for ( P=Level.PawnList; P!=None; P=P.NextPawn )
            if ( P.bIsPlayer && (P != NewPlayer) )
            {
                if ( P.bIsMultiSkinned )
                    NewPlayer.ClientReplicateSkins(P.MultiSkins[0], P.MultiSkins[1], P.MultiSkins[2], P.MultiSkins[3]);
                else
                    NewPlayer.ClientReplicateSkins(P.Skin);

                if ( (P.PlayerReplicationInfo != None) && P.PlayerReplicationInfo.bWaitingPlayer && P.IsA('PlayerPawn') )
                {
                    if ( NewPlayer.bIsMultiSkinned )
                        PlayerPawn(P).ClientReplicateSkins(NewPlayer.MultiSkins[0], NewPlayer.MultiSkins[1], NewPlayer.MultiSkins[2], NewPlayer.MultiSkins[3]);
                    else
                        PlayerPawn(P).ClientReplicateSkins(NewPlayer.Skin);
                }
            }
    }
}

#ifdef revision
function SetupMusic(DeusExPlayer player)
{
    local DXRando dxr;

    dxr = GetDXR();

    if (!class'MenuChoice_RandomMusic'.static.IsEnabled(dxr.flags)){
        Super.SetupMusic(player);
    }
    //Skip setting up the music if randomization is enabled.  It will happen
    //at AnyEntry
}
#endif

function DeusExLevelInfo SpawnDXLevelInfo(string mapName, int missionNum, class<MissionScript> script)
{
    local DeusExLevelInfo DeusExLevelInfo;

    if (InStr(Caps(Level.GetLocalURL()),mapName)==-1) return None; //It's not that map

    class'DeusExLevelInfo'.default.MapName = mapName;
    class'DeusExLevelInfo'.default.missionNumber = missionNum;
    class'DeusExLevelInfo'.default.Script = script;
    DeusExLevelInfo = Spawn(class'DeusExLevelInfo');

    //These defaults probably don't need to be reset, but better safe than sorry.
    class'DeusExLevelInfo'.default.MapName = "";
    class'DeusExLevelInfo'.default.missionNumber = 0;
    class'DeusExLevelInfo'.default.Script = None;

    log("SpawnDXLevelInfo() "$ self.name);

    return DeusExLevelInfo;
}

exec function ShuffleGoals()
{
    local DXRMissions missions;

    foreach AllActors(class'DXRMissions',missions)
    {
        missions.SetGlobalSeed(FRand());
        missions.ShuffleGoals();
    }
}

//A summon function for easily getting things from the rando package
exec function RSummon(string ClassName)
{
    local #var(PlayerPawn) p;

    if(instr(ClassName, ".") == -1)
        ClassName = "#var(package)." $ ClassName;

    foreach AllActors(class'#var(PlayerPawn)',p){
        p.Summon(ClassName);
    }
}

exec function FindLoc()
{
    local Inventory LocFinder;
    local #var(PlayerPawn) p;

    foreach AllActors(class'#var(PlayerPawn)',p){break;}

    LocFinder = class'DXRActorsBase'.static.GiveItem(p, class'WeaponLocFinder');
    p.PutInHand(LocFinder);
}

exec function ForceCC(string effect)
{
    local DXRCrowdControl cc;
    local string params[5];
    local #var(PlayerPawn) p;

    foreach AllActors(class'#var(PlayerPawn)',p){break;}

    cc = DXRCrowdControl(class'DXRCrowdControl'.static.Find());

    if (cc!=None && cc.link!=None && cc.link.ccEffects!=None){
        params[0]="1"; //This is usually a quantity
        cc.link.ccEffects.doCrowdControlEvent(effect,params,p.TruePlayerName,0,30);
    } else {
        p.ClientMessage("Crowd Control not active");
    }
}

//fast version of EditActor class=classname
exec function ea(Name ClassName)
{
    local string cmd;
    local Actor target;
    local Vector HitLocation, HitNormal, StartTrace, EndTrace;
    local #var(PlayerPawn) p;

    foreach AllActors(class'#var(PlayerPawn)',p){break;}

    cmd = "editactor";
    if (ClassName!=''){
       cmd = cmd $" class=" $ ClassName;
    } else {
        if (p.FrobTarget!=None){
            //"Launch" and "DeusExeModern" support this option, so give it a shot at least

            target = p.FrobTarget;
        } else {
            //Trace forward and try that
            StartTrace = p.Location;
            EndTrace = StartTrace + (Vector(p.ViewRotation) * 10000);

            // adjust for the eye height
            StartTrace.Z += p.BaseEyeHeight;
            EndTrace.Z += p.BaseEyeHeight;

            target = Trace(HitLocation, HitNormal, EndTrace, StartTrace,True);

            if (target==None){
                target=p;
            }
        }

        cmd = cmd $" Name="$target.name;
    }
    p.ConsoleCommand(cmd);
}

exec function CheatsOn()
{
    SetCheatsState(true);
}

exec function CheatsOff()
{
    SetCheatsState(false);
}

exec function FixAugHotkeys()
{
    local #var(PlayerPawn) p;

    foreach AllActors(class'#var(PlayerPawn)',p){
        class'DXRAugmentations'.static.FixAugHotkeys(p,true);
    }
}

function SetCheatsState(bool enabled)
{
    local #var(PlayerPawn) p;

    foreach AllActors(class'#var(PlayerPawn)',p){
        p.bCheatsEnabled=enabled;
        if (enabled){
            p.ClientMessage("Cheats Enabled");
        } else {
            p.ClientMessage("Cheats Disabled");
        }
    }
}

