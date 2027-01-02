class DXRFixupM01 extends DXRFixup;

var bool statueMissionComplete;

//#region Post First Entry
function PostFirstEntryMapFixes()
{
    local DeusExMover m;
    local BlockPlayer bp;
    local bool RevisionMaps;
    local int RevMapsVersion;

    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());
    RevMapsVersion = class'DXRMapVariants'.static.RevisionMapVersion(player());

    switch(dxr.localURL) {
    case "01_NYC_UNATCOISLAND":
        if(class'MenuChoice_BalanceMaps'.static.MinorEnabled()) {
            if (!RevisionMaps || RevMapsVersion<2){
                AddBox(class'#var(prefix)CrateUnbreakableSmall', vectm(6720.866211, -3346.700684, -445.899597));// electrical hut
            } else {
                //Echelon maps move where the bunker is, but the same potential issue exists
                AddBox(class'#var(prefix)CrateUnbreakableSmall', vectm(4530,-930,-445));// electrical bunker, now under the statue
            }
        }

        if(class'MenuChoice_FixGlitches'.default.enabled && class'MenuChoice_BalanceMaps'.static.MinorEnabled()) { // GLITCHFIX-13
            foreach AllActors(class'DeusExMover', m, 'UN_maindoor') {
                m.bBreakable = false;
                m.bPickable = false;
                m.bIsDoor = false;// this prevents Lloyd from opening the door
            }
        }

        if(class'MenuChoice_BalanceMaps'.static.AllEnabled()) {
            foreach AllActors(class'BlockPlayer', bp) {
                if(bp.Group == 'waterblock') {
                    bp.bBlockPlayers = false;
                }
            }
        }

        SetAllLampsState(,, false, vect(-5724.620605, 1435.543213, -79.614632), 0.01);
        SetAllLampsState(,, false, vect(3313.0954215, -1662.294768, -176.938141), 0.01);
        break;

    case "01_NYC_UNATCOHQ":
        FixUNATCORetinalScanner();
        PreventUNATCOZombieDanger();
        break;
    }
}
//#endregion


