class DXRFixup expands DXRActorsBase transient config(DXRando);

var config float FovWeaponMult;
var() config int maxFireFrameRate;
var() config int maxWetFrameRate;

struct DecorationsOverwrite {
    var string type;
    var bool bInvincible;
    var int HitPoints;
    var int minDamageThreshold;
    var bool bFlammable;
    var float Flammability; // how long does the object burn?
    var bool bExplosive;
    var int explosionDamage;
    var float explosionRadius;
    var bool bPushable;
};

var DecorationsOverwrite DecorationsOverwrites[16];
var class<DeusExDecoration> DecorationsOverwritesClasses[16];

struct AddDatacube {
    var string text;
    var vector location;// 0,0,0 for random
    var class<DataVaultImage> imageClass;
    var rotator rotation;
    var string plaintextTag;
    // spawned in PreFirstEntry, so if you set a location then it will be moved according to the logic of DXRPasswords
};
var AddDatacube add_datacubes[32];

static function class<DXRBase> GetModuleToLoad(DXRando dxr, class<DXRBase> request)
{
    switch(dxr.dxInfo.missionNumber) {
    case 0:
        return class'DXRFixupM00';
    case 1:
        return class'DXRFixupM01';
    case 2:
        return class'DXRFixupM02';
    case 3:
        return class'DXRFixupM03';
    case 4:
        return class'DXRFixupM04';
    case 5:
        return class'DXRFixupM05';
    case 6:
        return class'DXRFixupM06';
    case 8:
        return class'DXRFixupM08';
    case 9:
        return class'DXRFixupM09';
    case 10:
    case 11:
        return class'DXRFixupParis';
    case 12:
    case 14:
        return class'DXRFixupVandenberg';
    case 15:
        return class'DXRFixupM15';
    case 98:
        return class'DXRFixupIntro';
    }
    return request;
}

function CheckConfig()
{
    local int i;
    local class<DeusExDecoration> c;

    i=0;
    if(!dxr.flags.IsZeroRando()) {
        DecorationsOverwrites[i].type = "CrateUnbreakableLarge";
        DecorationsOverwrites[i].bInvincible = false;
        DecorationsOverwrites[i].HitPoints = 500;
        DecorationsOverwrites[i].minDamageThreshold = 0;
        c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
        DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
        DecorationsOverwrites[i].Flammability = c.default.Flammability;
        DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
        DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
        DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
        DecorationsOverwrites[i].bPushable = c.default.bPushable;
        i++;

        DecorationsOverwrites[i].type = "CrateUnbreakableMed";
        DecorationsOverwrites[i].bInvincible = false;
        DecorationsOverwrites[i].HitPoints = 500;
        DecorationsOverwrites[i].minDamageThreshold = 0;
        c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
        DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
        DecorationsOverwrites[i].Flammability = c.default.Flammability;
        DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
        DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
        DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
        DecorationsOverwrites[i].bPushable = c.default.bPushable;
        i++;

        DecorationsOverwrites[i].type = "BarrelVirus";
        DecorationsOverwrites[i].bInvincible = false;
        DecorationsOverwrites[i].HitPoints = 100;
        DecorationsOverwrites[i].minDamageThreshold = 0;
        c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
        DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
        DecorationsOverwrites[i].Flammability = c.default.Flammability;
        DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
        DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
        DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
        DecorationsOverwrites[i].bPushable = c.default.bPushable;
        i++;
    }

    DecorationsOverwrites[i].type = "BarrelFire";
    DecorationsOverwrites[i].bInvincible = false;
    DecorationsOverwrites[i].HitPoints = 50;
    DecorationsOverwrites[i].minDamageThreshold = 0;
    c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
    DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
    DecorationsOverwrites[i].Flammability = c.default.Flammability;
    DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
    DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
    DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
    DecorationsOverwrites[i].bPushable = c.default.bPushable;
    i++;

    DecorationsOverwrites[i].type = "CigaretteMachine";
    DecorationsOverwrites[i].bInvincible = false;
    DecorationsOverwrites[i].HitPoints = 100;
    DecorationsOverwrites[i].minDamageThreshold = 0;
    c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
    DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
    DecorationsOverwrites[i].Flammability = c.default.Flammability;
    DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
    DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
    DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
    DecorationsOverwrites[i].bPushable = c.default.bPushable;
    i++;

    DecorationsOverwrites[i].type = "ShopLight";
    DecorationsOverwrites[i].bInvincible = false;
    c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
    DecorationsOverwrites[i].HitPoints = c.default.HitPoints;
    DecorationsOverwrites[i].minDamageThreshold = c.default.minDamageThreshold;
    DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
    DecorationsOverwrites[i].Flammability = c.default.Flammability;
    DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
    DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
    DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
    DecorationsOverwrites[i].bPushable = c.default.bPushable;
    i++;

    DecorationsOverwrites[i].type = "HangingShopLight";
    DecorationsOverwrites[i].bInvincible = false;
    c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
    DecorationsOverwrites[i].HitPoints = c.default.HitPoints;
    DecorationsOverwrites[i].minDamageThreshold = c.default.minDamageThreshold;
    DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
    DecorationsOverwrites[i].Flammability = c.default.Flammability;
    DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
    DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
    DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
    DecorationsOverwrites[i].bPushable = c.default.bPushable;
    i++;

    DecorationsOverwrites[i].type = "HKMarketLight";
    DecorationsOverwrites[i].bInvincible = false;
    c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
    DecorationsOverwrites[i].HitPoints = c.default.HitPoints;
    DecorationsOverwrites[i].minDamageThreshold = c.default.minDamageThreshold;
    DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
    DecorationsOverwrites[i].Flammability = c.default.Flammability;
    DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
    DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
    DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
    DecorationsOverwrites[i].bPushable = c.default.bPushable;
    i++;

    DecorationsOverwrites[i].type = "Buoy";
    DecorationsOverwrites[i].bInvincible = false;
    c = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
    DecorationsOverwrites[i].HitPoints = c.default.HitPoints;
    DecorationsOverwrites[i].minDamageThreshold = c.default.minDamageThreshold;
    DecorationsOverwrites[i].bFlammable = c.default.bFlammable;
    DecorationsOverwrites[i].Flammability = c.default.Flammability;
    DecorationsOverwrites[i].bExplosive = c.default.bExplosive;
    DecorationsOverwrites[i].explosionDamage = c.default.explosionDamage;
    DecorationsOverwrites[i].explosionRadius = c.default.explosionRadius;
    DecorationsOverwrites[i].bPushable = c.default.bPushable;
    i++;

    Super.CheckConfig();

    for(i=0; i<ArrayCount(DecorationsOverwrites); i++) {
        if( DecorationsOverwrites[i].type == "" ) continue;
        DecorationsOverwritesClasses[i] = class<DeusExDecoration>(GetClassFromString(DecorationsOverwrites[i].type, class'DeusExDecoration'));
    }
}

