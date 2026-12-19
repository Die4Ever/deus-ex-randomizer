class DXREnemies extends DXREnemiesShuffle transient;

//const FactionAny = 0;// in Base
const FactionOther = 1;
const NSF = 2;
const UNATCO = 3;
const MJ12 = 4;
const Police = 5;
//const FactionsEnd = 6;// end of the factions list, defined in Base

function CheckConfig()
{
    enemy_multiplier = 1;
    min_rate_adjust = 0.3;
    max_rate_adjust = 4.0;

    AddRandomWeapon(class'#var(prefix)WeaponShuriken', 8);
    AddRandomWeapon(class'#var(prefix)WeaponPistol', 8);
    AddRandomWeapon(class'#var(prefix)WeaponStealthPistol', 6);
    AddRandomWeapon(class'#var(prefix)WeaponAssaultGun', 11);
    AddRandomWeapon(class'#var(prefix)WeaponMiniCrossbow', 5);
#ifdef gmdxnotae
    AddRandomWeapon(class'#var(prefix)#var(package).GMDXGepGun', 4);
#else
    AddRandomWeapon(class'#var(prefix)WeaponGEPGun', 4);
#endif
    AddRandomWeapon(class'#var(prefix)WeaponAssaultShotgun', 6);
    AddRandomWeapon(class'#var(prefix)WeaponEMPGrenade', 4);
    AddRandomWeapon(class'#var(prefix)WeaponFlamethrower', 4);
    AddRandomWeapon(class'#var(prefix)WeaponGasGrenade', 4);
    AddRandomWeapon(class'#var(prefix)WeaponHideAGun', 3);
    AddRandomWeapon(class'#var(prefix)WeaponLAM', 5);
    AddRandomWeapon(class'#var(prefix)WeaponLAW', 3);
    AddRandomWeapon(class'#var(prefix)WeaponNanoVirusGrenade', 4);
    AddRandomWeapon(class'#var(prefix)WeaponPepperGun', 2);
    AddRandomWeapon(class'#var(prefix)WeaponPlasmaRifle', 6);
    AddRandomWeapon(class'#var(prefix)WeaponRifle', 6);
    AddRandomWeapon(class'#var(prefix)WeaponSawedOffShotgun', 7);
    AddRandomWeapon(class'#var(prefix)WeaponProd', 3);

    AddRandomSidearm(class'#var(prefix)WeaponPistol', 8);
    AddRandomSidearm(class'#var(prefix)WeaponStealthPistol', 7);
    AddRandomSidearm(class'#var(prefix)WeaponMiniCrossbow', 3);

    AddRandomMelee(class'#var(prefix)WeaponBaton', 25);
    AddRandomMelee(class'#var(prefix)WeaponCombatKnife', 52);
    AddRandomMelee(class'#var(prefix)WeaponCrowbar', 17);
    AddRandomMelee(class'#var(prefix)WeaponSword', 6);

    AddRandomBotWeapon(class'#var(prefix)WeaponRobotMachinegun', 49);
    AddRandomBotWeapon(class'#var(prefix)WeaponRobotRocket', 10);
    AddRandomBotWeapon(class'#var(prefix)WeaponMJ12Rocket', 10);
    AddRandomBotWeapon(class'WeaponRobotPistol', 10);
    AddRandomBotWeapon(class'#var(prefix)WeaponSpiderBot', 5);
    AddRandomBotWeapon(class'#var(prefix)WeaponSpiderBot2', 5);
    AddRandomBotWeapon(class'#var(prefix)WeaponFlamethrower', 5);
    AddRandomBotWeapon(class'#var(prefix)WeaponPlasmaRifle', 5);
    AddRandomBotWeapon(class'WeaponRobotGray', 1);

    defaultOrders = 'DynamicPatrolling';

    Super.CheckConfig();

    AddRandomEnemyType(class'#var(prefix)Greasel', 4, FactionAny);
    AddRandomEnemyType(class'#var(prefix)KarkianBaby', 1, FactionAny);
    AddRandomEnemyType(class'#var(prefix)Karkian', 1, FactionAny);
    AddRandomEnemyType(class'#var(prefix)SecurityBot2', 2, FactionAny);//walker
    AddRandomEnemyType(class'#var(prefix)SecurityBot3', 2, FactionAny);//little guy from liberty island
    AddRandomEnemyType(class'DXRSecurityBot4', 2, FactionAny);//unused little guy

    AddRandomEnemyType(class'#var(prefix)UNATCOTroop', 10, UNATCO);
    AddRandomEnemyType(class'UNATCOClone1', 10, UNATCO);
    AddRandomEnemyType(class'UNATCOClone2', 10, UNATCO);
    AddRandomEnemyType(class'UNATCOClone3', 10, UNATCO);
    AddRandomEnemyType(class'UNATCOClone4', 10, UNATCO);
    AddRandomEnemyType(class'#var(prefix)RiotCop', 5, UNATCO);
    AddRandomEnemyType(class'#var(prefix)MilitaryBot', 2, UNATCO);
    AddRandomEnemyType(class'#var(prefix)SpiderBot2', 1, UNATCO);//little spider
    AddRandomEnemyType(class'UNATCOCloneAugShield1', 2, UNATCO);
    AddRandomEnemyType(class'UNATCOCloneAugTough1', 2, UNATCO);
    AddRandomEnemyType(class'UNATCOCloneAugStealth1', 2, UNATCO);

    AddRandomEnemyType(class'#var(prefix)MJ12Troop', 10, MJ12);
    AddRandomEnemyType(class'#var(prefix)MJ12Commando', 2, MJ12);
    AddRandomEnemyType(class'MJ12Clone1', 7, MJ12);// MJ12 Executioner is strong
    AddRandomEnemyType(class'MJ12Clone2', 10, MJ12);
    AddRandomEnemyType(class'MJ12Clone3', 10, MJ12);
    AddRandomEnemyType(class'MJ12Clone4', 10, MJ12);
    AddRandomEnemyType(class'#var(prefix)MilitaryBot', 2, MJ12);
    AddRandomEnemyType(class'#var(prefix)SpiderBot2', 2, MJ12);//little spider
    AddRandomEnemyType(class'#var(prefix)SpiderBot', 2, MJ12);//big spider
    AddRandomEnemyType(class'GrayBaby', 1, MJ12);
    if(dxr.dxInfo.missionNumber == 10 || dxr.dxInfo.missionNumber == 11) {
        AddRandomEnemyType(class'#var(prefix)Gray', 1, MJ12);
        AddRandomEnemyType(class'FrenchGray', 1, MJ12);
    } else {
        AddRandomEnemyType(class'#var(prefix)Gray', 2, MJ12);
    }
    AddRandomEnemyType(class'#var(prefix)MIB', 1, MJ12);
    AddRandomEnemyType(class'MJ12CloneAugShield1', 2.5, MJ12);
    AddRandomEnemyType(class'MJ12CloneAugTough1', 2.5, MJ12);
    AddRandomEnemyType(class'MJ12CloneAugStealth1', 2.5, MJ12);
#ifdef gmdx
    AddRandomEnemyType(class'MJ12Elite', 2, MJ12);
#endif
#ifdef gmdxae
    AddRandomEnemyType(class'MJ12Elite2', 2, MJ12);
#endif

    AddRandomEnemyType(class'#var(prefix)Terrorist', 10, NSF);
    AddRandomEnemyType(class'NSFClone1', 10, NSF);
    AddRandomEnemyType(class'NSFClone2', 10, NSF);
    AddRandomEnemyType(class'NSFClone3', 10, NSF);
    AddRandomEnemyType(class'NSFClone4', 10, NSF);
    AddRandomEnemyType(class'NSFThugMale', 5, NSF);
    AddRandomEnemyType(class'NSFThugMale2', 5, NSF);
    AddRandomEnemyType(class'NSFThugMale3', 5, NSF);
    AddRandomEnemyType(class'NSFCloneAugShield1', 1.5, NSF);
    AddRandomEnemyType(class'NSFCloneAugTough1', 1.5, NSF);
    AddRandomEnemyType(class'NSFCloneAugStealth1', 1.5, NSF);

    AddRandomEnemyType(class'#var(prefix)ThugMale', 5, FactionOther);
    AddRandomEnemyType(class'#var(prefix)ThugMale2', 5, FactionOther);
    AddRandomEnemyType(class'#var(prefix)ThugMale3', 5, FactionOther);
    AddRandomEnemyType(class'#var(prefix)SpiderBot2', 1, FactionOther);//little spider

    AddRandomEnemyType(class'#var(prefix)Cop', 10, Police);
    AddRandomEnemyType(class'#var(prefix)RiotCop', 10, Police);
    AddRandomEnemyType(class'#var(prefix)Doberman', 5, Police);
    AddRandomEnemyType(class'#var(prefix)SecretService', 1, Police);

    ReadConfig();
}