//#region Pre First Entry
function PreFirstEntryMapFixes()
{
    local #var(prefix)MapExit exit;
    local #var(prefix)NYPoliceBoat b;
    local #var(prefix)GuntherHermann gunther;
    local #var(prefix)HumanCivilian hc;
    local #var(prefix)OrdersTrigger ot;
    local #var(prefix)AllianceTrigger at;
    local #var(prefix)FlagTrigger ft;
    local #var(prefix)ComputerPublic compublic;
    local #var(prefix)WeaponShuriken tk;
    local #var(prefix)Female2 shannon;
    local #var(prefix)InformationDevices id;
    local #var(prefix)DatalinkTrigger dlt;
    local #var(prefix)TerroristCommander leo;
    local #var(prefix)SecurityBot2 sb2;
#ifdef gmdx
    local SpecialCaseTrigger sct;
#endif
    local bool VanillaMaps;
    local bool RevisionMaps;
    local int RevMapsVersion;
#ifdef injections
    local #var(prefix)Newspaper np;
    local class<#var(prefix)Newspaper> npClass;
    local DXRHoverHint hoverHint;
    npClass = class'#var(prefix)Newspaper';
#else
    local DXRInformationDevices np;
    local class<DXRInformationDevices> npClass;
    npClass = class'DXRInformationDevices';
#endif

    VanillaMaps = class'DXRMapVariants'.static.IsVanillaMaps(player());
    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());
    RevMapsVersion = class'DXRMapVariants'.static.RevisionMapVersion(player());


    switch(dxr.localURL) {
    //#region UNATCO Island
    case "01_NYC_UNATCOISLAND":
        FixHarleyFilben();

        if (!#defined(vanilla)){
            //Start a timer to see if we need to kill any leftover clones when the mission is done
            //Vanilla will use the logic in DXRMission01 (The modified mission script)
            SetTimer(1.0, True);
        }

        //Requesting Fearless Leo
        foreach AllActors(class'#var(prefix)TerroristCommander', leo) {
            RemoveFears(leo);
        }

        //Move this Joe Greene article from inside HQ to outside on the island
        if (VanillaMaps || RevMapsVersion < 2) { //Original maps or first version of Revision Maps
            npClass.static.SpawnInfoDevice(self,class'#var(prefix)NewspaperOpen',vectm(7297,-3204.5,-373),rotm(0,0,0,0),'01_Newspaper06');//Forklift in bunker
            npClass.static.SpawnInfoDevice(self,class'#var(prefix)NewspaperOpen',vectm(3163,-1298,-207),rotm(0,0,0,0),'01_Newspaper06');//Backroom near jail
        } else if (RevMapsVersion==2) { //Echelon maps
            npClass.static.SpawnInfoDevice(self,class'#var(prefix)NewspaperOpen',vectm(4665,-1485,-380),rotm(0,0,0,0),'01_Newspaper06');//Forklift in bunker
            npClass.static.SpawnInfoDevice(self,class'#var(prefix)NewspaperOpen',vectm(3190,-1620,-172),rotm(0,0,0,0),'01_Newspaper06');//Backroom near jail
        }

        foreach AllActors(class'#var(prefix)MapExit',exit){break;}
        foreach AllActors(class'#var(prefix)NYPoliceBoat',b) {
            class'DXRTeleporterHoverHint'.static.Create(self, "", b.Location, b.CollisionRadius+5, b.CollisionHeight+5, exit,, true);
            break;
        }

        class'GuntherWeaponMegaChoice'.static.Create(Player());
        foreach AllActors(class'#var(prefix)GuntherHermann',gunther){
            //Make sure he has ammo for Assault Rifle (7.62mm), Stealth Pistol(10mm), Pistol (10mm)
            GiveItem(gunther, class'Ammo762mm',300);
            GiveItem(gunther, class'Ammo10mm',150);
            break;
        }

        // Prevent Gunther from going to WaitingFor orders if you talk to him before going to his cell door
        // (aka if you spawn in his cell)
        foreach AllActors(class'#var(prefix)OrdersTrigger',ot){
            if (ot.Orders=='WaitingFor' && ot.Event=='GuntherHermann'){
                ot.SetCollision(False,False,False); //You no longer interact directly with the OrdersTrigger
                ot.Tag='GuntherWaitingOrders';

                //Instead you will interact with this FlagTrigger to conditionally hit the OrdersTrigger instead
                ft=Spawn(class'#var(prefix)FlagTrigger',,,ot.Location);
                ft.SetCollisionSize(ot.CollisionRadius,ot.CollisionHeight);
                ft.Event='GuntherWaitingOrders';
                ft.bSetFlag=False;
                ft.bTrigger=True;
                ft.FlagName='GuntherRescued_Played'; //Only trigger the orders if you have *not* talked to Gunther yet
                ft.flagValue=False;
            }
        }

        //Gunthers alliances will change when you give him a weapon.  Typically this alliance trigger gets hit when you walk through the door,
        //but now it will be triggered by the conversation with him when he is given a weapon and tries to escape.
        foreach AllActors(class'#var(prefix)AllianceTrigger', at,'GuntherFreed'){
            //The alliance trigger has the tag GuntherFreed, but nothing actually hits that.  Switch it to GuntherAttacks, which
            //gets hit at the end of his conversation.
            at.Tag='GuntherAttacks';

            //Remove collision so he *only* goes hostile after talking to him, in case there are swarms of guys and
            //he goes nutso trying to fight them before talking to you.
            at.SetCollision(False,False,False);
        }


        if (class'MenuChoice_BalanceMaps'.static.ModerateEnabled()){
            //Leo will no longer directly be ordered to attack the player, he will just go hostile and face them
            //This prevents him from breaking stealth
            foreach AllActors(class'#var(prefix)OrdersTrigger',ot,'TerroristCommanderAttacks'){
                class'FacePlayerTrigger'.static.Create(self,'TerroristCommanderAttacks','TerroristCommander',ot.Location);
                class'DrawWeaponTrigger'.static.Create(self,'TerroristCommanderAttacks','TerroristCommander',ot.Location,true);

                at = Spawn(class'#var(injectsprefix)AllianceTrigger',,'TerroristCommanderAttacks',ot.Location);
                at.SetCollision(False,False,False);
                at.Event='TerroristCommander';
                at.Alliance='Leader';
                at.Alliances[0].allianceName='Player';
                at.Alliances[0].allianceLevel=-1.0;
                at.Alliances[0].bPermanent=true;

                ot.Destroy();
                break;
            }
        }

        HandleGMDXSpecialCaseTrigger(true);
    #ifdef gmdx
        foreach AllActors(class'SpecialCaseTrigger',sct,'SpecialCaseTrigger2'){
            //Detach the SCT at the top of the trigger so it can be hit by the timer at the end of the mission and handled correctly
            sct.Tag='EndSpecialCaseTrigger';
            sct.SetCollision(false,false,false); //Just to be safe
        }
    #endif

        if (#defined(gmdx)){
            //GMDX leaves the SecurityBot2 on the docks with no alliance set for NSFRobots, which means it can temporarily become
            //allied with it if it feels slighted in some way.  The bot on the other side of the island is actively hostile to
            //NSFRobots, and the one on the dock is hostile to it in vanilla, so it's like GMDX just took the alliance away by
            //accident maybe?  There'd be no real reason to get rid of it, as far as I can tell.
            foreach AllActors(class'#var(prefix)SecurityBot2',sb2){
                if (sb2.Alliance!='UNATCO') continue; //Just in case, but shouldn't be necessary
                ChangeInitialAlliance(sb2,'NSFRobots',-1,true);
                sb2.ChangeAlly('NSFRobots',-1,true);
            }
        }

        if (VanillaMaps || RevMapsVersion < 2) { //Original maps or first version of Revision Maps
            Spawn(class'PlaceholderItem',,, vectm(2378.5,-10810.9,-857)); //Sunken Ship
            Spawn(class'PlaceholderItem',,, vectm(2436,-10709.4,-857)); //Sunken Ship
            Spawn(class'PlaceholderContainer',,, vectm(1376,-9952.5,-271)); //Harley's house
            Spawn(class'PlaceholderItem',,, vectm(2702.5,-7721.7,-229)); //On boxes near Harley
            Spawn(class'PlaceholderItem',,, vectm(2373,-5003,-69)); //Boxes near ramp to Harley
            Spawn(class'PlaceholderItem',,, vectm(-2962.8,-1355,-53)); //Boxes near front of Statue
            Spawn(class'PlaceholderItem',,, vectm(-2838.7,1359.7,-53)); //Boxes near UNATCO HQ
            Spawn(class'PlaceholderItem',,, vectm(-4433.66,3103.38,-65)); //Concrete gate support at UNATCO HQ
            Spawn(class'PlaceholderItem',,, vectm(-4834.4,3667,-105)); //Bench in front of UNATCO
            Spawn(class'PlaceholderItem',,, vectm(-2991,5328.5,-131)); //Medbot crate near starting dock
            Spawn(class'PlaceholderItem',,, vectm(7670,737.7,-120)); //Medbot crate near Harley
            Spawn(class'PlaceholderItem',,, vectm(8981,26.9,-64)); //Boxes out front of bunker
            Spawn(class'PlaceholderItem',,, vectm(1750.75,275.7,-117.7)); //Near display of Statue torch
            Spawn(class'PlaceholderItem',,, vectm(5830.8,-344,539)); //Near statue head

            class'PlaceholderEnemy'.static.Create(self,vectm(-2374,543,-92), 17272, 'Standing'); //Next to hut, facing south dock
            class'PlaceholderEnemy'.static.Create(self,vectm(-1211,198,-92), 25408, 'Standing'); //Boxes between hut and statue front door
            class'PlaceholderEnemy'.static.Create(self,vectm(-1843,5063,-96)); //Corner near top of south dock
            class'PlaceholderEnemy'.static.Create(self,vectm(-3020,1878,-96)); //boxes next door to UNATCO HQ
            class'PlaceholderEnemy'.static.Create(self,vectm(86,3088,-96)); //diagonal path to right of statue front door
            class'PlaceholderEnemy'.static.Create(self,vectm(2879,4083,-96)); //Southeast of statue
            class'PlaceholderEnemy'.static.Create(self,vectm(6500,4609,-92)); //Eastish of statue
            class'PlaceholderEnemy'.static.Create(self,vectm(9398,2403,-92)); //ENE-ish of statue
            class'PlaceholderEnemy'.static.Create(self,vectm(7705,-2019,79)); //Top of bunker
            class'PlaceholderEnemy'.static.Create(self,vectm(6618,-1526,320)); //On top of boxes next to bunker
            class'PlaceholderEnemy'.static.Create(self,vectm(2842,-3539,-96)); //Near North dock
            class'PlaceholderEnemy'.static.Create(self,vectm(-1713,-5775,-92)); //Northwest of statue
            class'PlaceholderEnemy'.static.Create(self,vectm(1402,56,800)); //Base of statue, west side
            class'PlaceholderEnemy'.static.Create(self,vectm(2231,985,1088)); //Top of Base of statue, southwest side
            class'PlaceholderEnemy'.static.Create(self,vectm(3777,-689,1088)); //Top of Base of statue, northeast side
            class'PlaceholderEnemy'.static.Create(self,vectm(4111,3260,512)); //Base of statue, Southeast corner
            class'PlaceholderEnemy'.static.Create(self,vectm(-229,1438,512)); //Base of statue, west side
            class'PlaceholderEnemy'.static.Create(self,vectm(2766,317,2528), 0, 'Standing'); //Top of statue, near Leo

        } else {
            Spawn(class'PlaceholderItem',,, vectm(2378.5,-10810.9,-857)); //Sunken Ship
            Spawn(class'PlaceholderItem',,, vectm(2436,-10709.4,-857)); //Sunken Ship
            Spawn(class'PlaceholderContainer',,, vectm(1376,-9952.5,-271)); //Harley's house
            Spawn(class'PlaceholderItem',,, vectm(2702.5,-7721.7,-229)); //On boxes near Harley
            Spawn(class'PlaceholderItem',,, vectm(1150,-5980,-98)); //Bench near ramp to Harley
            Spawn(class'PlaceholderItem',,, vectm(-2690,-1060,-86)); //Box near front of Statue
            Spawn(class'PlaceholderItem',,, vectm(-2838.7,1359.7,-53)); //Boxes near UNATCO HQ
            Spawn(class'PlaceholderItem',,, vectm(-4433.66,3103.38,-65)); //Concrete gate support at UNATCO HQ
            Spawn(class'PlaceholderItem',,, vectm(-5100,3880,-52)); //Box in front of UNATCO
            Spawn(class'PlaceholderItem',,, vectm(-3000,5225,-130)); //Medbot crate near starting dock
            Spawn(class'PlaceholderItem',,, vectm(3210,4000,-100)); //Other crate kind of near Harley
            Spawn(class'PlaceholderItem',,, vectm(8940,-25,-95)); //Benches out front of bunker
            Spawn(class'PlaceholderItem',,, vectm(825,790,-70)); //Boxes near display of Statue torch
            Spawn(class'PlaceholderItem',,, vectm(5830.8,-344,539)); //Near statue head

            class'PlaceholderEnemy'.static.Create(self,vectm(-2374,543,-92), 17272, 'Standing'); //Next to hut, facing south dock
            class'PlaceholderEnemy'.static.Create(self,vectm(-1211,198,-92), 25408, 'Standing'); //Boxes between hut and statue front door
            class'PlaceholderEnemy'.static.Create(self,vectm(-1125,5705,-89)); //Corner near top of south dock
            class'PlaceholderEnemy'.static.Create(self,vectm(-3020,1878,-96)); //boxes next door to UNATCO HQ
            class'PlaceholderEnemy'.static.Create(self,vectm(86,3088,-96)); //diagonal path to right of statue front door
            class'PlaceholderEnemy'.static.Create(self,vectm(2879,4083,-96)); //Southeast of statue
            class'PlaceholderEnemy'.static.Create(self,vectm(6500,4609,-92)); //Eastish of statue
            class'PlaceholderEnemy'.static.Create(self,vectm(7983,2272,-89)); //ENE-ish of statue, near bench
            class'PlaceholderEnemy'.static.Create(self,vectm(5989,-1590,147)); //Top of bunker
            class'PlaceholderEnemy'.static.Create(self,vectm(6592,-2548,50)); //On top of boxes next to bunker
            class'PlaceholderEnemy'.static.Create(self,vectm(2842,-3539,-96)); //Near North dock
            class'PlaceholderEnemy'.static.Create(self,vectm(-1713,-5775,-92)); //Northwest of statue
            class'PlaceholderEnemy'.static.Create(self,vectm(1402,56,800)); //Base of statue, west side
            class'PlaceholderEnemy'.static.Create(self,vectm(2231,985,1088)); //Top of Base of statue, southwest side
            class'PlaceholderEnemy'.static.Create(self,vectm(3777,-689,1088)); //Top of Base of statue, northeast side
            class'PlaceholderEnemy'.static.Create(self,vectm(4111,3260,512)); //Base of statue, Southeast corner
            class'PlaceholderEnemy'.static.Create(self,vectm(-229,1438,512)); //Base of statue, west side
            class'PlaceholderEnemy'.static.Create(self,vectm(2766,317,2528), 0, 'Standing'); //Top of statue, near Leo
        }

        break;
    //#endregion

    //#region UNATCO HQ
    case "01_NYC_UNATCOHQ":
        FixUNATCOCarterCloset();
        MakeTurretsNonHostile(); //Revision has hostile turrets near jail
        SpeedUpUNATCOFurnaceVent();
        FixUNATCOJailCells(dxr.dxinfo.missionNumber);
        BlockEchelonUNATCOAreas(dxr.dxinfo.missionNumber);

        foreach AllActors(#switch(injections: class'Newspaper', class'DXRInformationDevices'), np)
        {
            //Make both Joe Greene articles in HQ the same one
            if (np.textTag=='01_Newspaper06'){
                SetInfoDeviceTextTag(np,'01_Newspaper08');
            }
        }

        //To change it so Manderley will brief you if you talked to Sam and Jaime (instead of actually getting equipment from Sam)
        SetTimer(1.0, True);

        if (VanillaMaps) {
            foreach AllActors(class'#var(prefix)ComputerPublic', compublic) {
                compublic.bCollideWorld = false;
                compublic.SetLocation(vectm(741.36, 1609.34, 298.0));
                compublic.SetRotation(rotm(0, -16384, 0, GetRotationOffset(class'#var(prefix)ComputerPublic')));
                compublic.TextPackage = "#var(package)";
                if(dxr.flags.IsHalloweenMode()) compublic.BulletinTag = '01_BulletinMenuHalloween';
                else compublic.BulletinTag = '01_BulletinMenu';
                break;
            }

            //Add a switch behind the front desk door, in case Crowd Control swaps you in there
            //There's a button to open the door in every other version of UNATCO HQ except this one
            AddSwitch(vect(-2115,494.5,610), rot(0, -16385, 0), 'cannotopen');

            class'FakeMirrorInfo'.static.Create(self,vectm(2430,1872,-80),vectm(2450,2060,-16)); //Mirror window at level 4 entrance
        } else {//
            if (RevisionMaps && RevMapsVersion < 2){
                //The original Revision maps have a goofy mannequin in Anna's office with throwing knives in it
                foreach AllActors(class'#var(prefix)WeaponShuriken',tk){
                    tk.bIsSecretGoal=true; //Keep the throwing knives in Anna's mannequin
                }
                class'FakeMirrorInfo'.static.Create(self,vectm(2475,1872,-80),vectm(2450,2064,-16)); //Mirror window at level 4 entrance
            }
        }


        if (dxr.flagbase.GetBool('LDDPJCIsFemale')){ //Make sure Shannon is still around for LDDP
            //Make sure she has a tag that isn't the default, or else she'll be deleted by the LDDP mission script
            //LDDP actually already has lines for talking to her when you're FemJC, so no conversation tweaks needed

            foreach AllActors(class'#var(prefix)Female2',shannon){break;} //Find Shannon
            if (shannon!=None){
                shannon.SetLocation(vectm(90,-615,45)); //Move her to the couches opposite the bathrooms (same in vanilla and Revision)
                shannon.SetRotation(rotm(0,16384,0,GetRotationOffset(class'#var(prefix)Female2')));
                shannon.Tag = 'shannon'; //The LDDP mission script looks for tag 'Female2' to remove her
                shannon.SetOrders('Sitting');
            }
        }

        if (AddSaveReminderCube()){
            SpawnDatacubePlaintext(vectm(-215,1240,288),rot(0,0,0),FixedSaveReminderCubeText(),"FixedSaveReminder",true);
        }

        if (#defined(vanilla)){
            //Only do this in vanilla, just to be safe
            foreach AllActors(class'#var(prefix)InformationDevices', id){
                if (!(id.TextTag=='01_Datacube10' && id.TextPackage=="DeusExText")) continue;

                if ( class'DXRMenuScreenNewGame'.static.HasLDDPInstalled() == false ){
                    //If you don't have LDDP installed, this text tag won't exist
                    //(It's the one that explains why JC and Paul aren't the same gender)
                    //Just delete it, so it doesn't change the randomization between the
                    //mirrored and unmirrored maps.  The datacube will always exist in the
                    //mirrored map, regardless of LDDP being installed or not.
                    id.Destroy();
                }
            }
        }

        foreach AllActors(class'#var(prefix)DatalinkTrigger',dlt){
            if (dlt.datalinkTag!='DL_WarmCold') continue;
            dlt.bTriggerOnceOnly=False;
            break;
        }

        //Spawn some placeholders for new item locations
        if (VanillaMaps || RevMapsVersion < 2) { //Original maps or first version of Revision Maps
            Spawn(class'PlaceholderItem',,, vectm(363.284149, 344.847, 50.32)); //Womens bathroom counter
            Spawn(class'PlaceholderItem',,, vectm(211.227, 348.46, 50.32)); //Mens bathroom counter
            Spawn(class'PlaceholderItem',,, vectm(982.255,1096.76,-7)); //Jaime's desk
            Spawn(class'PlaceholderItem',,, vectm(-307.8,-1122,-7)); //Anna's Desk
            Spawn(class'PlaceholderItem',,, vectm(-138.5,-790.1,-1.65)); //Anna's bookshelf
            if (VanillaMaps){
                Spawn(class'PlaceholderItem',,, vectm(-27,1651.5,291)); //Breakroom table
                Spawn(class'PlaceholderItem',,, vectm(602,1215.7,295)); //Kitchen Counter

                Spawn(class'PlaceholderItem',,, vectm(2033.8,1979.9,-85)); //Near MJ12 Door
                Spawn(class'PlaceholderItem',,, vectm(2148,2249,-85)); //Near MJ12 Door
                Spawn(class'PlaceholderItem',,, vectm(2433,1384,-85)); //Near MJ12 Door
                Spawn(class'PlaceholderContainer',,, vectm(2384,1669,-95)); //MJ12 Door
            } else {
                //Revision Kitchen/Breakroom is in a different location
                Spawn(class'PlaceholderItem',,, vectm(295,1385,485)); //Breakroom table
                Spawn(class'PlaceholderItem',,, vectm(765,1500,440)); //Kitchen Counter

                //Level 4/MJ12 Lab area is blocked off in Revision, these are alternate locations for those placeholders
                Spawn(class'PlaceholderItem',,, vectm(110,-1050,-20)); //Desk at entrance to jail area
                Spawn(class'PlaceholderItem',,, vectm(1280,-180,-55)); //Next to couch/plant outside medical
                Spawn(class'PlaceholderItem',,, vectm(1335,300,-35)); //Under desk near medical beds
                Spawn(class'PlaceholderContainer',,, vectm(1490,975,-20)); //Near blocked door down to level 4

            }
            Spawn(class'PlaceholderItem',,, vectm(-672.8,1261,473)); //Upper Left Office desk
            Spawn(class'PlaceholderContainer',,, vectm(-1187,-1154,-31)); //Behind Jail Desk
            Spawn(class'PlaceholderContainer',,, vectm(-383.6,1376,273)); //JC's Office

        } else { //Echelon Maps, so different from the previous maps that everything needs a new spot

            Spawn(class'PlaceholderItem',,, vectm(400,432,52)); //Womens bathroom counter
            Spawn(class'PlaceholderItem',,, vectm(234,418,52)); //Mens bathroom counter
            Spawn(class'PlaceholderItem',,, vectm(936,1003,-6)); //Jaime's desk
            Spawn(class'PlaceholderItem',,, vectm(-1132,1000,298)); //Anna's Desk
            Spawn(class'PlaceholderItem',,, vectm(-1026,-10,298)); //Gunther's Desk

            //Revision Kitchen/Breakroom is in a different location
            Spawn(class'PlaceholderItem',,, vectm(700,1820,300)); //Breakroom table
            Spawn(class'PlaceholderItem',,, vectm(891,1384,317)); //Kitchen Counter

            //Level 4/MJ12 Lab area is blocked off in Revision, these are alternate locations for those placeholders
            Spawn(class'PlaceholderItem',,, vectm(-691,-1102,0)); //Desk at entrance to jail area
            Spawn(class'PlaceholderItem',,, vectm(1230,-211,-50)); //Next to couch/plant outside medical
            Spawn(class'PlaceholderItem',,, vectm(1350,425,-50)); //Under desk near medical beds
            Spawn(class'PlaceholderContainer',,, vectm(1562,944,-30)); //Near blocked door down to level 4

            Spawn(class'PlaceholderItem',,, vectm(-1304,956,456)); //Upper Left Office table between chairs
            Spawn(class'PlaceholderContainer',,, vectm(-852,-995,-30)); //Behind Jail Desk
            Spawn(class'PlaceholderContainer',,, vectm(-583,1096,275)); //JC's Office

        }

        break;
        //#endregion
    }
}
//#endregion