function PreFirstEntry()
{
    local #var(prefix)Lamp lmp;

    Super.PreFirstEntry();
    l( "mission " $ dxr.dxInfo.missionNumber @ dxr.localURL$" PreFirstEntry()");

    class'DXRMapReentryInfo'.static.TickEntry(self);

    SetSeed( "DXRFixup PreFirstEntry" );

    TriggerDebug();

    OverwriteDecorations(true);
    FixFlagTriggers();
    FixBeamLaserTriggers();
    FixAutoTurrets();
    FixAlarmUnits();
    SpawnDatacubes();
    FixHolograms();
    FixShowers();
    MakeRobotWeaponsNative();
    FixWeaponEnviroEffective();
    RemoveUnneccesaryFloating();
#ifdef gmdx
    FixGMDXObjects();
#endif

#ifdef vanilla
    if (class'MenuChoice_AutoLamps'.static.IsEnabled()) {
        foreach AllActors(class'#var(prefix)Lamp', lmp) {
            lmp.InitLight();
        }
        SetAllLampsState(true, true, true);
    }
#endif

    SetSeed( "DXRFixup PreFirstEntry missions" );
    if(#defined(mapfixes))
        PreFirstEntryMapFixes();
}

function ReEntry(bool IsTravel)
{
    Super.ReEntry(IsTravel);
    if(IsTravel) class'DXRMapReentryInfo'.static.TickEntry(self);
    OverwriteDecorations(false);
}

function PostFirstEntry()
{
    Super.PostFirstEntry();

    CleanupPlaceholders();

    AdjustBookColours();

    SetSeed( "DXRFixup PostFirstEntry missions" );
    if(#defined(mapfixes))
        PostFirstEntryMapFixes();

    FixMoverEncroachTypes();

    FixStandingDancingBlockages();

    FixAttachedParticleGenerators();

    NudgeItemsUnderOthers();

    FixGMDXGrenadiers();

    TrimDebugBoxes();
}

function AnyEntry()
{
    local #var(prefix)Vehicles v;
    local #var(prefix)Button1 b;
    Super.AnyEntry();
    l( "mission " $ dxr.dxInfo.missionNumber @ dxr.localURL$" AnyEntry()");

    SetSeed( "DXRFixup AnyEntry" );

    FixSamCarter();
    FixCleanerBot();
    FixRevisionJock();
    FixRevisionDecorativeInventory();
    FixInvalidBindNames();
    ScaleZoneDamage();
    SetSeed( "DXRFixup AnyEntry missions" );
    if(#defined(mapfixes))
        AnyEntryMapFixes();

    FixAmmoShurikenName();

    SetSeed( "DXRFixup AllAnyEntry" );
    AllAnyEntry();
    FixFOV();
    ChangeConsoleFont();
    ApplyGameVolumeLevels(); //Sometimes the volume levels don't get applied properly, I think?

    foreach AllActors(class'#var(prefix)Button1', b) {
        if(b.CollisionRadius <3 && b.CollisionHeight <3)
            b.SetCollisionSize(3, 3);
    }
    foreach AllActors(class'#var(prefix)Vehicles', v) {
        if(#var(prefix)BlackHelicopter(v) == None && #var(prefix)AttackHelicopter(v) == None)
            continue;
        if(v.CollisionRadius > 360)
            v.SetCollisionSize(360, v.CollisionHeight);
    }

    ShowTeleporters();

    if (dxr.flags.moresettings.empty_medbots > 0) { // this change isn't helpful until the next map reads from the defaults, but that's ok because we run this in the intro too
        class'AugmentationCannister'.default.MustBeUsedOn = "Can only be installed with the help of a MedBot or AugBot.";
    } else {
        class'AugmentationCannister'.default.MustBeUsedOn = "Can only be installed with the help of a MedBot.";
    }
}

function TriggerDebug()
{
    if ('#var(TriggerDebug)'=='' || '#var(TriggerDebug)'=='None') return;

    Player().ClientMessage("Trigger debug enabled for #var(TriggerDebug)");

    Spawn(class'DXRLogTrigger',,'#var(TriggerDebug)');
}

function bool IsManWhoWasThursday(name TextTag)
{
    switch(TextTag)
    {
        case '02_Book05': //M02 Hotel/Underground - Closed
        case '03_Book05': //M03 Airfield Helibase - Closed
        case '04_Book05': //M04 Hotel - Closed
        case '10_Book03': //M10 Pre-Catacombs ("Entrance" in Revision) - Closed
        case '12_Book02': //M12 Cmd - Open
        case '14_Book04': //M14 OceanLab Lab - Closed
        case '15_Book02': //M15 Area 51 Final - Open (Swapped from a Jacob's Shadow book)
            return true;
    }
    return false;
}

function bool IsJacobsShadow(name TextTag)
{
    switch(TextTag)
    {
        case '02_Book03': //M02 Underground - Closed
        case '03_Book04': //M03 Airfield Helibase - Closed
        case '04_Book03': //M04 Hotel - Closed
        case '06_Book03': //M06 Market - Closed
        case '09_Book02': //M09 Ship Below - Open
        case '10_Book02': //M10 Chateau - Closed
        case '12_Book01': //M12 Cmd/Computer - Open
        case '15_Book01': //M15 Bunker/Entrance - Open
            return true;
    }
    return false;
}

function AdjustBookColours()
{
    local #var(prefix)BookOpen bo;
    local #var(prefix)BookClosed bc;
    local bool enable;

    enable = class'MenuChoice_GoalTextures'.static.BookColoursShouldChange();

    foreach AllActors(class'#var(prefix)BookOpen',bo){
        if (enable){
            if (IsManWhoWasThursday(bo.TextTag)){
                bo.Multiskins[0]=Texture'BookOpenTex1Red';
            } else if (IsJacobsShadow(bo.TextTag)){
                bo.Multiskins[0]=Texture'BookOpenTex1Purple';
            }
        } else {
            bo.Multiskins[0]=bo.Default.Multiskins[0];
        }
    }

    foreach AllActors(class'#var(prefix)BookClosed',bc){
        if (enable){
            if (IsManWhoWasThursday(bc.TextTag)){
                bc.Multiskins[0]=Texture'BookClosedTex1Red';
            } else if (IsJacobsShadow(bc.TextTag)){
                bc.Multiskins[0]=Texture'BookClosedTex1Purple';
            }
        } else {
            bc.Multiskins[0]=bc.Default.Multiskins[0];
        }
    }

}

function NudgeItemsUnderOthers()
{
    local #var(prefix)Containers c;

    foreach AllActors(class'#var(prefix)Containers',c){
        NudgeOutOfOverlap(c);
    }
}

// convert horizontal FOV (deg) -> vertical FOV (deg) for an aspect ratio
function float H2V(float hdeg, float asp)
{
    local float hrad, vrad;
    hrad = hdeg * 3.14159265 / 180.0;
    vrad = 2.0 * ATan( Tan(hrad * 0.5) / asp );
    return vrad * 180.0 / 3.14159265;
}

function float GetRatio()
{
	local int resX;
	local int resWidth, resHeight;
	local string CurrentRes;

	CurrentRes   = player().ConsoleCommand("GetCurrentRes");

	resX      = InStr(CurrentRes,"x");
	resWidth  = int(Left(CurrentRes, resX));
    resHeight = int(Mid(CurrentRes, resX+1));

    l(CurrentRes $ " ratio == " $ (float(resWidth) / float(resHeight)) @ Left(CurrentRes, resX) @ Mid(CurrentRes, resX+1));

    if(resWidth<1 || resHeight<1) return 1.777;

	return float(resWidth) / float(resHeight);
}


function FixFOV()
{
    local vector v;
    local float n, w, ratio;// narrow and wide multipliers
    local Lockpick lp;
    local Multitool mt;
    local NanoKeyRing nkr;

    if(!#defined(vanilla)) return; // would need to check the defaults in other mods

    ratio = 1.777; // 16:9
    if(player()!=None) {
        ratio = GetRatio();
    }

    w = H2V(class'Human'.default.DefaultFOV, ratio);

    w = (w - 46.710377) / (88.532219 - 46.710377); // interopolate from 75 degrees to 120 degrees
    w = FClamp(w, 0, 1);
    w *= FovWeaponMult;
    n = 1.0 - w;

    // interpolate between 75 FOV and 120 FOV, multiply vanilla values by n and wide FOV values by w
    // wide values provided by Tundoori https://discord.com/channels/823629359931195394/823629360929046530/1282526555536625778
    // X is distance from camera, Y is left/right, Z is up/down

    // POVCorpse
    v =  vect(20, 12, -5) * n;
    v += vect(15, 15, -5) * w;
    class'POVCorpse'.default.PlayerViewOffset = v;

    // GEP Gun
    v =  vect(46, -22, -10) * n;
    v += vect(29.4, -22, -10) * w;
    class'WeaponGEPGun'.default.PlayerViewOffset = v;
    v =  vect(-46, 22, 10) * n;
    v += vect(-29.4, 22, 10) * w;
    class'WeaponGEPGun'.default.FireOffset = v;

    // LAW
    v =  vect(18, -18, -7) * n;
    v += vect( 8, -18, -7) * w;
    class'WeaponLAW'.default.PlayerViewOffset = v;
    v =  vect(28, 12, 4) * n;
    v += vect(38, 12, 4) * w;
    class'WeaponLAW'.default.FireOffset = v;

    // assault gun
    v =  vect(16, -5, -11.5) * n;
    v += vect( 8, -5, -10) * w;
    class'WeaponAssaultGun'.default.PlayerViewOffset = v;
    v =  vect(-16, 5, 11.5) * n;
    v += vect( -8, 5, 10) * w;
    class'WeaponAssaultGun'.default.FireOffset = v;

    // WeaponAssaultShotgun
    v =  vect(30, -10, -12) * n;
    v += vect(17.5, -10, -18) * w;
    class'WeaponAssaultShotgun'.default.PlayerViewOffset = v;
    v =  vect(-30, 10, 12) * n;
    v += vect(-17.5, 10, 18) * w;
    class'WeaponAssaultShotgun'.default.FireOffset = v;

    // WeaponBaton
    v =  vect(24, -14, -17) * n;
    v += vect(18, -14, -22) * w;
    class'WeaponBaton'.default.PlayerViewOffset = v;
    v =  vect(-24, 14, 17) * n;
    v += vect(-18, 14, 22) * w;
    class'WeaponBaton'.default.FireOffset = v;

    // WeaponCombatKnife
    v =  vect(5, -8, -14) * n;
    v += vect(1, -8, -17) * w;
    class'WeaponCombatKnife'.default.PlayerViewOffset = v;
    v =  vect(-5, 8, 14) * n;
    v += vect(-1, 8, 17) * w;
    class'WeaponCombatKnife'.default.FireOffset = v;

    // WeaponCrowbar
    v =  vect(40, -15,  -8) * n;
    v += vect(26, -15, -10) * w;
    class'WeaponCrowbar'.default.PlayerViewOffset = v;
    v =  vect(-40, 15, 8) * n;
    v += vect(-26, 15, 10) * w;
    class'WeaponCrowbar'.default.FireOffset = v;

    // WeaponEMPGrenade
    v =  vect(24, -15, -19) * n;
    v += vect(24, -15, -24) * w;
    class'WeaponEMPGrenade'.default.PlayerViewOffset = v;
    v =  vect(0, 10, 20) * n;
    v += vect(0, 10, 25) * w;
    class'WeaponEMPGrenade'.default.FireOffset = v;

    // WeaponFlamethrower
    v =  vect(20, -14, -12) * n;
    v += vect(12, -14, -12) * w;
    class'WeaponFlamethrower'.default.PlayerViewOffset = v;
    v =  vect(0, 10, 10) * n;
    v += vect(8, 10, 10) * w;
    class'WeaponFlamethrower'.default.FireOffset = v;

    // WeaponGasGrenade
    v =  vect(30, -13, -19) * n;
    v += vect(30, -13, -24) * w;
    class'WeaponGasGrenade'.default.PlayerViewOffset = v;
    v =  vect(0, 10, 20) * n;
    v += vect(0, 10, 25) * w;
    class'WeaponGasGrenade'.default.FireOffset = v;

    // WeaponHideAGun
    v =  vect(20, -10, -16) * n;
    v += vect(12, -10, -16) * w;
    class'WeaponHideAGun'.default.PlayerViewOffset = v;
    v =  vect(-20, 10, 16) * n;
    v += vect(-12, 10, 16) * w;
    class'WeaponHideAGun'.default.FireOffset = v;

    // WeaponLAM
    v =  vect(24, -15, -17) * n;
    v += vect(24, -15, -24) * w;
    class'WeaponLAM'.default.PlayerViewOffset = v;
    v =  vect(0, 10, 20) * n;
    v += vect(0, 10, 25) * w;
    class'WeaponLAM'.default.FireOffset = v;

    // WeaponMiniCrossbow
    v =  vect(25, -8, -14) * n;
    v += vect(23.5, -8, -14) * w;
    class'WeaponMiniCrossbow'.default.PlayerViewOffset = v;
    v =  vect(-25, 8, 14) * n;
    v += vect(-23.5, 8, 14) * w;
    class'WeaponMiniCrossbow'.default.FireOffset = v;

    // WeaponNanoSword
    v =  vect(21, -16, -27) * n;
    v += vect(10, -16, -30) * w;
    class'WeaponNanoSword'.default.PlayerViewOffset = v;
    v =  vect(-21, 16, 27) * n;
    v += vect(-10, 16, 30) * w;
    class'WeaponNanoSword'.default.FireOffset = v;

    // WeaponNanoVirusGrenade
    v =  vect(24, -15, -19) * n;
    v += vect(18, -15, -20) * w;
    class'WeaponNanoVirusGrenade'.default.PlayerViewOffset = v;
    v =  vect(0, 10, 20) * n;
    v += vect(6, 10, 21) * w;
    class'WeaponNanoVirusGrenade'.default.FireOffset = v;

    // WeaponPepperGun
    v =  vect(16, -10, -16) * n;
    v += vect( 8, -10, -16) * w;
    class'WeaponPepperGun'.default.PlayerViewOffset = v;
    v =  vect( 8, 4, 14) * n;
    v += vect(16, 4, 14) * w;
    class'WeaponPepperGun'.default.FireOffset = v;

    // WeaponPistol
    v =  vect(22, -10, -14) * n;
    v += vect(18, -10, -17) * w;
    class'WeaponPistol'.default.PlayerViewOffset = v;
    v =  vect(-22, 10, 14) * n;
    v += vect(-18, 10, 17) * w;
    class'WeaponPistol'.default.FireOffset = v;

    // WeaponPlasmaRifle
    v =  vect(18, 0, -7) * n;
    v += vect(10, 0, -7) * w;
    class'WeaponPlasmaRifle'.default.PlayerViewOffset = v;
    v =  vect(  0, 0, 0) * n;
    v += vect(-10, 0, 0) * w;
    class'WeaponPlasmaRifle'.default.FireOffset = v;

    // WeaponProd
    v =  vect(21, -12, -19) * n;
    v += vect(11, -12, -19) * w;
    class'WeaponProd'.default.PlayerViewOffset = v;
    v =  vect(-21, 12, 19) * n;
    v += vect(-11, 12, 19) * w;
    class'WeaponProd'.default.FireOffset = v;

    // WeaponRifle
    v =  vect(20, -2, -30) * n;
    v += vect(13, -2, -29) * w;
    class'WeaponRifle'.default.PlayerViewOffset = v;
    v =  vect(-20, 2, 30) * n;
    v += vect(-13, 2, 29) * w;
    class'WeaponRifle'.default.FireOffset = v;

    // WeaponSawedOffShotgun
    v =  vect(11, -4, -13) * n;
    v += vect( 2.5, -4, -17) * w;
    class'WeaponSawedOffShotgun'.default.PlayerViewOffset = v;
    v = vect(-11,4,13) * n;
    v += vect(-2.5,4,17) * w;
    class'WeaponSawedOffShotgun'.default.FireOffset = v;

    // WeaponShuriken
    v =  vect(24, -12, -21) * n;
    v += vect(16, -14, -22) * w;
    class'WeaponShuriken'.default.PlayerViewOffset = v;
    v =  vect(-10, 14, 22) * n;
    v += vect( -2, 14, 23) * w;
    class'WeaponShuriken'.default.FireOffset = v;

    // WeaponStealthPistol
    v =  vect(24, -10, -14) * n;
    v += vect(13, -10, -15) * w;
    class'WeaponStealthPistol'.default.PlayerViewOffset = v;
    v =  vect(-24, 10, 14) * n;
    v += vect(-13, 10, 15) * w;
    class'WeaponStealthPistol'.default.FireOffset = v;

    // WeaponSword
    v =  vect(25, -10, -24) * n;
    v += vect(20, -10, -32) * w;
    class'WeaponSword'.default.PlayerViewOffset = v;
    v =  vect(-25, 10, 24) * n;
    v += vect(-20, 10, 32) * w;
    class'WeaponSword'.default.FireOffset = v;

    // Lockpick
    v =  vect(16, 8, -16) * n;
    v += vect(15, 8, -17) * w;
    class'Lockpick'.default.PlayerViewOffset = v;
    v *= 100;
    foreach AllActors(class'Lockpick', lp) {
        lp.PlayerViewOffset = v;
    }

    // Multitool
    v =  vect(20, 10, -16) * n;
    v += vect(19, 10, -17) * w;
    class'Multitool'.default.PlayerViewOffset = v;
    v *= 100;
    foreach AllActors(class'Multitool', mt) {
        mt.PlayerViewOffset = v;
    }

    // NanoKeyRing
    v =  vect(16, 15, -16) * n;
    v += vect(14, 15, -18) * w;
    class'NanoKeyRing'.default.PlayerViewOffset = v;
    v *= 100;
    foreach AllActors(class'NanoKeyRing', nkr) {
        nkr.PlayerViewOffset = v;
    }
}

function ChangeConsoleFont()
{
    class'MenuChoice_ConsoleFontSize'.static.UpdateConsoleFont();
}

function ShowTeleporters()
{
    local #var(prefix)Teleporter t;
    local bool hide;

    hide = ! class'MenuChoice_ShowTeleporters'.static.ShowTeleporters();

    foreach AllActors(class'#var(prefix)Teleporter', t) {
        t.Texture = class'DXRMapVariants'.static.GetTeleporterTexture(t.URL);
        t.bHidden = hide || !t.bCollideActors || !t.bEnabled;
        t.DrawScale = 0.75;
        t.bNoSmooth = True; //Make the texture less blurry around the edges
    }
}

function AdjustTextureSmoothing()
{
    local Actor a;
    local Texture t;
    local bool noSmoothTextures,noSmoothActors;

    if (!#defined(vanilla)) return;

    noSmoothTextures = class'MenuChoice_TextureSmoothing'.static.NoSmoothTextures();
    noSmoothActors = class'MenuChoice_TextureSmoothing'.static.NoSmoothActors();

#ifdef vanilla
    foreach AllObjects(class'Texture',t){
        if (noSmoothTextures){
            t.bNoSmooth = true;
        } else {
            t.bNoSmooth = t.Default.bNoSmooth;
        }
    }
#endif

    foreach AllActors(class'Actor',a){
        if (#var(prefix)Teleporter(a)!=None) continue;

        if (noSmoothActors){
            a.bNoSmooth = true;
        } else {
            a.bNoSmooth = a.Default.bNoSmooth;
        }
    }

}

function AdjustTextureAnimRates()
{
    local Texture t;
    local int minRate,maxRate,defMin,defMax;
    local bool limit,update;

    limit = class'MenuChoice_TextureAnims'.static.IsEnabled();

    foreach AllObjects(class'Texture',t){
        defMin=t.Default.MinFrameRate;
        defMax=t.Default.MaxFrameRate;
        update=False;

        switch(t.class){
            case class'FireTexture':
                if (limit){
                    minRate=0;
                    maxRate=maxFireFrameRate;
                } else {
                    minRate=defMin;
                    maxRate=defMax;
                }

                update=(defMax==0); //Only update if the default is uncapped
                break;
            case class'WetTexture':
                if (limit){
                    minRate=0;
                    maxRate=maxWetFrameRate;
                } else {
                    minRate=defMin;
                    maxRate=defMax;
                }

                update=(defMax==0); //Only update if the default is uncapped
                break;
        }

        if (update){
            t.MinFrameRate=minRate;
            t.MaxFrameRate=maxRate;
        }

    }
}

simulated function PlayerAnyEntry(#var(PlayerPawn) p)
{
    Super.PlayerAnyEntry(p);
    if(#defined(vanillamaps))
        FixLogTimeout(p);

    FixAmmoShurikenName();
    FixInventory(p);
    GarbageCollection(p);

    if(p.InHand!=None && p.InHand.GetStateName()=='Idle2') {
        warning("p.InHand: " $ p.InHand $ " is in state Idle2");
        p.SetInHand(None);
    }
}

function GarbageCollection(#var(PlayerPawn) p)
{
    local AugmentationManager augman;
    local Augmentation aug, nextaug;
    local SkillManager skillman;
    local Skill skill, nextskill;
    local ColorThemeManager thememan;
    local ColorTheme theme, nexttheme;

    foreach AllActors(class'AugmentationManager', augman) {
        if(p.AugmentationSystem == augman) continue;
        if(augman.Owner != None && augman.Owner != p) continue;

        for(aug=augman.FirstAug; aug!=None; aug=nextaug) {
            nextaug = aug.next;
            aug.Destroy();
        }
        augman.Destroy();
    }
    foreach AllActors(class'SkillManager', skillman) {
        if(p.SkillSystem == skillman) continue;
        if(skillman.Owner != None && skillman.Owner != p) continue;

        for(skill=skillman.FirstSkill; skill!=None; skill=nextskill) {
            nextskill = skill.next;
            skill.Destroy();
        }
        skillman.Destroy();
    }
    foreach AllActors(class'ColorThemeManager', thememan) {
        if(p.ThemeManager == thememan) continue;
        if(thememan.Owner != None && thememan.Owner != p) continue;

        for(theme=thememan.FirstColorTheme; theme!=None; theme=nexttheme) {
            nexttheme = theme.next;
            theme.Destroy();
        }
        thememan.Destroy();
    }
}

function PostAnyEntry()
{
    CleanupPlaceholders(true);
    AdjustTextureSmoothing();
    AdjustTextureAnimRates();
}

function CleanupPlaceholders(optional bool alert)
{
    local PlaceholderItem i;
    local PlaceholderContainer c;
    local PlaceholderEnemy e;

    if (#bool(keepplaceholders)) return;

    foreach AllActors(class'PlaceholderItem', i) {
        if(alert) err("found leftover "$i);
        i.Destroy();
    }
    foreach AllActors(class'PlaceholderContainer', c) {
        if(alert) err("found leftover "$c);
        c.Destroy();
    }
    // just in case DXREnemies isn't loaded
    foreach AllActors(class'PlaceholderEnemy', e) {
        if(alert) err("found leftover "$e);
        e.Destroy();
    }
}


function _PreTravel()
{
    if(#defined(mapfixes)) {
        PreTravelMapFixes();
    }

    if(class'MenuChoice_BalanceEtc'.static.IsEnabled() && class'MenuChoice_FixGlitches'.default.enabled) { //GLITCHFIX-14
        RemoveProjectilesInFlight();
    }
}

//This is a safety mechanism so that if you leave a map with a bunch of projectiles
//flying at you, you can at least somewhat more safely re-enter the map later (No more
//re-entering a map to an about-to-explode LAM)
function RemoveProjectilesInFlight()
{
    local #var(DeusExPrefix)Projectile p;

    foreach AllActors(class'#var(DeusExPrefix)Projectile',p)
    {
        if (p.bStuck) continue; //darts/throwing knives stuck in the wall, planted grenades

        //Destroy any in-flight projectiles
        p.Destroy();
    }
}

function Timer()
{
    Super.Timer();
    if( dxr == None ) return;

    if(#defined(mapfixes)) {
        TimerMapFixes();
    }
}

function PreTravelMapFixes()
{
}

function PreFirstEntryMapFixes()
{
}

function PostFirstEntryMapFixes()
{
}

function AnyEntryMapFixes()
{
}

function AllAnyEntry()
{
    // for when mapfixes isn't defined, but currently it's defined for all mods even Revision
}

function TimerMapFixes()
{
}

function FixUNATCORetinalScanner()
{
    local RetinalScanner r;

    foreach AllActors(class'RetinalScanner', r) {
        if( r.Event != 'retinal_msg_trigger' ) continue;
        r.bHackable = false;
        r.hackStrength = 0;
        r.msgUsed = "";
    }
}

//Or whatever it's supposed to be.  Electrical distribution panel?  The thing in the closet.
function SpeedUpUNATCOFurnaceVent()
{
    local #var(DeusExPrefix)Mover dxm;

    if (!class'MenuChoice_BalanceMaps'.static.MinorEnabled()) return;

    foreach AllActors(class'#var(DeusExPrefix)Mover',dxm) {
        //Only that vent door has 3 keyframes in HQ (This is true in both vanilla and Revision)
        if (dxm.NumKeys==3) {
            dxm.MoveTime=1.5; //Default is 3.0, make it open a bit faster (The move time is between each keyframe)
            break;
        }
    }
}

function PreventUNATCOZombieDanger()
{
    local #var(DeusExPrefix)Carcass carc;
    local #var(prefix)ScriptedPawn sp;

    //Only if zombie reanimation is enabled
    if (dxr.flags.moresettings.reanimation<=0) return;

    foreach AllActors(class'#var(DeusExPrefix)Carcass', carc) {
        carc.bNotDead = true;
        carc.itemName = ReplaceText(carc.itemName, " (Dead)", " (Unconscious)");
    }
}

function MakeTurretsNonHostile()
{
    local #var(prefix)AutoTurret at;

    foreach AllActors(class'#var(prefix)AutoTurret',at){
        at.bTrackPlayersOnly=False;
        at.bTrackPawnsOnly=True;
    }
}

//Stick a OnceOnlyTrigger between the lasers and the door for Smuggler's bot
//so you can't close it again
function SmugglerBotDoorOnceOnly(int missionNum)
{
    local OnceOnlyTrigger oot;
    local #var(DeusExPrefix)Mover d;
    local Name doortag;

    doortag = 'botordertrigger';
    if (#defined(gmdx) && missionNum!=8){
        //GMDX uses a different tag for the door in missions 2 and 4,
        //but then reuses the vanilla tag in mission 8.  Cool, dude.
        doortag = 'InitiateOrder';
    }

    foreach AllActors(class'#var(DeusExPrefix)Mover', d,doortag) {
        d.tag = 'botordertriggerDoor';
    }

    oot = Spawn(class'OnceOnlyTrigger');
    oot.Event='botordertriggerDoor';
    oot.Tag=doortag;
}

function FixUNATCOCarterCloset()
{
    local bool RevisionMaps;
    local int RevMapsVersion;
    local Vector max_pos,min_pos;

    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());
    RevMapsVersion = class'DXRMapVariants'.static.RevisionMapVersion(player());

    if (RevisionMaps){
        if (RevMapsVersion<2){ //Original Revision maps
            min_pos = vectm(801,-1630,500);
            max_pos = vectm(1374,-961,-70);
        } else { //Echelon maps
            min_pos = vectm(1110,-1273,-70);
            max_pos = vectm(385,-2294,350);
        }
    } else {
        min_pos = vectm(818,-1454,510);
        max_pos = vectm(1390,-785,-65);
    }

    //Don't shuffle anything inside, and don't spawn anything in there either
    MassSetSecretGoalBoxAll(min_pos, max_pos, true);
}

function FixUNATCOJailCells(int missionNum)
{
    local bool RevisionMaps;
    local int RevMapsVersion;
    local Vector max1,min1,max2,min2, intmin, intmax, int2min, int2max;
    local bool blockCell1, blockCell2, blockInt, blockInt2;

    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());
    RevMapsVersion = class'DXRMapVariants'.static.RevisionMapVersion(player());

    if (RevisionMaps){
        if (RevMapsVersion<2){ //Original Revision maps
            //Cell 1 is the one that doesn't have the interrogation
            min1 = vectm(-1541,-577,-100);
            max1 = vectm(-2194,-830,180);

            //Cell 2 in Revision also doesn't have the interrogation
            min2 = vectm(-1541,-1089,-100);
            max2 = vectm(-2194,-1342,180);

            //Revision has an actual interrogation room
            intmin = vectm(-2642,-761,-100);
            intmax = vectm(-2405,-1070,180);

            blockCell1=true;
            blockCell2=true;
            if (missionNum!=3){
                blockInt=true;
            }

        } else { //Echelon maps
            //Cell 1 is the one that doesn't have the interrogation
            //open in mission 1, 4, 5
            min1 = vectm(-1814,-813,140);
            max1 = vectm(-1177,-1066,-80);

            //Cell 2 in Revision also doesn't have the interrogation
            //open in mission 3, 4, 5
            min2 = vectm(-1814,-1325,140);
            max2 = vectm(-1177,-1578,-80);

            //Revision has an actual interrogation room
            //accessible in mission 3, 4, 5
            intmin = vectm(-740,-1510,130);
            intmax = vectm(-1100,-1810,-70);

            //Echelon maps have a second interrogation room
            //accessible in mission 4, 5
            int2min = vectm(-500,-1810,130);
            int2max = vectm(-150,-1510,-70);

            switch(missionNum){
                case 1:
                    blockCell1=false;
                    blockCell2=true;
                    blockInt=true;
                    blockInt2=true;
                    break;
                case 3:
                    blockCell1=true;
                    blockCell2=false;
                    blockInt=false;
                    blockInt2=true;
                    break;
                case 4:
                case 5:
                    blockCell1=false;
                    blockCell2=false;
                    blockInt=false;
                    break;
            }

        }

    } else { //Vanilla maps
        //Cell 1 is the one that doesn't have the interrogation
        //Closed in all missions
        min1 = vectm(-2081,-737,-100);
        max1 = vectm(-2734,-990,180);

        //Cell 2 is the one that has the interrogation in mission 3
        //Closed in all missions except 3
        min2 = vectm(-2081,-1249,-100);
        max2 = vectm(-2734,-1502,180);

        blockCell1=true;
        if (missionNum!=3){
            blockCell2=true;
        }
    }

    //Don't shuffle anything inside, and don't spawn anything in there either
    if (blockCell1) MassSetSecretGoalBoxAll(min1, max1, true);
    if (blockCell2) MassSetSecretGoalBoxAll(min2, max2, true);
    if (blockInt)   MassSetSecretGoalBoxAll(intmin, intmax, true);
    if (blockInt2)   MassSetSecretGoalBoxAll(int2min, int2max, true);
}

function BlockEchelonUNATCOAreas(int missionNum)
{
    local bool RevisionMaps;
    local int RevMapsVersion;

    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());
    RevMapsVersion = class'DXRMapVariants'.static.RevisionMapVersion(player());

    if (!RevisionMaps || RevMapsVersion < 2) return;

    if (missionNum!=5){
        //Revision Echelon maps have a little garage area that is closed in every mission except 5
        MassSetSecretGoalBoxAll(vectm(-118,-1337,240),vectm(374,-1838,-70), true);

        //The area down to the Lab is locked off before mission 5
        MassSetSecretGoalBoxAll(vectm(1289,1137,100),vectm(2455,2278,-130), true);

    }

    //Display cases around shooting range
    MassSetSecretGoalBoxAll(vectm(1388,-1730,-80),vectm(1444,-1842,-40), true);
    MassSetSecretGoalBoxAll(vectm(3014,-1618,-80),vectm(2697,-1676,-40), true);
}

function FixAlexsEmail()
{
    local #var(prefix)ComputerPersonal cp;

    foreach AllActors(class'#var(prefix)ComputerPersonal',cp){
        if (
            (cp.UserList[0].UserName=="ajacobson" && cp.UserList[1].UserName=="") ||
            (cp.UserList[0].UserName=="DEMIURGE" && cp.UserList[1].UserName=="ajacobson" && cp.UserList[2].UserName=="")
        ) {
            cp.TextPackage = "#var(package)";
            break;
        }
    }
}

function FixHarleyFilben()
{
    local #var(prefix)HarleyFilben harley;

    //Harley defaults to not important, which means his name gets randomized
    foreach AllActors(class'#var(prefix)HarleyFilben', harley) {
        harley.bImportant = true;
    }
}

function FixSamCarter()
{
    local #var(prefix)SamCarter s;
    foreach AllActors(class'#var(prefix)SamCarter', s) {
        RemoveFears(s);
    }
}

function FixRevisionJock()
{
#ifdef revision||vmd2
    //Have to be a bit more cautious here, since VMD2 might not have Revision files installed
    local Robot jock; //The Revision "JockHelicopter" subclasses from Robot
    foreach AllActors(class'Robot',jock){
        if (jock.class.name != 'JockHelicopter') continue;
        jock.bImportant=true;
    }
#endif
}

function FixRevisionDecorativeInventory()
{
    local Inventory i;

    if (class'DXRMapVariants'.static.IsRevisionMaps(player())==False) return;

    foreach AllActors(class'Inventory',i){
        //In the original Revision maps, these had 0/0 rad/height
        //In the Echelon maps, they did 0.01/0.01 instead
        if (i.CollisionRadius<=0.01 && i.CollisionHeight<=0.01){
            l("Making "$i$" grabbable by restoring it's original collision size");
            i.SetCollisionSize(i.default.CollisionRadius,i.default.CollisionHeight);
        }
    }
}

function FixCleanerBot()
{
    local CleanerBot cb;
    foreach AllActors(class'CleanerBot', cb) {
        cb.bInvincible=False;
    }
}

function FixHolograms()
{
    local #var(prefix)ScriptedPawn sp;
    foreach AllActors(class'#var(prefix)ScriptedPawn', sp) {
        if (sp.Style==STY_Translucent){
            RemoveReactions(sp);
        }
    }
}

function FixShowers()
{
    local #var(prefix)ShowerFaucet faucet;
    local #var(prefix)ShowerHead head,closestHead;
    local int i;

    foreach AllActors(class'#var(prefix)ShowerFaucet', faucet) {
        head=None;
        if (faucet.Tag != ''){
            foreach AllActors(class'#var(prefix)ShowerHead', head, faucet.Tag){ break; }
        }

        //Found a matching head based on the tag, no need to change
        if (head!=None){
            continue;
        }

        //If there are no matching shower heads, look for one nearby instead
        foreach faucet.RadiusActors(class'#var(prefix)ShowerHead',head,100){
            if (closestHead==None){
                closestHead = head;
            } else {
                if (VSize(head.Location-faucet.Location) < VSize(closestHead.Location-faucet.Location)){
                    closestHead = head;
                }
            }
        }

        //No shower heads nearby, give up on this one
        if (closestHead==None){
            continue;
        }

        //player().ClientMessage("Fixing Shower Faucet "$faucet);

        closestHead.Tag=closestHead.Name;
        faucet.Tag = closestHead.Tag;
        faucet.PostBeginPlay();

        //Make sure the water generators are in the right mode
        //They seem to always start turned on
        for(i=0; i<ArrayCount(faucet.waterGen); i++) {
            if (faucet.bOpen != faucet.waterGen[i].bSpewing) {
                faucet.waterGen[i].Trigger(None,None);
            }
        }

    }
}

//Fix up GMDX Containers and other objects!
//OH BOY this one is a doozy!!!
//GMDX does some wacky shenanigans where it will
//create some objects as other objects. For instance, the rocks in the liberty
//island gardens are actually cardboard boxes! So we need to check to make
//sure they have their original skin (or their HDTP Skin).
//Additionally, GMDX "hides" some containers by making them invisibly small
//as part of removing objects for difficulty. We need to handle both cases.
//Handles:
//1. Crates and containers with different models (used for deco)
//2. Crates and containers that aren't highlightable or pushable (BSP blockers, other things)
//3. Crates and containers that aren't collidable ("removed" as part of difficulty balancing)
//4. Scripted Grenades
function FixGMDXObjects()
{
    local #var(prefix)Containers C;
    local #var(prefix)GasGrenade G;

    foreach AllActors(class'#var(prefix)Containers', C)
    {
#ifdef gmdxae
        //GMDX_AE lets you toggle HDTP models on or off, so we need to check both
        if (C.Mesh != C.class.default.mesh && !(string(C.Mesh) ~= C.class.default.HDTPMesh) && C.bHDTPFailsafe)
#elseif gmdx
        //Check model - GMDX v9/vRSD always only had 1 mesh, the HDTP one
        if (C.Mesh != C.class.default.mesh)
#endif
            C.bIsSecretGoal = true;

        //Some non-interactive decos are also in some places
        if (!C.bHighlight || !C.bPushable)
            C.bIsSecretGoal = true;

        //Check collision size
        if (C.collisionHeight == 0 && C.collisionRadius == 0)
            C.bIsSecretGoal = true;

    }

#ifdef gmdx
    foreach AllActors(class'#var(prefix)GasGrenade', G)
        if (G.bScriptedGrenade)
            G.bIsSecretGoal = true;
#endif
}

function MarkLibertyIslandOutOfBounds()
{
    local bool RevisionMaps;
    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());

    //Unblock locations inside the UNATCO walls, block outside
    //In reality, it seems like in M03/M04, there are no navigation points outside the walls
    //M05 has two HidePoints up on the statue, but those are the only ones outside.
    //Maybe Revision or GMDX have some? (Revision has some InventorySpots as well)
    //There's an inventory item outside of the gates in vanilla M04 (near the statue front door)
    MassSetSecretGoalBoxAll(vectm(-6800,3165,-99999), vectm(-3430,1000,99999), false, true);
}

simulated function FixAmmoShurikenName()
{
    local AmmoShuriken a;

    class'AmmoShuriken'.default.ItemName = class'WeaponShuriken'.default.ItemName;
    class'AmmoShuriken'.default.ItemArticle = class'WeaponShuriken'.default.ItemArticle;
    class'AmmoShuriken'.default.beltDescription = class'WeaponShuriken'.default.beltDescription;
    foreach AllActors(class'AmmoShuriken', a) {
        a.ItemName = a.default.ItemName;
        a.ItemArticle = a.default.ItemArticle;
        a.beltDescription = a.default.beltDescription;
    }
}

simulated function FixLogTimeout(#var(PlayerPawn) p)
{
    if( p.GetLogTimeout() - 1 <3 ) {
        p.SetLogTimeout(10);
    }
}

simulated function bool FixInventory(#var(PlayerPawn) p)
{
    local Inventory item, nextItem;
    local DXRLoadouts loadouts;
    local int slots[64], x, y;// leave room for up to an 8x8 inventory
    local bool good;

    good = true;
    loadouts = DXRLoadouts(dxr.FindModule(class'DXRLoadouts'));

    for(item=p.Inventory; item!=None; item=nextItem) {
        nextItem = item.Inventory;// save this in case we're deleting an item

        if(loadouts != None && loadouts.ban(p, item)) {
            item.Destroy();
            continue;
        }
        item.BecomeItem();
        item.SetLocation(p.Location);
        item.SetBase(p);

        if(!item.bDisplayableInv) continue;// don't check for inventory overlap
        if(!#defined(injections)) continue;// we're not gonna be able to fix other mods anyways
        if(item.invPosX < 0 || item.invPosY < 0) continue;

        for(x = item.invPosX; x < item.invPosX + item.invSlotsX; x++) {
            for(y = item.invPosY; y < item.invPosY + item.invSlotsY; y++) {
                if(slots[x*8 + y] > 0) {
                    warning("inventory overlap at (" $ x $ ", " $ y $ ") " $ item);
                    good = false;
                }
                slots[x*8 + y]++;
            }
        }
    }

    if(!good && class'MenuChoice_FixGlitches'.default.enabled) { //GLITCHFIX-03
        err("inventory overlap");
    }

    return good;
}


//Remove characters that shouldn't be allowed in bindnames (since they are often converted into a name)
function FixInvalidBindNames()
{
    local #var(prefix)ScriptedPawn sp;

    foreach AllActors(class'#var(prefix)ScriptedPawn',sp){
        if (InStr(sp.BindName," ")!=-1){
            sp.BindName=ReplaceText(sp.BindName," ","");
            sp.ConBindEvents();
            warning("FixInvalidBindNames: Fixed "$sp.Name$" bindname, removing a space.  BindName is now '"$sp.BindName$"'");
        }
    }
}

function PreventShufflingAmbrosia()
{
    local #var(prefix)BarrelAmbrosia ambrosia;

    //Prevent ambrosia barrels from being shuffled
    foreach AllActors(class'#var(prefix)BarrelAmbrosia', ambrosia) {
        ambrosia.bIsSecretGoal = true;
    }
}

function FixStandingDancingBlockages()
{
    local ScriptedPawn sp;

    if (!#defined(injections)) return; //This relies on some slight changes in ScriptedPawn that make this work better

    foreach AllActors(class'ScriptedPawn',sp){
        if (sp.Orders!='Standing' && sp.Orders!='Dancing') continue; //Only apply this to pawns who will block a path
        if (sp.bUseHome) continue; //Don't play with their Home if they actually had one set

        //Make them always try to return to their starting position
        sp.SetHomeBase(sp.Location,sp.Rotation,sp.CollisionRadius);
    }
}

function FixGMDXGrenadiers()
{
//Enemies with bGrenadier==True in GMDX before AE have shitty code in checkNadeThrow
//that causes a crash.  bGrenadier basically allows pawns to throw grenades they don't
//actually have in their inventory.  To avoid that crash, we can disable the bool but
//give the enemies actual grenades to use, but marked as native attacks so you can't
//loot them.
#ifdef gmdxnotae
    local ScriptedPawn sp;
    local class<DeusExWeapon> grenType;
    local DeusExWeapon gren;
    local float r;
    local bool hasValidWeapon;

    if (dxr.flags.moresettings.gmdx_grenadiers<0) return; //Check to see if the option to fix this is turned on or not

    //From function nadeThrow():
    //Terrorist, UNATCOTroop, RiotCop, HKMilitary use GasGrenade
    //MJ12Troop, Soldier, MJ12Elite use GasGrenade (30%), EMPGrenade (30%), or LAM (40%)
    //Those grenade types are picked each time they want to throw a grenade, but we can give
    //each individual guy one of those types of grenades.

    SetSeed( "DXRFixup GMDXGrenadiers" );

    foreach AllActors(class'ScriptedPawn',sp){
        if (sp.bGrenadier==false) continue;

        sp.bGrenadier=false; //Grenadier no more

        //Only guys with a flamethrower, mini-crossbow, sawed-off shotgun, or assault shotgun will throw grenades
        //The original logic only actually runs while that's in their hands, but we're only really checking at the start
        //so just check if it's one of those.  Also if they have cloak, I guess they get a small chance to throw as well (wtf, lol)

        //With those weapons, 0.035 chance to throw a grenade each tick while strafing or firing (wow)
        //An additional 0.01 chance if they have cloak
        r = 0.0;
        hasValidWeapon=false;
        if (sp.FindInventoryType(class'WeaponFlamethrower')!=None) hasValidWeapon=true;
        if (sp.FindInventoryType(class'WeaponMiniCrossbow')!=None) hasValidWeapon=true;
        if (sp.FindInventoryType(class'WeaponSawedOffShotgun')!=None) hasValidWeapon=true;
        if (sp.FindInventoryType(class'WeaponAssaultShotgun')!=None) hasValidWeapon=true;

        if (!hasValidWeapon && !sp.bHasCloak) continue; //This guy isn't eligible, keep going

        l("FixGrenadiers: "$sp$" is eligible for grenades ("$dxr.flags.moresettings.gmdx_grenadiers$"%)");
        if (chance_single(dxr.flags.moresettings.gmdx_grenadiers)==false) continue; //This guy doesn't get nades

        if (sp.IsA('Terrorist') || sp.IsA('UNATCOTroop') || sp.IsA('RiotCop') || sp.IsA('HKMilitary')){
            grenType = class'WeaponGasGrenade';
        } else if (sp.IsA('MJ12Troop') || sp.IsA('Soldier') || sp.IsA('MJ12Elite')){
            r = initchance();
            if( chance(0.3,r)) grenType = class'WeaponGasGrenade';
            if( chance(0.3,r)) grenType = class'WeaponEMPGrenade';
            if( chance(0.4,r)) grenType = class'WeaponLAM';
            chance_remaining(r);
        }
        l("FixGrenadiers: "$sp$" needs "$grenType);

        if (grenType==None) continue; //What the hell were you?

        //Does the guy already have that type of grenade?
        gren = DeusExWeapon(sp.FindInventoryType(grenType));
        if (gren==None){
            //Give them the grenade weapon
            gren = DeusExWeapon(class'DXRActorsBase'.static.GiveItem(sp,grenType));
        }
        if (gren==None) continue; //idk, but just to be safe

        gren.bNativeAttack=True; //So you can't loot the grenades

        //Give a bunch of ammo, since originally they would have been able to throw forever
        //20 is probably plenty???
        class'DXRActorsBase'.static.GiveAmmoForWeapon(sp,gren,20);
        l("FixGrenaders: "$sp$" now has lots of "$grenType$" ("$gren$")");
    }

#endif
}

//Cut down any debug boxes to the extents of the world
//Key and Datacube rules do this naturally, but cover off everything else too
function TrimDebugBoxes()
{
    local Vector min_ext,max_ext;
    local DebugBox db;

    FindActorExtents(min_ext,max_ext);

    foreach AllActors(class'DebugBox',db){
        db.TrimToExtent(min_ext,max_ext);
    }
}

function FixAttachedParticleGenerators()
{
    local #var(prefix)ParticleGenerator pg;

    //When we shuffle pawns, it will disconnect any "base"dness, but if they were attached with attachTag,
    //the Owner should still be correct.  Keep in mind, the tag of the intended attachment may have changed,
    //so trust the Owner instead.

    foreach AllActors(class'#var(prefix)ParticleGenerator',pg){
        if (pg.attachTag=='') continue; //We only care about attached particle generators
        if (pg.Owner==None) continue; //If it's supposed to be attached to something but has no owner, we can't really do anything
        if (pg.Base!=None) continue; //It's properly based already, no fix necessary.

        pg.SetLocation(pg.Owner.Location);  //Move it to the owner
        pg.SetBase(pg.Owner); //And re-attach it to the owner
    }
}

//Scale the damage done by zones to counteract the damage scaling from CombatDifficulty
function ScaleZoneDamage()
{
    local ZoneInfo z;
    local float f;

    if(class'MenuChoice_BalanceEtc'.static.IsDisabled()) return;

#ifdef hascustomplayer
    foreach AllActors(class'ZoneInfo',z){
        if (z.bPainZone){
            f = player().CombatDifficultyMultEnviro();
            z.DamagePerSec=Clamp((z.DamagePerSec+1)/f, 1, (z.DamagePerSec+1));
        }
    }
#endif
}

function OverwriteDecorations(bool bFirstEntry)
{
    local DeusExDecoration d;
    local #var(prefix)Barrel1 b;
    local int i;
    local bool bBalance;

    bBalance = class'MenuChoice_BalanceEtc'.static.IsEnabled();
    foreach AllActors(class'DeusExDecoration', d) {
        if( bBalance
            && (d.IsA('CrateBreakableMedCombat') || d.IsA('CrateBreakableMedGeneral') || d.IsA('CrateBreakableMedMedical')) ) {
            d.Mass = 35;
            d.HitPoints = 1;
            d.default.HitPoints = 1;
        }
        for(i=0; i < ArrayCount(DecorationsOverwrites); i++) {
            if(DecorationsOverwritesClasses[i] == None) continue;
            if( d.IsA(DecorationsOverwritesClasses[i].name) == false ) continue;
            if( d.bIsSecretGoal == True) continue;
            d.bInvincible = DecorationsOverwrites[i].bInvincible;
            if(d.HitPoints == d.default.HitPoints || bFirstEntry) {
                d.HitPoints = DecorationsOverwrites[i].HitPoints;
            }
            d.minDamageThreshold = DecorationsOverwrites[i].minDamageThreshold;
            d.bFlammable = DecorationsOverwrites[i].bFlammable;
            d.Flammability = DecorationsOverwrites[i].Flammability;
            d.bExplosive = DecorationsOverwrites[i].bExplosive;
            d.explosionDamage = DecorationsOverwrites[i].explosionDamage;
            d.explosionRadius = DecorationsOverwrites[i].explosionRadius;
            d.bPushable = DecorationsOverwrites[i].bPushable;
        }
        if(#var(prefix)Van(d) != None || #var(prefix)CarWrecked(d) != None) {
            d.bBlockSight = true;
        }
    }
    for(i=0; i < ArrayCount(DecorationsOverwrites); i++) {
        if(DecorationsOverwritesClasses[i] == None) continue;
        DecorationsOverwritesClasses[i].default.HitPoints = DecorationsOverwrites[i].HitPoints; // fixes the ScaleGlow
    }

    // in DeusExDecoration is the Exploding state, it divides the damage into 5 separate ticks with gradualHurtSteps = 5;
    if(bBalance) {
        foreach AllActors(class'#var(prefix)Barrel1', b) {
            if( b.explosionDamage > 50 && b.explosionDamage < 400 ) {
                b.explosionDamage = 400;
            }
        }
    }
}

function FixFlagTriggers()
{//the History Un-Eraser Button
    local FlagTrigger f;

    foreach AllActors(class'FlagTrigger', f) {
        if( f.bSetFlag && f.flagExpiration == -1 ) {
            f.flagExpiration = 999;
            l(f @ f.FlagName @ f.flagValue $" changed expiration from -1 to 999");
        }
    }
}

function FixBeamLaserTriggers()
{
#ifdef fixes
    local #var(prefix)BeamTrigger bt;
    local #var(prefix)LaserTrigger lt;

    if(class'MenuChoice_BalanceEtc'.static.IsDisabled()) return;

    foreach AllActors(class'#var(prefix)BeamTrigger',bt){
        bt.TriggerType=TT_AnyProximity;
    }
    foreach AllActors(class'#var(prefix)LaserTrigger',lt){
        lt.TriggerType=TT_AnyProximity;
    }
#endif
}

function FixAutoTurrets()
{
#ifdef fixes
    local #var(prefix)AutoTurret at;

    if(!class'MenuChoice_BalanceMaps'.static.MinorEnabled()) return;

    foreach AllActors(class'#var(prefix)AutoTurret',at){
        at.gunDamage=at.Default.gunDamage; //One turret in Cathedral has non-standard damage
        at.fireRate=at.Default.fireRate; //Make sure large and small turrets use their appropriate firerates
        at.bInvincible = at.Default.bInvincible; //Make them consistently destroyable...
        at.HitPoints = at.Default.HitPoints; //Make them all have consistent health
    }
#endif
}

function FixAlarmUnits()
{
#ifdef fixes
    local #var(prefix)AlarmUnit au;

    if(!class'MenuChoice_BalanceMaps'.static.ModerateEnabled()) return;

    foreach AllActors(class'#var(prefix)AlarmUnit',au){
        au.hackStrength = 0.05;
        //Make alarm units universally more hackable (they're low value)
        //Only a few in vanilla don't match the default 0.2 value:
        // - M03 Airfield, in the boat house, hackStrength=0.8
        // - M05 UNATCO Island, at the statue, out of bounds, so doesn't even matter, hackStrength=0.25
        // - M09 Dockyard, all alarm units are hackstrength=0.4

        au.alarmTimeout = au.Default.alarmTimeout;
        //Default alarm timeout is 30 seconds
        //A few vanilla alarm units have non-standard timeouts
        // - The four units in stealth training have 10 seconds
        // - M03 Airfield Helibase, two units (out of four) have 120 seconds
        // - M06 Wan Chai Street, all five units have 120 seconds (I guess to make Maggie's apartment more unbearable?)
    }
#endif
}

function FixMoverEncroachTypes()
{
    local Mover m;

    if(!class'MenuChoice_BalanceMaps'.static.MinorEnabled()) return;
    switch(dxr.localURL) {
    case "06_HONGKONG_TONGBASE": // allow the speedrun trick on the killswitch disabling
        return;
    }

    foreach AllActors(class'Mover',m){
        if (m.MoverEncroachType==ME_StopWhenEncroach){
            //Stop when encroach is annoying and can allow some NPCs to block doorways
            //like the UNATCO HQ breakroom door
            m.MoverEncroachType=ME_IgnoreWhenEncroach;
        } else if (ElevatorMover(m)!=None && m.MoverEncroachType==ME_ReturnWhenEncroach) {
            //ReturnWhenEncroach doesn't work with elevator movers and just stops instead
            //Elevators are even more finicky than regular doors, since you typically
            //are sending them to a specific KeyNum, and when it stops, it believes it's
            //in that key, so trying to send it to that key again doesn't do anything.
            //Just ignore when encroach instead.
            m.MoverEncroachType=ME_IgnoreWhenEncroach;
        }
    }
}

function MakeRobotWeaponsNative()
{
    local #var(prefix)Robot r;
    local #var(DeusExPrefix)Weapon dxw;
    local inventory inv;

    foreach AllActors(class'#var(prefix)Robot',r) {
        for(inv = r.Inventory; inv!=None ; inv = inv.Inventory) {
            dxw = #var(DeusExPrefix)Weapon(inv);
            if (dxw!=None) {
                if (dxw.bNativeAttack == false) {
                    dxw.bNativeAttack = true;
                    l("Robot "$r$" has non-native weapon "$dxw$" - Making weapon native");
                }
            }
        }

    }
    //TODO
}

//There are some weapons that don't have appropriate EnviroEffective settings
//defined, mostly because they were never intended to even end up in those
//particular environments (Robot weapons can still be used underwater, but
//obviously they never expected robots to *be* underwater)
//Rando still shouldn't really be putting them there, but things like Crowd
//Control can cause it, along with more extreme enemy spawning settings.
function FixWeaponEnviroEffective()
{
    local DeusExWeapon dxw;

    class'WeaponRobotMachinegun'.Default.EnviroEffective=ENVEFF_Air; //WeaponRobotMachinegun - This is basically a WeaponAssaultGun
    class'WeaponRobotRocket'.Default.EnviroEffective=ENVEFF_Air; //WeaponRobotRocket - This is basically a WeaponGEPGun
    class'WeaponMJ12Commando'.Default.EnviroEffective=ENVEFF_Air; //WeaponMJ12Commando - This is basically a WeaponAssaultGun
    class'WeaponMJ12Rocket'.Default.EnviroEffective=ENVEFF_Air; //WeaponMJ12Rocket - This is basically a budget WeaponGEPGun
    class'WeaponSpiderBot'.Default.EnviroEffective=ENVEFF_AirVacuum; //WeaponSpiderBot - IDK, but you probably shouldn't zap underwater
    class'WeaponSpiderBot2'.Default.EnviroEffective=ENVEFF_AirVacuum; //WeaponSpiderBot2 - IDK, but you probably shouldn't zap underwater
#ifdef gmdx
    class'WeaponRobotPlasmaGun'.Default.EnviroEffective=ENVEFF_AirVacuum; //WeaponRobotPlasmaGun - Kind of plasma rifle-esque, so same enviro
    class'WeaponRobotSpiderLauncher'.Default.EnviroEffective=ENVEFF_Air; //WeaponRobotSpiderLauncher - Spawns mini spiderbots, probably should only happen on land
#endif

    //Just to be sure
    foreach AllActors(class'DeusExWeapon',dxw){
        switch(dxw.Class){
            case class'WeaponRobotMachinegun':
            case class'WeaponRobotRocket':
            case class'WeaponMJ12Commando':
            case class'WeaponMJ12Rocket':
            case class'WeaponSpiderBot':
            case class'WeaponSpiderBot2':
#ifdef gmdx
            case class'WeaponRobotPlasmaGun':
            case class'WeaponRobotSpiderLauncher':
#endif
                dxw.EnviroEffective = dxw.Default.EnviroEffective;
                break;
        }
    }
}

// Vanilla (and GMDX, and Revision) have some random things that have
// bFloating set that don't need it.  As far as I can tell, these are
// all Containers, notably on Warehouse with a Trashbag and CrateBreakableMedGeneral
// that just kind of end up sitting somewhere bobbing around.  There are *some*
// things with explicitly set bFloating that should still have it, notably the minisubs
// in Sub Base/Oceanlab.  For simplicity, just do this on Containers.
function RemoveUnneccesaryFloating()
{
    local #var(prefix)Containers c;

    foreach AllActors(class'#var(prefix)Containers',c){
        if (c.bFloating==false) continue;
        if (c.Default.bFloating==true) continue;
        if (c.Region.Zone.bWaterZone==true) continue;
        c.bFloating=false;
    }
}

function SpawnDatacubes()
{
    local #var(injectsprefix)InformationDevices dc;

    local vector loc;
    local rotator rot;
    local int i;

    if(dxr.flags.IsReducedRando())
        return;

    SetSeed( "DXRFixup SpawnDatacubes" );

    if( dxr.localURL == "" ) {
        warning("SpawnDatacubes() empty localURL, " $ GetURLMap());
        return;
    }

    for(i=0; i<ArrayCount(add_datacubes); i++) {
        if(add_datacubes[i].text == "" && add_datacubes[i].imageClass == None) continue;
        loc = add_datacubes[i].location * coords_mult;
        if( loc.X == 0 && loc.Y == 0 && loc.Z == 0 ) {
            if (add_datacubes[i].plaintextTag!=""){
                warning("Spawning datacube with plaintextTag "$add_datacubes[i].plaintextTag$" but random location.  Safe Rules may not be predictable!");
            }
            loc = GetRandomPosition();
        }
        rot = add_datacubes[i].rotation;
        rot = rotm(rot.Pitch, rot.Yaw, rot.Roll, 0.0);

        if (add_datacubes[i].text!=""){
            dc = SpawnDatacubePlaintext(loc,rot,add_datacubes[i].text, add_datacubes[i].plaintextTag,false,false);
        } else if (add_datacubes[i].imageClass!=None){
            dc = SpawnDatacubeImage(loc,rot,add_datacubes[i].imageClass,false,false);
        } else {
            warning("add_datacubes["$i$"] has neither text nor imageClass to spawn at "$loc);
        }

        if( dc != None ){
            dc.SetCollision(true,false,false);
            l("add_datacubes spawned "$dc$", text: \""$dc.plaintext$"\", image: "$dc.imageClass$", plaintextTag: "$dc.plaintextTag$", location: "$loc);
        }
        else warning("failed to spawn datacube at "$loc$", text: \""$add_datacubes[i].text$"\", image: "$dc.imageClass);
    }
}

function Actor CandleabraLight(vector pos, rotator r)
{
    local Actor c, light;
    local vector diff;

    c = AddActor(class'WHRedCandleabra', pos, r);
    c.SetPhysics(PHYS_None);

    diff = vect(-3.1, 6.7, 13.9) >> r;
    light = AddActor(class'LightBulb', pos+diff, rot(0, 0, 0));
    light.LightBrightness = 50;
    light.LightRadius = 16;

    diff = vect(-3.1, -7, 13.9) >> r;
    light = AddActor(class'LightBulb', pos+diff, rot(0, 0, 0));
    light.LightBrightness = 50;
    light.LightRadius = 16;

    return c;
}

static function FixConversationFlag(Conversation c, name fromName, bool fromValue, name toName, bool toValue)
{
    local ConFlagRef f;
    if( c == None ) return;
    for(f = c.flagRefList; f!=None; f=f.nextFlagRef) {
        if( f.flagName == fromName && f.value == fromValue ) {
            f.flagName = toName;
            f.value = toValue;
            return;
        }
    }
}

static function ConEventCheckFlag FixConversationFlagJump(Conversation c, name fromName, bool fromValue, name toName, bool toValue)
{
    local ConEvent e;
    local ConEventCheckFlag ef, matched;
    local ConFlagRef f;
    if( c == None ) return None;
    for(e = c.eventList; e!=None; e=e.nextEvent) {
        ef = ConEventCheckFlag(e);
        if( ef != None ) {
            for(f = ef.flagRef; f!=None; f=f.nextFlagRef) {
                if( f.flagName == fromName && f.value == fromValue ) {
                    f.flagName = toName;
                    f.value = toValue;
                    matched = ef;
                }
            }
        }
    }

    return matched;
}

static function FixConversationGiveItem(Conversation c, string fromName, Class<Inventory> fromClass, Class<Inventory> to)
{
    local ConEvent e;
    local ConEventTransferObject t;
    if( c == None ) return;
    for(e=c.eventList; e!=None; e=e.nextEvent) {
        t = ConEventTransferObject(e);
        if( t == None ) continue;
        if( t.objectName == fromName && t.giveObject == fromClass ) {
            t.objectName = string(to.name);
            t.giveObject = to;
        }
    }
}

static function FixConversationAddNote(Conversation c, string textSnippet)
{
    local ConEvent e;
    local ConEventSpeech s;
    local ConEventAddNote n;
    if( c == None ) return;
    for(e=c.eventList; e!=None; e=e.nextEvent) {
        s = ConEventSpeech(e);
        if( s == None ) continue;
        if( InStr(s.conSpeech.speech,textSnippet)!=-1) {
            n = New class'ConEventAddNote';
            n.nextEvent = e.nextEvent;
            e.nextEvent = n;
            n.noteText = s.conSpeech.speech;

            n.conversation = c;
            n.eventType = ET_AddNote;
        }
    }
}

function SetAllLampsState(optional bool type1, optional bool type2, optional bool type3, optional Vector loc, optional float rad)
{
#ifdef vanilla
    local #var(prefix)Lamp lmp;

    if (!class'MenuChoice_AutoLamps'.static.IsEnabled())
        return;

    if (rad == 0.0) {
        foreach AllActors(class'#var(prefix)Lamp', lmp) {
            lmp.SetState(
                (Lamp1(lmp) != None && type1) ||
                (Lamp2(lmp) != None && type2) ||
                (Lamp3(lmp) != None && type3)
            );
        }
    } else {
        foreach RadiusActors(class'#var(prefix)Lamp', lmp, rad, loc * coords_mult) {
            lmp.SetState(
                (Lamp1(lmp) != None && type1) ||
                (Lamp2(lmp) != None && type2) ||
                (Lamp3(lmp) != None && type3)
            );
        }
    }
#endif
}

static function GoalCompletedSilent(#var(PlayerPawn) player, name goalName)
{
    local DeusExGoal goal;

    goal = player.FindGoal(goalName);
    if (goal != None) {
        goal.SetCompleted();
    }
}

function ConEventAddGoal AddGoalToCon(name conName, name goalName, bool bGoalCompleted, optional string goalText, optional int where)
{
    local Conversation con;
    local ConEvent ce, cePrev;
    local ConEventAddGoal ceag;

    con = GetConversation(conName);
    if (con != None) {
        ce = con.eventList;
        while (where > 0 && ce != None) {
            cePrev = ce;
            ce = ce.nextEvent;
            where--;
        }

        ceag = ConEventAddGoal(NewConEvent(con,cePrev,class'ConEventAddGoal'));
        ceag.goalName = goalName;
        ceag.bGoalCompleted = bGoalCompleted;
        ceag.goalText = goalText;
    }

    return ceag;
}

function FixMechanicBarks()
{
    local #var(prefix)Mechanic mec;

    foreach AllActors(class'#var(prefix)Mechanic', mec) {
        if (mec.FamiliarName == "Mechanic" && mec.BarkBindName == "Man") {
            mec.BarkBindName = "Mechanic";
        }
    }
}

function UpdateDefaultSecurityComputerPassword(string newpass, optional string noteReplacement)
{
    local DXRPasswords passwords;
    local #var(prefix)ComputerSecurity comp;
    local string notePassword,finalpassword,origpassword;

    origpassword = class'#var(prefix)ComputerSecurity'.Default.UserList[0].Password;
    if( class'MenuChoice_BalanceMaps'.static.ModerateEnabled() || class'MenuChoice_PasswordAutofill'.static.ShowKnownAccounts() ) {
        foreach AllActors(class'#var(prefix)ComputerSecurity',comp){
            if (comp.UserList[0].Password==origpassword){
                comp.UserList[0].Password = newpass;
            }
        }
        notePassword = newpass;
    } else {
        notePassword = origpassword;
    }

    if (noteReplacement!=""){
        passwords = DXRPasswords(dxr.FindModule(class'DXRPasswords'));
        if(passwords != None) {
            //GeneratePassword will return the original password if password rando is disabled
            finalpassword = passwords.GeneratePassword(notePassword,dxr.flags.settings.passwordsrandomized);
            passwords.ReplacePassword(origpassword, finalpassword, noteReplacement);
        }
    }
}

//Takes the saved volume settings and immediately applies them to the player
function ApplyGameVolumeLevels()
{
    local #var(PlayerPawn) p;

    p = player();

    if (p==None) return;

    p.SetInstantSoundVolume(byte(float(p.ConsoleCommand("get ini:Engine.Engine.AudioDevice SoundVolume"))));
    p.SetInstantMusicVolume(byte(float(p.ConsoleCommand("get ini:Engine.Engine.AudioDevice MusicVolume"))));
    p.SetInstantSpeechVolume(byte(float(p.ConsoleCommand("get ini:Engine.Engine.AudioDevice SpeechVolume"))));
}

defaultproperties
{
    FovWeaponMult=1
    maxFireFrameRate=60
    maxWetFrameRate=30
}