function FirstEntry()
{
    local PlaceholderEnemy placeholder;
    local #var(prefix)ScriptedPawn sp;

    Super.FirstEntry();

    SetSeed("DXREnemies FirstEntry");
    if(dxr.localURL == "10_PARIS_METRO" && chance_single(dxr.flags.remove_paris_mj12)) {
        MarkConvPlayed("DL_military", dxr.flagbase.GetBool('LDDPJCIsFemale')); // Above I'm showing MJ12 troops and the Paris police
        foreach AllActors(class'#var(prefix)ScriptedPawn', sp) {
            if(sp.Alliance=='mj12') {
                sp.Event='';
                sp.bHidden=true;
                sp.Destroy();
            }
        }
    }

    SwapScriptedPawns(dxr.flags.settings.enemiesshuffled, true);
    // delete placeholders after doing swaps but before doing clones
    foreach AllActors(class'PlaceholderEnemy', placeholder) {
        placeholder.Destroy();
    }
    RandoEnemies(dxr.flags.settings.enemiesrandomized, dxr.flags.settings.hiddenenemiesrandomized);
    RandoCarcasses(dxr.flags.settings.swapitems);
    GivePatrols();

    //DebugAlliances();
}

function DebugAlliances()
{
    local #var(prefix)ScriptedPawn p;

    foreach AllActors(class'#var(prefix)ScriptedPawn', p) {
        l("FixAlliances() " $ p @ p.Alliance);
        if(p.Alliance == 'Bot' || p.Alliance == 'Robot') err(p @ p.Alliance);
        l(p $ " reactions: "$ p.bLikesNeutral @ p.bHateWeapon @ p.bHateDistress @ p.bHateShot @ p.bHateInjury @ p.bHateIndirectInjury @ p.bHateCarcass);
#ifdef injections
        if(#var(prefix)Animal(p) != None) #var(prefix)Animal(p).PrintAlliances();
        else if(#var(prefix)HumanMilitary(p) != None) #var(prefix)HumanMilitary(p).PrintAlliances();
        else if(#var(prefix)HumanCivilian(p) != None) #var(prefix)HumanCivilian(p).PrintAlliances();
        else if(#var(prefix)HumanThug(p) != None) #var(prefix)HumanThug(p).PrintAlliances();
        else if(#var(prefix)Robot(p) != None) #var(prefix)Robot(p).PrintAlliances();
        else err("unknown pawn type "$p);
#endif
    }
}

function RandoEnemies(int percent, int hidden_percent)
{
    // TODO: later when hidden_percent is well tested, we can get rid of it and _perc
    local int i, _perc, num_enemies, e, new_enemies, r;
    local ScriptedPawn p;
    local ScriptedPawn enemies[128];

    l("RandoEnemies "$percent@hidden_percent@dxr.flags.settings.enemystats);
    if(percent <= 0 && hidden_percent <= 0 && dxr.flags.settings.enemystats <= 0)
        return;

    SetSeed( "RandoEnemies" );

    foreach AllActors(class'ScriptedPawn', p)
    {
#ifdef gmdx
        if( SpiderBot2(p) != None && SpiderBot2(p).bUpsideDown ) continue;
#endif
        if(!p.bImportant && #var(prefix)Robot(p) == None) {
            RandomizeSize(p);
        }

        if( !IsRelevantPawn(p.class) ) continue;
        if( HasItemSubclass(p, class'Weapon') == false ) continue;//don't randomize neutral npcs that don't already have weapons

        enemies[num_enemies++] = p;
    }

    for(e=0; e<num_enemies; e++)
    {
        p = enemies[e];
        if(p.bHasCloak && class'MenuChoice_BalanceEtc'.static.IsEnabled()) p.CloakThreshold = p.Health - 10;// make Anna and Walt cloak quickly
        _perc = percent;
        if(p.bHidden) _perc = hidden_percent;

        SetSeed("RandomizeSP " $ p.name);
        if( _perc>=100 || chance_single(_perc) ) RandomizeSP(p, _perc);
        SetSeed("CheckHelmet " $ p.name);
        CheckHelmet(p);

        if(p.bImportant && p.Tag != 'RaidingCommando') continue;
        if(p.bInvincible || p.bIsSecretGoal) continue;
        if( p.Region.Zone.bWaterZone || p.Region.Zone.bPainZone ) continue;

        SetSeed("RandomEnemy " $ p.name);
        if( _perc < 100 && chance_single(_perc) == false ) continue;

        r = rng(enemy_multiplier*100+_perc);
        for(i = r/100; i >= 0; i--) {
            SetSeed("RandomEnemy " $ p.name @ i);
            if(RandomEnemy(p, _perc) != None) new_enemies++;
        }
    }

    l("RandoEnemies num_enemies == " $ num_enemies $ ", new_enemies == " $ new_enemies $ ", percent == " $ percent);
}

function int GetFactionId(ScriptedPawn p)
{
    //Rough check by class
    switch(p.class) {
    case class'#var(prefix)UNATCOTroop':
        return UNATCO;
    case class'#var(prefix)MJ12Troop':
    case class'#var(prefix)MJ12Commando':
    case class'#var(prefix)MIB':
    case class'#var(prefix)WIB':
        return MJ12;
    case class'#var(prefix)Terrorist':
        return NSF;
    case class'#var(prefix)Cop':
    case class'#var(prefix)RiotCop':
        return Police;
    }

    //Check by alliance name
    switch(p.Alliance) {
    case 'UNATCO':
    case 'UNATCOBot':
        return UNATCO;
    case 'MJ12':
    case 'MJ12bot':
    case 'ParisMJ12Bots':
    case 'Bots_MJ12':
    case 'MIB':
    case 'spider': //Silo and OceanLab UC spider bots
    case 'spider_bots': //Vandenberg Tunnels spider bots
        return MJ12;
    case 'NSF':
    case 'Terrorist':
    case 'Terrorists':
    case 'TerroristBots':
    case 'NSFRobots':
        return NSF;
    case 'Cops':
    case 'Cop':
    case 'RiotCop':
        return Police;
    }
    return FactionOther;
}

function RandomizeSP(ScriptedPawn p, int percent)
{
    local int numWeapons,i;

    if( p == None ) return;

    l("RandomizeSP("$p$", "$percent$")");
    if( IsHuman(p.class) || dxr.flags.settings.bot_stats>0 ) {
        p.SurprisePeriod = rngrange(p.SurprisePeriod+0.1, 0.3, 1.2);
        p.GroundSpeed = rngrange(p.GroundSpeed, 0.9, 1.1);
        p.BaseAccuracy -= FClamp(rngf() * float(dxr.flags.settings.enemystats)/300.0, 0, 0.3);
        p.BaseAccuracy = FClamp(p.BaseAccuracy, 0, 2);//ensure BaseAccuracy doesn't go below 0
    }

    if(p.RaiseAlarm==RAISEALARM_BeforeAttacking && !p.bIsSecretGoal && chance_single(dxr.flags.settings.enemystats)) {
        p.RaiseAlarm = RAISEALARM_BeforeFleeing;
    }

    if( !IsHuman(p.class) && !IsCombatRobot(p.class) ) return; // only give random weapons to humans and robots
    // TODO: if p.bIsFemale then give only 1 handed weapons?
    if( p.IsA('MJ12Commando') || (!#defined(injections) && p.IsA('WIB')) ) return;

    if( IsHuman(p.class)) {
        if(!p.bImportant) {
            RemoveItem(p, class'Weapon');
            RemoveItem(p, class'Ammo');
        }

        GiveRandomWeapon(p, false, 2);
        if( chance_single(30) )
            GiveRandomWeapon(p, false, 2);
        else if( chance_single(75) )
            GiveRandomSidearm(p, false, 2);
        GiveRandomMeleeWeapon(p);
        p.SetupWeapon(false);
        ApplyAugmentiqueWeaponSkins(p);
    } else if (IsRobot(p.Class) && chance_single(dxr.flags.settings.bot_weapons)) {
        numWeapons = GetWeaponCount(p);
        if (numWeapons>0){ //Only randomize weapons on bots that start with weapons
            //Maybe it would be better if the bots *didn't* get their baseline weapons removed?
            RemoveItem(p, class'Weapon');
            RemoveItem(p, class'Ammo');

            //Since bots don't have melee weapons, they should get more ammo to compensate
            for (i=0;i<numWeapons;i++){
                GiveRandomBotWeapon(p, false, 6); //Give as many weapons as the bot defaults with
            }
            if( chance_single(50) ) //Give a chance for a bonus weapon
                GiveRandomBotWeapon(p, false, 6);
            p.SetupWeapon(false);
        }
    }
}

function ApplyAugmentiqueWeaponSkins(ScriptedPawn p)
{
#ifdef gmdxae
    local int faction;

    faction = GetFactionId(p);
    if (faction==FactionOther) return; // Not a specific faction
    if (faction==NSF) return; //NSF doesn't have specific skins, afaik

    switch(faction){
        case Police:
            if(dxr.dxInfo.missionNumber == 6){
                ApplyAugmentiqueWeaponSkinToAll(p,"hongkong");
            } else if (dxr.dxInfo.missionNumber == 8) {
                ApplyAugmentiqueWeaponSkinToAll(p,"riot");
            }
            break;
        case UNATCO:
            ApplyAugmentiqueWeaponSkinToAll(p,"unatco");
            break;
        case MJ12:
            ApplyAugmentiqueWeaponSkinToAll(p,"mj12");
            break;
        case NSF: //No specific skins currently
        case FactionOther: //"Anything else", nothing specific
            break;
    }
#endif
}

function ApplyAugmentiqueWeaponSkinToAll(ScriptedPawn p, string SkinName)
{
#ifdef gmdxae
    local Inventory inv;
    local DeusExWeapon dxw;
    local WeaponSkinManagerBase skinman;

    skinman = class'WeaponSkinManagerBase'.static.GetManager(self);
    if (skinman==None) return;

    for (inv=p.Inventory;inv!=None;inv=inv.Inventory){
        dxw = DeusExWeapon(inv);
        if (dxw!=None){
            if (dxw.currentWeaponSkin!="default") continue; //If something is already set, skip it
            dxw.currentWeaponSkin = SkinName;
            skinman.UpdateWeaponSkinTextures(dxw);
            skinman.ApplyWeaponSkin(dxw,false);
        }
    }

#endif
}

function CheckHelmet(ScriptedPawn p)
{
    local int helmet_chance, visor_chance;
    if(dxr.flags.settings.enemystats <= 0) return;
    if(p.Mesh != LodMesh'DeusExCharacters.GM_Jumpsuit') return;
    // tough augs don't need helmets
    if(NSFCloneAugTough1(p) != None || UNATCOCloneAugTough1(p) != None || MJ12CloneAugTough1(p) != None) return;

    // divide chances by 2 to lean towards vanilla
    // that way the game gets harder as you progress to enemies that typically have helmets

    helmet_chance = dxr.flags.settings.enemystats / 2;
    if(#defined(injections)) {// visors only work in vanilla due to our change in ScriptedPawn, so leave the chance to 0 for other mods
        visor_chance = max(dxr.flags.settings.enemystats * 0.3, 1);
        if(HasItem(p, class'#var(prefix)WeaponPepperGun') || HasItem(p, class'#var(prefix)WeaponGasGrenade')) {
            visor_chance = 100;
        }
    }

    // augs shouldn't get visors that cover their face
    if(NSFCloneAugStealth1(p) != None || NSFCloneAugTough1(p) != None || NSFCloneAugShield1(p) != None
        || UNATCOCloneAugStealth1(p) != None || UNATCOCloneAugTough1(p) != None || UNATCOCloneAugShield1(p) != None
        || MJ12CloneAugStealth1(p) != None || MJ12CloneAugTough1(p) != None || MJ12CloneAugShield1(p) != None
    ) {
        visor_chance = 0;
    }

    if(visor_chance == 100) {
        helmet_chance = 100;
    }

    switch(p.MultiSkins[6]) {
    case Texture'DeusExItems.Skins.PinkMaskTex':
    case Texture'DeusExCharacters.Skins.GogglesTex1':
        // add helmet
        if(chance_single(helmet_chance)) {
            if(rngb())
                p.MultiSkins[6] = Texture'#var(package).DXRandoPawns.NSFHelmet';
            else
                p.MultiSkins[6] = Texture'#var(package).DXRandoPawns.PlainRiotHelmet';
            if(chance_single(visor_chance)) {
                p.Texture = Texture'DeusExCharacters.Skins.VisorTex1';
            }

            //Update other mods that track if pawns have helmets
            #ifdef gmdx
            p.bHasHelmet=True;
            #elseif vmd
            if (VMDBufferPawn(p)!=None){
                //Would normally get updated by CheckForHelmets()
                VMDBufferPawn(p).bHasHelmet=True;
            }
            #endif
        }
        break;
    default:
        helmet_chance = (helmet_chance+100) / 2; // enemies that normally have helmets are more likely to keep their helmet than lose it
        // remove helmet
        if(!chance_single(helmet_chance)) {
            p.MultiSkins[5] = Texture'DeusExItems.Skins.GrayMaskTex';
            p.MultiSkins[6] = Texture'DeusExItems.Skins.PinkMaskTex';
            p.Texture = Texture'DeusExItems.Skins.PinkMaskTex';

            //Update other mods that track if pawns have helmets
            #ifdef gmdx
            p.bHasHelmet=False;
            #elseif vmd
            if (VMDBufferPawn(p)!=None){
                //Would normally get updated by CheckForHelmets()
                VMDBufferPawn(p).bHasHelmet=False;
            }
            #endif

        } else if(chance_single(visor_chance)) {
            p.Texture = Texture'DeusExCharacters.Skins.VisorTex1';
            if(p.MultiSkins[6]==Texture'DeusExCharacters.Skins.MJ12TroopTex4'){
                //Remove the vanilla goggles if they get a visor
                p.MultiSkins[5] = Texture'DeusExItems.Skins.PinkMaskTex'; //The "Glass" of the visor
                p.MultiSkins[6]=Texture'#var(package).DXRandoPawns.MJ12TroopTex4NoGoggles'; //The frame of the visor
            }
        }
    }
    #ifdef vmd2
    if (VMDBufferPawn(p)!=None){
        VMDBufferPawn(p).PostSpecialStatCheck();
    }
    #endif
}

function AddDXRCredits(CreditsWindow cw)
{
    local int i, f;
    local string weaponName, factionName;
    local string factHeaders[6],factTexts[6],hdrs[3],texts[3];
    #ifdef injections
    local CreditsWindow ncw;
    ncw=cw;
    #else
    local NewGamePlusCreditsWindow ncw;
    ncw = NewGamePlusCreditsWindow(cw);
    #endif

    if(dxr.flags.IsZeroRando()) return;

    for(f=FactionAny+1; f<FactionsEnd; f++) {
        switch(f) {
        case FactionOther:
            factionName = "Other";
            break;
        case NSF:
            factionName = "NSF";
            break;
        case UNATCO:
            factionName = "UNATCO";
            break;
        case MJ12:
            factionName = "MJ12";
            break;
        case Police:
            factionName = "Police";
            break;
        default:
            factionName = "Faction "$f;
        }
        //cw.PrintHeader( dxr.flags.settings.enemiesrandomized $ "% Added Enemies for "$factionName);
        factHeaders[f]= factionName;
        factTexts[f]="";
        for(i=0; i < ArrayCount(_randomenemies); i++) {
            if( _randomenemies[i].type == None || _randomenemies[i].faction != f ) continue;
            //cw.PrintText(_randomenemies[i].type.default.FamiliarName $ ": " $ FloatToString(_randomenemies[i].chance, 1) $ "%" );
            factTexts[f] = factTexts[f] $ _randomenemies[i].type.default.FamiliarName $ ": " $ FloatToString(_randomenemies[i].chance, 1) $ "% |n";
        }
        //cw.PrintLn();
    }

    //Show the factions in a column format so they don't take up so much space
    cw.PrintHeader( dxr.flags.settings.enemiesrandomized $ "% Added Enemies for Factions");

    hdrs[0]=factHeaders[NSF];
    hdrs[1]=factHeaders[UNATCO];
    hdrs[2]=factHeaders[MJ12];
    texts[0]=factTexts[NSF];
    texts[1]=factTexts[UNATCO];
    texts[2]=factTexts[MJ12];
    ncw.PrintColumns(hdrs,texts);

    hdrs[0]=factHeaders[Police];
    hdrs[1]=factHeaders[FactionOther];
    hdrs[2]="";
    texts[0]=factTexts[Police];
    texts[1]=factTexts[FactionOther];
    texts[2]="";
    ncw.PrintColumns(hdrs,texts);

    cw.PrintLn();
    cw.PrintLn();

    cw.PrintHeader("Extra Weapons");

    hdrs[0]="Extra Weapons For Enemies";
    texts[0]="";
    for(i=0; i < ArrayCount(_randomweapons); i++) {
        if( _randomweapons[i].type == None ) continue;
        texts[0]=texts[0]$_randomweapons[i].type.default.ItemName $ ": " $ FloatToString(_randomweapons[i].chance, 1) $ "% |n";
    }

    hdrs[1]="Melee Weapons For Enemies";
    texts[1]="";
    for(i=0; i < ArrayCount(_randommelees); i++) {
        if( _randommelees[i].type == None ) continue;
        texts[1]=texts[1]$_randommelees[i].type.default.ItemName $ ": " $ FloatToString(_randommelees[i].chance, 1) $ "% |n";
    }

    //We'll bundle randomized bot weapons into the same column as melee weapons
    //to give more width per column and melee and robot weapons are short lists
    hdrs[2]="";
    texts[2]="";
    if(dxr.flags.settings.bot_weapons!=0) {
        hdrs[2]="Extra Weapons For Robots";
        for(i=0; i < ArrayCount(_randombotweapons); i++) {
            if( _randombotweapons[i].type == None ) continue;
            weaponName = GetBotWeaponName(_randombotweapons[i].type);
            texts[2]=texts[2]$weaponName $ ": " $ FloatToString(_randombotweapons[i].chance, 1) $ "% |n";
        }
    }

    ncw.PrintTeeColumns(hdrs,texts);
    cw.PrintLn();
}

function String GetBotWeaponName(class<DeusExWeapon> type)
{
    local String weaponName;
    switch(type){
        case class'WeaponRobotMachinegun':
            return "Robot Machine Gun";
        case class'WeaponRobotRocket':
            return "Robot Rocket";
        case class'WeaponMJ12Rocket':
            return "MJ12 Commando Rocket";
        case class'WeaponSpiderBot':
            return "Big Spiderbot Zap";
        case class'WeaponSpiderBot2':
            return "Small Spiderbot Zap";
        default:
            weaponName = type.default.ItemName;
            if (InStr(weaponName,"DEFAULT WEAPON NAME")!=-1){  //Many NPC weapons don't have proper names set
                weaponName = String(type.default.Class);
            }
            return weaponName;
    }
}