function bool AddSaveReminderCube()
{
#ifdef injections
    local DXRAutosave m;

    m = DXRAutosave(class'DXRAutosave'.static.Find());

    if (m==None) return false;

    return (m.IsFixedSaves() || m.IsLimitedSaves());
#else
    return false;
#endif
}

function string FixedSaveReminderCubeText()
{
#ifdef injections
    local string msg;
    local DXRAutosave m;

    m = DXRAutosave(class'DXRAutosave'.static.Find());

    if (m==None) return "";

    msg = "Hey JC,|n|n";

    if (m.IsFixedSaves()){
        msg = msg $ "Remember that you can only log your mission progress when you're at a computer.  That's any computer, be it a personal computer, security computer, public news terminal, or even an ATM.  "$"It might be worth making a save here in HQ before heading out on your next assignment.  Never know when you might next encounter a suitable computer.|n|n";
    }

    if (m.IsLimitedSaves()){
        msg = msg $ "We've developed a new device called a \"Memory Containment Unit\" (also known as an MCU) which can be used when you want to log your mission progress.  You will need MCUs"$" every time you want to log your progress and won't be able to do so if you don't have enough.  We've scattered them around everywhere we operate, so take a look around to see if you can find any additional units you might need.|n|n";
    }

    msg = msg $ "  -Alex";

    return msg;
#else
    return "";
#endif
}

function HandleGMDXSpecialCaseTrigger(bool start)
{
#ifdef gmdx
    local SpecialCaseTrigger sct;
    local #var(PlayerPawn) p;
    local bool triggered;
    local float oldCombatDiff;
    local name target;

    if (start)
        target='PaulRunningToPlayer';
    else
        target='EndSpecialCaseTrigger'; //Renamed by PreFirstEntry from SpecialCaseTrigger2, to detach it from the Trigger

    //The start one does stuff like deleting some pawn(s?), opening the gate near the dock,
    //and turning on some lights.  Why is this in a trigger and not just the
    //mission script?  This thing sucks, lol

    //The end one is near the top of the statue and TODO

    p = Player();

    //We need to use the gmdx_difficulty configured CombatDifficulty instead
    //of the real one, so we should flip it back and forth here.
    oldCombatDiff = p.CombatDifficulty;

    if (dxr.flags.settings.goals>0 || dxr.flags.settings.startinglocations>0){
        //If you have randomized starting (or goal) locations enabled, keeping the gate closed can be a problem.
        //Presumably if you thought that was a good idea, force a combat difficulty high enough to always open.
        p.CombatDifficulty = 5.0; //Technically it just needs to be above 1.0, but let's give it some room
    } else {
        p.CombatDifficulty = p.ConvertGMDXDifficultyOption(dxr.flags.moresettings.gmdx_difficulty);
    }

    foreach AllActors(class'SpecialCaseTrigger', sct, target){
        //Find this SpecialCaseTrigger and just run it right away
        //It's marked as bTriggerOnlyOnce, but that actually only works for Touch,
        //so just delete it after we trigger it.

        //This particular trigger is basically meant to run right away anyway, so here we go...
        sct.Trigger(self,p);
        sct.Destroy();
    }

    p.CombatDifficulty = oldCombatDiff;
#endif
}

function KillHostileClones()
{
    local ScriptedPawn P;
    local Inventory item,nextItem;

    foreach AllActors(class'ScriptedPawn', P)
    {
        if (#var(prefix)Terrorist(P)!=None) continue; //The original script will have already caught them
        if (P.GetAllianceType('player')!=ALLIANCE_Hostile) continue; //Only destroy enemies
        if (InStr(P.Tag,"_clone")==-1) continue; //We only care about clones

        P.Destroy(); //Just destroy all the clones that weren't already subclasses of handled classes
/*
        //The vanilla mission script just does a Destroy on SecurityBot3 and ThugMale2, so maybe that's precedent to not do this?

        if (Robot(p)!=None){
            //Just destroy robots so they don't damage stuff around them when they explode
            P.Destroy();
            continue;
        }

        //Kill the clones and yoink their inventory (logic stolen from the vanilla mission script Mission01)
        P.HealthTorso = 0;
        P.Health = 0;
        P.TakeDamage(1, P, P.Location, vect(0,0,0), 'Shot');

        // delete their inventories as well
        if (P.Inventory != None)
        {
            do
            {
                item = P.Inventory;
                nextItem = item.Inventory;
                P.DeleteInventory(item);
                item.Destroy();
                item = nextItem;
            }
            until (item == None);
        }
*/
    }

}

//#region Timer
function TimerMapFixes()
{
    switch(dxr.localURL)
    {
    case "01_NYC_UNATCOHQ":
        if (!dxr.flagbase.GetBool('M01ReadyForBriefing') && dxr.flagbase.GetBool('MeetCarter_Played') && dxr.flagbase.GetBool('MeetJaime_Played')){
            dxr.flagbase.SetBool('M01ReadyForBriefing',True,,999);
            SetTimer(0,false);
        }
        break;
    case "01_NYC_UNATCOISLAND":
        if (!statueMissionComplete && dxr.flagbase.GetBool('MS_MissionComplete')){
            //Remove hostile clones after finishing the mission (Let the main mission script run first)
            KillHostileClones();
            HandleGMDXSpecialCaseTrigger(false); //Do the top of statue trigger
            statueMissionComplete=true;
            SetTimer(0,false);
        }
        break;
    }
}
//#endregion

//#region Any Entry
function AnyEntryMapFixes()
{
    local Conversation c;
    local ConEvent ce,before,after;
    local ConEventSpeech ces;
    local ConEventSetFlag cesf;
    local string afterTextLine;
    local bool isConfix;

    // if you can talk to gunther then obviously he's been rescued
    DeleteConversationFlag(GetConversation('GuntherRescued'), 'GuntherFreed', true);

    // you can't take a corpse alive and conscious
    ConAddFlagRefByConName('DL_Top','TerroristCommander_Dead', false);
    // "the NSF have set up patchwork security systems here"
    ConAddFlagRefByConName('DL_FrontEntrance','StatueMissionComplete', false);
    // "you might be able to avoid some of the security by entering this way"
    ConAddFlagRefByConName('DL_BackEntrance','StatueMissionComplete', false);
    // NSF everywhere, JC.  Your orders are to shoot on sight.
    ConAddFlagRefByConName('DL_LeaveDockNoGun','StatueMissionComplete', false);

    //Confix adds a requirement to have talked to Paul (to get the password) before you can talk to Harley Filben
    //Remove that requirement, because it can be annoying for Rando.  This should do nothing if Confix isn't present.
    DeleteConversationFlag(GetConversation('MeetFilben'), 'MeetPaul_Played', true);
    DeleteConversationFlag(GetConversation('MeetFilbenAfterStatue'), 'MeetPaul_Played', true);

    //In addition to the above, Confix now adds a new conversation, FilbenStranger, that plays some barks if you get
    //to Filben without having talked to Paul.  Since we're removing the Paul requirement for the above conversation,
    //we need to disable this one so it doesn't take priority.
    ConAddFlagRefByConName('FilbenStranger','ThisFlagShouldNeverExist', true, true); //final true means no log when the conversation isn't found

    //Cut out the dialog for Paul giving you equipment
    if(dxr.flags.IsReducedRando()) return; // but not in reduced rando

    c = GetConversation('MeetPaul');

    //We can determine whether this is Confix or not by looking for the existence of the "PaulGaveWeapon=False" requirement on the conversation
    isConfix=ConversationFlagExists(c,'PaulGaveWeapon',false);

    ce = c.eventList;

    SetSeed("MeetPaul");
    if (rngb()){
        afterTextLine="I get the idea.  What's the first move?";
    } else {
        afterTextLine="Great.  What's the first move?";
    }

    while (ce!=None){
        if (ce.eventType==ET_Speech){
            ces = ConEventSpeech(ce);
            if (InStr(ces.conSpeech.speech,"NSF took one of our agents hostage")!=-1){
                before = ce;
            }
            if (InStr(ces.conSpeech.speech,afterTextLine)!=-1){
                after = ce;
            }
            if (before!=None && after!=None){
                break;
            }
        }
        ce = ce.nextEvent;
    }

    //Just in case something went wrong
    if (before!=None && after!=None){
        before.nextEvent = after;
        if (isConfix){
            //To fix Confix, we need to set PaulGaveWeapon in here somewhere so that the conversation doesn't replay.
            //Throw it in after the "before" line, so it's set around when it would have originally been set...
            cesf = NewConEventSetFlag(c,before,'PaulGaveWeapon',True,2);
        }
    }


}
//#endregion
