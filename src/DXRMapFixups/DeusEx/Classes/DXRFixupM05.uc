class DXRFixupM05 extends DXRFixup;

function CheckConfig()
{
    local int i;
    local bool RevisionMaps;
    local int RevMapsVersion;

    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());
    RevMapsVersion = class'DXRMapVariants'.static.RevisionMapVersion(player());

    //#region Add Datacubes
    switch(dxr.localURL) {
    case "05_NYC_UNATCOMJ12lab":
        add_datacubes[i].text = "Agent Sherman, I've updated the demiurge password for Agent Navarre's killphrase to archon. Make sure you don't leave this datacube lying around.";
        add_datacubes[i].Location = vect(-50,3540,-140); //Agent Sherman's desk in the back of the greasel lab
        add_datacubes[i].plaintextTag = "KillphrasePassword";
        i++;
        break;

    case "05_NYC_UNATCOHQ":
        add_datacubes[i].text = "Note to self:|nUsername: JCD|nPassword: bionicman ";
        if (!RevisionMaps || RevMapsVersion < 2){
            add_datacubes[i].Location = vect(-210,1290,290); //JC's Desk
        } else {
            //RevMapsVersion=2 is Echelon maps
            add_datacubes[i].Location = vect(-475,1200,290); //JC's Desk, Echelon maps have a different JC office location
        }
        add_datacubes[i].plaintextTag = "JCCompPassword";
        i++;
        break;
    }
    //#endregion

    Super.CheckConfig();
}

//#region Pre First Entry
function PreFirstEntryMapFixes()
{
    local #var(prefix)PaulDenton paul;
    local #var(prefix)PaulDentonCarcass paulcarc;
    local ComputerPersonal c;
    local #var(DeusExPrefix)Mover dxm;
    local #var(prefix)UNATCOTroop lloyd;
    local #var(prefix)AlexJacobson alex;
    local #var(prefix)JaimeReyes j;
    local #var(prefix)MJ12Troop mj12;
    local #var(prefix)RatGenerator rg;
    local #var(prefix)PigeonGenerator pg;
    local #var(prefix)NanoKey k;
    local #var(prefix)AnnaNavarre anna;
    local #var(prefix)MapExit exit;
    local #var(prefix)BlackHelicopter jock;
    local DXRHoverHint hoverHint;
    local #var(prefix)HumanCivilian hc;
    local #var(prefix)Terrorist miguel;
    local #var(prefix)Keypad3 kp;
    local #var(prefix)Cigarettes cigs;
    local #var(prefix)ComputerPublic compublic;
    local #var(prefix)OrdersTrigger ot;
    local #var(prefix)AllianceTrigger at;
    local #var(prefix)CrateUnbreakableLarge crate;
    local #var(prefix)ThugMale2 thug;
    local #var(prefix)Karkian kark;
    local #var(prefix)DataLinkTrigger dlt;
    local #var(prefix)AmmoCrate ac;

    local DXREnemies dxre;
    local int i;
    local bool VanillaMaps;
    local bool RevisionMaps;
    local bool GMDXMaps;
    local int RevMapsVersion;

    VanillaMaps = class'DXRMapVariants'.static.IsVanillaMaps(player());
    RevisionMaps = class'DXRMapVariants'.static.IsRevisionMaps(player());
    GMDXMaps = class'DXRMapVariants'.static.IsGMDXMaps(player());
    RevMapsVersion = class'DXRMapVariants'.static.RevisionMapVersion(player());

    switch (dxr.localURL)
    {
    //#region UNATCO MJ12 Lab
    case "05_NYC_UNATCOMJ12LAB":
        FixMechanicBarks();

        if(!dxr.flags.f.GetBool('MS_InventoryRemoved')) {
            class'DXRPlayerStats'.static.PartialHeal(player(), dxr.flags.settings.health);
            if(dxr.flags.settings.prison_pocket > 0 || VanillaMaps)
                dxr.flags.f.SetBool('MS_InventoryRemoved', true,, 6);
            // we have to move the items in PostFirstEntry, otherwise they get swapped around with other things
        }
        foreach AllActors(class'#var(prefix)PaulDenton', paul) {
            paul.RaiseAlarm = RAISEALARM_Never;// https://www.twitch.tv/die4ever2011/clip/ReliablePerfectMarjoramDxAbomb
            paul.bDetectable=false;
            paul.bIgnore=true;
            paul.ChangeAlly('mj12',0,true,false);
        }
        foreach AllActors(class'#var(prefix)PaulDentonCarcass',paulcarc){
            paulcarc.bInvincible=true;
        }
        foreach AllActors(class'#var(prefix)MJ12Troop', mj12, 'Cellguard') {
            mj12.bImportant = true;
            if(class'MenuChoice_ToggleMemes'.static.IsEnabled(dxr.flags)) {
                mj12.UnfamiliarName = class'DXRNames'.static.RandomName(dxr);
                mj12.FamiliarName = mj12.UnfamiliarName;
            }
            mj12.BindName = "MJ12CellguardRick"; // he's still Rick in our hearts
        }

        //Anna hates weapons (why?) in Revision, but can't hurt to set it for all mods
        //If she sees you pull out a weapon with this set, she goes hostile and starts
        //running around
        foreach AllActors(class'#var(prefix)AnnaNavarre',anna){
            anna.bHateWeapon=False;
            anna.ResetReactions();
        }

        //Prevent the karkians from getting cloned (so they don't clone outside of the enclosure)
        foreach AllActors(class'#var(prefix)Karkian', kark){
            kark.bIsSecretGoal=true;
        }

        //Remove a datalink trigger near the exit door that references a non-existant infolink
        foreach AllActors(class'#var(prefix)DataLinkTrigger',dlt){
            if (dlt.datalinkTag!='DL_NoPaulCorpse') continue;
            dlt.Destroy();
        }

        foreach AllActors(class'#var(prefix)AmmoCrate',ac,'ammostoredhere'){
            //GMDX RSD/AE use an ammo crate to store your stolen ammo
            //Don't randomize the location of that (Goal Rando will move it)
            //There probably aren't ammo crates in any other mod anyway?
            ac.bIsSecretGoal=true;
        }

        if (VanillaMaps){
            foreach AllActors(class'#var(DeusExPrefix)Mover',dxm){
                if (dxm.Name=='DeusExMover34'){
                    //I think this filing cabinet door was supposed to
                    //be unlockable with Agent Sherman's key as well
                    dxm.KeyIDNeeded='Cabinet';
                }
            }

            foreach AllActors(class'#var(prefix)Keypad3', kp, 'Keypad3') {
                if(kp.Name=='Keypad10' && kp.Event=='') { // backtracking keypad on the UNATCO side of the door
                    kp.Event = 'ExitDoor';
                    kp.hackStrength = 0.1;
                    kp.validCode = "1125";
                }
            }

            foreach AllActors(class'#var(prefix)Cigarettes', cigs) {
                if(cigs.Name=='Cigarettes0') {
                    cigs.Destroy();
                }
            }

            //Make the karkians go hostile and try to escape regardless of how the doors are opened
            //The computer (or blowing the doors up) doesn't change their alliance normally
            //Revision already fixes this.
            foreach AllActors(class'#var(prefix)AllianceTrigger', at, 'Beastdoor'){
                at.Tag = 'BeastDoorOpened';
            }
            foreach AllActors(class'#var(prefix)OrdersTrigger', ot, 'Beastdoor'){
                ot.Tag = 'BeastDoorOpened';
            }
            foreach AllActors(class'#var(DeusExPrefix)Mover',dxm,'Beastdoor'){
                dxm.Event = 'BeastDoorOpened';
            }

        } else {
            foreach AllActors(class'#var(DeusExPrefix)Mover',dxm){
                if (dxm.Name=='DeusExMover34'){
                    //I think this filing cabinet door was supposed to
                    //be unlockable with Agent Sherman's key as well
                    dxm.KeyIDNeeded='MiBCabinet';
                }
            }

            //Keypad10 fixed in Vanilla above is already fixed in Revision
        }

        //Mirrors verified in vanilla and Revision
        class'FakeMirrorInfo'.static.Create(self,vectm(-2840,1360,-64),vectm(-2875,1487,-160)); //Mirrors between cells
        class'FakeMirrorInfo'.static.Create(self,vectm(-2875,848,-64),vectm(-2840,978,-160));   //Mirrors between cells
        class'FakeMirrorInfo'.static.Create(self,vectm(-3010,1035,-64),vectm(-2877,1047,-160)); //Dead Body Cell
        class'FakeMirrorInfo'.static.Create(self,vectm(-2542,1035,-64),vectm(-2672,1047,-160)); //Miguel Cell
        class'FakeMirrorInfo'.static.Create(self,vectm(-2833,1300,-64),vectm(-2702,1290,-160)); //Empty Cell

        foreach AllActors(class'#var(DeusExPrefix)Mover',dxm,'Mirror'){break;}
        class'FakeMirrorInfo'.static.Create(self,vectm(-3168,1300,-64),vectm(-3039,1290,-160),dxm); //JC's Cell (but we only want this while the window is reflective)

        class'PlaceholderEnemy'.static.Create(self,vectm(-5066,1368,208),,'Sitting');
        class'PlaceholderEnemy'.static.Create(self,vectm(-4981,1521,208),,'Sitting');
        class'PlaceholderEnemy'.static.Create(self,vectm(-3417,1369,208),,'Sitting');
        class'PlaceholderEnemy'.static.Create(self,vectm(479,3502,-144),,'Sitting');
        class'PlaceholderEnemy'.static.Create(self,vectm(1439,1162,-144),,'Sitting');

        if (VanillaMaps){
            Spawn(class'PlaceholderItem',,, vectm(-3316,1940,-370)); //Robot Maintenance entrance boxes
            Spawn(class'PlaceholderItem',,, vectm(-3558,1304,216)); //Overlook office side table
            Spawn(class'PlaceholderItem',,, vectm(-298,438,-118)); //Command Center desk
            Spawn(class'PlaceholderItem',,, vectm(-44,3244,-136)); //Greasel Lab lab bench
            Spawn(class'PlaceholderItem',,, vectm(1027,592,17)); //Karkian side room
        } else if (RevisionMaps){
            //TODO
        }

        break;
    //#endregion

    //#region UNATCO HQ
    case "05_NYC_UNATCOHQ":
        if (VanillaMaps){
            FixAlexsEmail();
            //MakeTurretsNonHostile(); //Revision has hostile turrets near jail, but they should stay hostile this time

            // Anna's dialog depends on this flag
            dxr.flagbase.SetBool('DL_Choice_Played', true,, 6);

            foreach AllActors(class'ComputerPersonal', c) {
                if( c.Name != 'ComputerPersonal3' ) continue;
                // gunther and anna's computer across from Carter
                for(i=0; i < ArrayCount(c.UserList); i++) {
                    if( c.UserList[i].userName != "JCD" ) continue;
                    // it's silly that you can use JC's account to get part of Anna's killphrase, and also weird that Anna's account isn't on here
                    c.UserList[i].userName = "anavarre";
                    c.UserList[i].password = "scryspc";
                }
            }


            foreach AllActors(class'#var(prefix)AnnaNavarre',anna){
                anna.MaxProvocations = 0;
                anna.AgitationSustainTime = 3600;
                anna.AgitationDecayRate = 0;
            }

            if(class'MenuChoice_BalanceMaps'.static.AllEnabled()) {
                k = Spawn(class'#var(prefix)NanoKey',,, vectm(420,195,333));
                k.KeyID = 'UNOfficeDoorKey';
                k.Description = "UNATCO Office Door Key";
                if(dxr.flags.settings.keysrando > 0)
                    GlowUp(k);

                k = Spawn(class'#var(prefix)NanoKey',,, vectm(965,900,-28));
                k.KeyID = 'JaimeClosetKey';
                k.Description = "MedLab Closet Key Code";
                if(dxr.flags.settings.keysrando > 0)
                    GlowUp(k);

                k = Spawn(class'#var(prefix)NanoKey',,, vectm(1400,-420,-140)); //Under Alex's secret floor panels
                k.KeyID = 'UNcloset';
                k.Description = "UNATCO Closet Key Code";
                if(dxr.flags.settings.keysrando > 0)
                    GlowUp(k);
            }

            foreach AllActors(class'#var(prefix)ComputerPublic', compublic) {
                compublic.bCollideWorld = false;
                compublic.SetLocation(vectm(741.36, 1609.34, 298.0));
                compublic.SetRotation(rotm(0, -16384, 0, GetRotationOffset(class'#var(prefix)ComputerPublic')));
                if(dxr.flags.IsHalloweenMode()) {
                    compublic.TextPackage = "#var(package)";
                    compublic.BulletinTag = '05_BulletinMenuHalloween';
                }
                break;
            }
            class'FakeMirrorInfo'.static.Create(self,vectm(2430,1872,-80),vectm(2450,2060,-16)); //Mirror window at level 4 entrance
        } else {
            class'FakeMirrorInfo'.static.Create(self,vectm(2475,1872,-80),vectm(2450,2064,-16)); //Mirror window at level 4 entrance
        }
        SpeedUpUNATCOFurnaceVent();
        FixUNATCOJailCells(dxr.dxinfo.missionNumber);
        BlockEchelonUNATCOAreas(dxr.dxinfo.missionNumber);

        foreach AllActors(class'#var(prefix)Terrorist', miguel){
            miguel.bHateShot=False;
            miguel.ResetReactions();
        }

        foreach AllActors(class'#var(prefix)AlexJacobson', alex) {
            RemoveFears(alex);
        }
        foreach AllActors(class'#var(prefix)JaimeReyes', j) {
            RemoveFears(j);
        }

        if(class'MenuChoice_BalanceMaps'.static.MinorEnabled()) {
            foreach AllActors(class'#var(prefix)CrateUnbreakableLarge',crate){
                crate.Destroy();
            }
        }

        if (class'MenuChoice_BalanceMaps'.static.ModerateEnabled()){
            //Manderley becomes hostile, rather than being ordered to Attack (which breaks stealth)
            foreach AllActors(class'#var(prefix)OrdersTrigger',ot,'killjc'){
                class'FacePlayerTrigger'.static.Create(self,'killjc','JosephManderley',ot.Location);
                class'DrawWeaponTrigger'.static.Create(self,'killjc','JosephManderley',ot.Location,true);

                at = Spawn(class'#var(injectsprefix)AllianceTrigger',,'killjc',ot.Location);
                at.SetCollision(False,False,False);
                at.Event='JosephManderley';
                at.Alliance='UNATCO';
                at.Alliances[0].allianceName='Player';
                at.Alliances[0].allianceLevel=-1.0;
                at.Alliances[0].bPermanent=true;

                ot.Destroy();
                break;
            }

            //Anna becomes hostile, rather than being ordered to Attack (which breaks stealth)
            foreach AllActors(class'#var(prefix)OrdersTrigger',ot,'annahate'){
                class'FacePlayerTrigger'.static.Create(self,'annahate','AnnaNavarre',ot.Location);
                class'DrawWeaponTrigger'.static.Create(self,'annahate','AnnaNavarre',ot.Location,true);

                at = Spawn(class'#var(injectsprefix)AllianceTrigger',,'annahate',ot.Location);
                at.SetCollision(False,False,False);
                at.Event='AnnaNavarre';
                at.Alliance='UNATCO';
                at.Alliances[0].allianceName='Player';
                at.Alliances[0].allianceLevel=-1.0;
                at.Alliances[0].bPermanent=true;

                ot.Destroy();
                break;
            }
        }

        class'PlaceholderEnemy'.static.Create(self,vectm(164,-424,48),,'Sitting');
        class'PlaceholderEnemy'.static.Create(self,vectm(-16,-609,48),,'Sitting');
        class'PlaceholderEnemy'.static.Create(self,vectm(-182,-859,-16),,'Sitting');
        class'PlaceholderEnemy'.static.Create(self,vectm(1153,1024,-16),,'Sitting');
        if (VanillaMaps){
            class'PlaceholderEnemy'.static.Create(self,vectm(144,176,40),,'Shitting'); //Bathroom
            class'PlaceholderEnemy'.static.Create(self,vectm(229,1828,288),,'Sitting'); //Breakroom
            class'PlaceholderEnemy'.static.Create(self,vectm(-1451,654,608),,'Sitting'); //Lobby Chair
            class'PlaceholderEnemy'.static.Create(self,vectm(-1662,786,608),,'Sitting'); //Lobby Chair
            class'PlaceholderEnemy'.static.Create(self,vectm(1885,-279,-16),,'Sitting'); //Alex office seats
        } else {
            class'PlaceholderEnemy'.static.Create(self,vectm(220,190,45),,'Shitting'); //Bathroom
            class'PlaceholderEnemy'.static.Create(self,vectm(256,1429,490),,'Sitting'); //Breakroom
            class'PlaceholderEnemy'.static.Create(self,vectm(-1980,1086,610),,'Sitting'); //Lobby Chair
            class'PlaceholderEnemy'.static.Create(self,vectm(-1739,915,610),,'Sitting'); //Lobby Chair
            class'PlaceholderEnemy'.static.Create(self,vectm(1332,-849,-10),,'Sitting'); //Alex office seats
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
            Spawn(class'PlaceholderItem',,, vectm(-433.128601,736.819763,314.310211)); //Weird electrical thing in closet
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
            //Spawn(class'PlaceholderItem',,, vectm(-505,645,316)); //Weird electrical thing in closet
            Spawn(class'PlaceholderContainer',,, vectm(-852,-995,-30)); //Behind Jail Desk
            Spawn(class'PlaceholderContainer',,, vectm(-583,1096,275)); //JC's Office
        }

        break;
    //#endregion

    //#region UNATCO Island
    case "05_NYC_UNATCOISLAND":
        MarkLibertyIslandOutOfBounds();
        foreach AllActors(class'#var(prefix)UNATCOTroop', lloyd) {
            if(lloyd.BindName != "PrivateLloyd") continue;
            if( ! class'MenuChoice_BalanceMaps'.static.ModerateEnabled()) break; // not in Zero Rando
            RemoveFears(lloyd);
            lloyd.MinHealth = 0;
            lloyd.BaseAccuracy *= 0.1;
            GiveItem(lloyd, class'#var(prefix)BallisticArmor');
            if(!dxr.flags.IsReducedRando()) {
                dxre = DXREnemies(dxr.FindModule(class'DXREnemies'));
                if(dxre != None) {
                    dxre.GiveRandomWeapon(lloyd, false, 2);
                    dxre.GiveRandomMeleeWeapon(lloyd);
                }
            }
            if(class'MenuChoice_ToggleMemes'.static.IsEnabled(dxr.flags)) {
                lloyd.FamiliarName = "Master Sergeant Lloyd";
                lloyd.UnfamiliarName = "Master Sergeant Lloyd";
            }
            if(!#defined(vmd)) {// vmd allows AI to equip armor, so maybe he doesn't need the health boost?
                SetPawnHealth(lloyd, 200);
            }
        }

        //Get rid of the random ThugMale2 way on the other side of the island
        //Not an issue most of the time, but annoying for Crowd Control swaps
        foreach AllActors(class'#var(prefix)ThugMale2',thug){
            thug.Destroy();
        }

        if (VanillaMaps || RevMapsVersion < 2){ //Vanilla or original Revision maps
            rg=Spawn(class'#var(prefix)RatGenerator',,, vectm(-6348,1261,-134));//Near SATCOM
        } else { //Revision Echelon maps
            //The above location ends up inside the little comms building in Echelon maps, put it back in the fenced-in area
            rg=Spawn(class'#var(prefix)RatGenerator',,, vectm(-5580,1250,-134));//Near SATCOM
        }
        rg.MaxCount=1;

        pg=Spawn(class'#var(prefix)PigeonGenerator',,, vectm(-4685,2875,-124));//Outside the front door
        pg.MaxCount=3;

        //Add teleporter hint text to Jock
        foreach AllActors(class'#var(prefix)MapExit',exit){break;}
        foreach AllActors(class'#var(prefix)BlackHelicopter',jock){break;}
        hoverHint = class'DXRTeleporterHoverHint'.static.Create(self, "", jock.Location, jock.CollisionRadius+5, jock.CollisionHeight+5, exit,, true);
        hoverHint.SetBaseActor(jock);

        SetAllLampsState(,, false, vect(-5724.620605, 1435.543213, -79.614632), 0.01);

        if (VanillaMaps){
            Spawn(class'PlaceholderItem',,, vectm(-4228,2392,-140)); //Trophy Shelf
            Spawn(class'PlaceholderItem',,, vectm(-4797,1767,-191)); //Front door side table
            Spawn(class'PlaceholderItem',,, vectm(-5812,1421,-116)); //Under SATCOM table
            Spawn(class'PlaceholderItem',,, vectm(-5658,1197,-127)); //Behind SATCOM
        } else if (RevisionMaps){
            //TODO
        }

        break;
    //#endregion
    }
}
//#endregion

//#region Post First Entry
function PostFirstEntryMapFixes()
{
    local RetinalScanner r;
    local bool VanillaMaps;
    local UNATCOTroop troop;
    local #var(prefix)TerroristCarcass tcarc;

    VanillaMaps = class'DXRMapVariants'.static.IsVanillaMaps(player());

    switch(dxr.localURL) {
    case "05_NYC_UNATCOHQ":
        foreach AllActors(class'RetinalScanner', r) {
            if( r.Event == 'retinal_msg_trigger' ){
                r.Event = 'UN_blastdoor2';
                r.bHackable = true;
                r.hackStrength = 0;
                r.msgUsed = "Access De-/.&*% g r a n t e d";
            } else if (r.Event == 'securitytrigger') {
                if (VanillaMaps){
                    r.Event = 'UNblastdoor';
                } else {
                    r.Event = 'UN_blastdoor'; //Revision changed the tag name on the door
                }
                r.bHackable = true;
                r.hackStrength = 0;
                r.msgUsed = "Access De-/.&*% g r a n t e d";
            }
        }

        if (VanillaMaps && class'MenuChoice_ToggleMemes'.static.IsEnabled(dxr.flags)) {
            foreach AllActors(class'UNATCOTroop', troop) {
                if (troop.FamiliarName == "Scott") {
                    if (troop.name == 'UNATCOTroop4') {
                        // so he doesn't remain "UNATCO Trooper" forever, even with memes turned on
                        // this is the Scott that is ordinarily in the room by the entrance retinal scanner
                        troop.UnfamiliarName = "Scott";
                    } else {
                        // some other character named Scott for some reason, though you'd never see it
                        troop.FamiliarName = class'DXRNames'.static.RandomName(dxr);
                        troop.UnfamiliarName = troop.FamiliarName;
                    }
                }
            }
        }

        break;

    case "05_NYC_UNATCOMJ12LAB":
        BalanceJailbreak();
        if(dxr.flags.moresettings.reanimation > 0) {
            foreach AllActors(class'#var(prefix)TerroristCarcass', tcarc) {
                tcarc.bNotDead = true;
                tcarc.itemName = ReplaceText(tcarc.itemName, " (Dead)", " (Unconscious)");
            }
        }
        break;
    }
}
//#endregion

//#region Any Entry
function AnyEntryMapFixes()
{
    switch(dxr.localURL) {
    case "05_NYC_UNATCOMJ12LAB":
        FixSvenConvoLoop();
        break;
    }

}
//#endregion

function FixSvenConvoLoop()
{
    local Conversation c;
    local ConEvent ce, ceDone;
    local ConEventEnd cee;

    //If you buy everything from Sven, the mechanic in the MJ12 Lab,
    //you end up in an infinite conversation loop, because they missed
    //adding an End event and it flows back into one of the purchase options
    c = GetConversation('SvenConvos');

    ce = c.eventList;
    while (ce!=None && ceDone==None){
        if (ce.label=="Done"){
            ceDone = ce;
        }
        ce = ce.nextEvent;
    }

    if (ceDone!=None){
        if (ceDone.nextEvent!=None && ceDone.nextEvent.eventType!=ET_End){
            //If the event after "Done" isn't an end, the conversation needs fixing.
            cee = ConEventEnd(NewConEvent(c,ceDone,class'ConEventEnd'));
        }
    }

}

function Inventory FindPrisonPocketItem()
{
    local #var(PlayerPawn) p;
    local DeusExRootWindow root;
    local Inventory beltItem;
    local int i;

    p = player();

    root = DeusExRootWindow(p.rootWindow);

    if (root==None){
        return None;
    }

    //Items are in slots 1-9, Keyring is in 0
    for(i=1; i<10; i++){
        beltItem=root.hud.belt.GetObjectFromBelt(i);

        if (beltItem==None) continue;
        if (MemConUnit(beltItem)!=None) continue;  //Always keep the MemConUnit

        //Is it a single slot item?
        if (beltItem.invSlotsX==1 && beltItem.invSlotsY==1){
            return beltItem;
        }
    }

    return None;
}

//#region Balance Jailbreak
function BalanceJailbreak()
{
    local class<Inventory> iclass;
    local DXREnemies e;
    local DXRLoadouts loadout;
    local int i, num;
    local float r;
    local Inventory nextItem, movedItem;
    local SpawnPoint SP;
    local #var(PlayerPawn) p;
    local vector itemLocations[50];
    local DXRMissions missions;
    local string EquipLocation;
    local #var(prefix)DataLinkTrigger dlt;
    local string freebieLocNames[4];
    local vector freebieLocs[4];
    local DynamicLight dl;
    local #var(prefix)Toilet jailToilet;
    local Pickup origPickup;
    local vector toiletLoc,loc;
    local #var(prefix)AmmoCrate ac;
    local string itemManifest;
    local Inventory movedItems[50];
    local int numMoved;
    local bool VanillaMaps;

    VanillaMaps = class'DXRMapVariants'.static.IsVanillaMaps(player());

    SetSeed("BalanceJailbreak");

    // move the items instead of letting Mission05.uc do it
    // Revision also removes ammo and credits, and spawns special weapons from Paul if you saved him
    // This logic will cause that to not happen (for now)
    p = player();
    if(dxr.flags.settings.prison_pocket <= 1) { //Disabled (0) or Unaugmented (1)
        if(DeusExWeapon(p.inHand) != None)
            DeusExWeapon(p.inHand).LaserOff();

        EquipLocation = "Armory";
        missions = DXRMissions(dxr.FindModule(class'DXRMissions'));
        for(i=0;missions!=None && i<missions.num_goals;i++) {
            if(missions.GetSpoiler(i).goalName == "Equipment") {
                EquipLocation = missions.GetSpoiler(i).goalLocation;
            }
        }

        //Unaugmented Prison Pocket (Keep the first single-slot item in your belt)
        if (dxr.flags.settings.prison_pocket == 1) {
            nextItem = FindPrisonPocketItem();

            if (nextItem!=None){
                jailToilet = #var(prefix)Toilet(findNearestToActor(class'#var(prefix)Toilet',p));
                toiletLoc = jailToilet.Location;
                toiletLoc.Z = toiletLoc.Z + jailToilet.CollisionHeight + nextItem.CollisionHeight + 5;
                toiletLoc = toiletLoc + (vect(0,-10,0) >> jailToilet.Rotation); //Offset the item to be more forward on the seat

                origPickup = Pickup(nextItem);
                if (origPickup!=None && origPickup.NumCopies>1){
                    //If it's a stack, break one out and leave it in the cell
                    origPickup.NumCopies--;
                    nextItem = Spawn(origPickup.class,,,toiletLoc); //Spawned in the right location, but MoveNextItemTo will apply everything else
                }

                MoveNextItemTo(nextItem,toiletLoc,'player_prison_pocket', movedItem);
            }
        }

#ifdef gmdxae
        //Look for the GMDX ammo crate
        foreach AllActors(class'#var(prefix)AmmoCrate',ac,'ammostoredhere'){break;}
#endif

        num=0;
        l("BalanceJailbreak EquipLocation == " $ EquipLocation);
        if(EquipLocation == "Armory"){
            foreach AllActors(class'SpawnPoint', SP, 'player_inv')
                //Adjust item spawnpoints in armoury - specifically, move things off the top shelf
                switch(sp.Name){
                    case 'SpawnPoint24':
                        itemLocations[num++] = vectm(-8551,1061,-197);
                        break;
                    case 'SpawnPoint12':
                        itemLocations[num++] = vectm(-8542,1410,-148);
                        break;
                    case 'SpawnPoint10':
                        itemLocations[num++] = vectm(-8642,1410,-148);
                        break;
                    case 'SpawnPoint11':
                        itemLocations[num++] = vectm(-8636,1410,-197);
                        break;
                    case 'SpawnPoint22':
                        itemLocations[num++] = vectm(-8554,1057,-148);
                        break;
                    case 'SpawnPoint23':
                        itemLocations[num++] = vectm(-8655,1056,-148);
                        break;
                    default:
                        itemLocations[num++] = SP.Location;
                        break;
                }

            //More item locations for VMD (or anything with a bigger inventory)
            itemLocations[num++] = vectm(-8655,1055,-200); //Bottom shelf empty spot
            itemLocations[num++] = vectm(-8537,1410,-200); //Bottom shelf empty spot
            itemLocations[num++] = vectm(-8860,1480,-228); //Along wall under wall mount gun rack
            itemLocations[num++] = vectm(-8860,1440,-228);
            itemLocations[num++] = vectm(-8860,1400,-228);
            itemLocations[num++] = vectm(-8860,1360,-228);
            itemLocations[num++] = vectm(-8860,1320,-228);
            itemLocations[num++] = vectm(-8860,1280,-228);
            itemLocations[num++] = vectm(-8120,1100,-228);//Wall behind desk
            itemLocations[num++] = vectm(-8120,1150,-228);
            itemLocations[num++] = vectm(-8120,1200,-228);
            itemLocations[num++] = vectm(-8120,1250,-228);
            itemLocations[num++] = vectm(-8120,1300,-228);
            itemLocations[num++] = vectm(-8120,1350,-228);
            itemLocations[num++] = vectm(-8120,1400,-228);
            itemLocations[num++] = vectm(-8120,1450,-228);

            //No need to move the GMDX ammocrate for the armory, the default location is fine

        } else { //EquipLocation == "Surgery Ward"
            // put the items in the surgery ward
            itemLocations[num++] = vectm(2160,-585,-203);// paul's bed
            itemLocations[num++] = vectm(2160,-505,-203);// paul's bed
            itemLocations[num++] = vectm(1805,-730,-203);// middle bed
            itemLocations[num++] = vectm(1805,-810,-203);// middle bed
            itemLocations[num++] = vectm(1555,-730,-203);// bed near ambrosia
            itemLocations[num++] = vectm(1555,-810,-203);// bed near ambrosia

            //Third bed locations
            itemLocations[num++] = vectm(2190,-545,-203);// paul's bed
            itemLocations[num++] = vectm(1775,-770,-203);// middle bed
            itemLocations[num++] = vectm(1585,-770,-203);// bed near ambrosia


            itemLocations[num++] = vectm(1275,-710,-211);// table with two microscopes and datacube (left)
            itemLocations[num++] = vectm(1275,-805,-211);// table with two microscopes and datacube (right)
            itemLocations[num++] = vectm(1910,-375,-211);// desk with microscope and datacube
            itemLocations[num++] = vectm(2160,-327,-211);// table with two monitors (left)
            itemLocations[num++] = vectm(2055,-327,-211);// table with two monitors (right)
            itemLocations[num++] = vectm(2110,-327,-211);// table with two monitors (middle)

            // on the floor, at the wall with the monitors, starting in the center, working out
            itemLocations[num++] = vectm(1575,-950,-251);
            itemLocations[num++] = vectm(1650,-950,-251);
            itemLocations[num++] = vectm(1500,-950,-251);
            itemLocations[num++] = vectm(1725,-950,-251);
            itemLocations[num++] = vectm(1425,-950,-251);
            itemLocations[num++] = vectm(1800,-950,-251);
            itemLocations[num++] = vectm(1350,-950,-251);
            itemLocations[num++] = vectm(1875,-950,-251);
            itemLocations[num++] = vectm(1275,-950,-251);

            // seriously, why do you have so much stuff, I never want to see these spots get used
            // on the floor, at the wall with the monitors, emergency second row
            itemLocations[num++] = vectm(1575,-900,-251);
            itemLocations[num++] = vectm(1650,-900,-251);
            itemLocations[num++] = vectm(1500,-900,-251);
            itemLocations[num++] = vectm(1725,-900,-251);
            itemLocations[num++] = vectm(1425,-900,-251);
            itemLocations[num++] = vectm(1350,-900,-251);

            //We're getting into VMD level of item excess now (or any mod with a bigger inventory)
            itemLocations[num++] = vectm(1900,-800,-260);
            itemLocations[num++] = vectm(1950,-800,-260);
            itemLocations[num++] = vectm(2000,-800,-260);
            itemLocations[num++] = vectm(2050,-800,-260);
            itemLocations[num++] = vectm(2100,-800,-260);
            itemLocations[num++] = vectm(2150,-800,-260);
            itemLocations[num++] = vectm(2200,-800,-260);
            itemLocations[num++] = vectm(2250,-800,-260);
            itemLocations[num++] = vectm(1900,-750,-260);
            itemLocations[num++] = vectm(1950,-750,-260);
            itemLocations[num++] = vectm(2000,-750,-260);
            itemLocations[num++] = vectm(2050,-750,-260);
            itemLocations[num++] = vectm(2100,-750,-260);
            itemLocations[num++] = vectm(2150,-750,-260);
            itemLocations[num++] = vectm(2200,-750,-260);
            itemLocations[num++] = vectm(2250,-750,-260);

            foreach AllActors(class'#var(prefix)DataLinkTrigger', dlt) {
                if(dlt.datalinkTag != 'dl_equipment') continue;
                dlt.bCollideWorld = false;
                l("BalanceJailbreak moving "$dlt @ dlt.SetLocation(vectm(1670.443237,-702.527649,-179.660095)) @ dlt.Location);
            }

            if (ac!=None){
                //Move the ammo crate into a corner of the surgery ward
                ac.SetLocation(vectm(1905,-465,-255));
            }
        }

        itemManifest="";
        nextItem = p.Inventory;
        while(nextItem != None){
            for(i=0; i<num; i++){
                nextItem = MoveNextItemTo(nextItem, itemLocations[i], 'player_inv', movedItem);
                if (movedItem!=None){
                    movedItems[numMoved++]=movedItem;
                }
            }
        }

#ifdef gmdxae
        //Move ammo into the ammo crate, if it exists
        //Grenade ammo should have already been removed and placed into the items
        if (ac!=None){
            if (p.bHardcoreMode || p.bImprisonmentTakesAmmo){
                //Take ammo
                nextItem = p.Inventory;
                while(nextItem != None){
                    if (Ammo(nextItem)!=None && Ammo(nextItem).AmmoAmount>0) //Don't bother taking away ammo that you had none of
                    {
                        movedItem = ac.SpawnCopy(Ammo(nextItem)); //Spawn a copy into the ammo crate
                        if (movedItem!=None){
                            movedItem.bIsSecretGoal=true; //Don't reduce ammo amount on this copy
                            movedItems[numMoved++]=movedItem;
                            Ammo(nextItem).AmmoAmount=0; //Clear the ammo out of the inventory
                        }
                    }
                    nextItem = nextItem.Inventory;
                }
            } else {
                ac.Destroy();
            }
        }

        p.primaryWeapon=None;
        p.RefreshChargedPickups();

#endif

        #ifdef locdebug
        if("#var(locdebug)"~="JailItemLocations") {
            for (i=0;i<num;i++){
                DebugMarkKeyPosition(itemLocations[i], "Jail Loc "$i);
            }
        }
        #endif
    } else {
        //If Prison Pocket is enabled, there is no equipment to be found.  Remove the infolink.
        //If we implement tiers of Prison Pocket (ie. keep only one item), this will need to be revisited.
        foreach AllActors(class'#var(prefix)DataLinkTrigger', dlt) {
            if(dlt.datalinkTag != 'dl_equipment') continue;
            dlt.Destroy();
        }
    }

    if(class'MenuChoice_BalanceMaps'.static.ModerateEnabled()){
        itemManifest = GeneratePrisonManifestFullText(movedItems,numMoved);
        if (VanillaMaps){
            loc = vectm(-2075,1130,-140);
        } else {
            loc = vectm(-2155,1300,-140);
        }
        SpawnDatacubePlaintext(loc,rot(0,0,0),itemManifest,"DXRPrisonManifest",true);
    }


    //Freebie Weapon
    //Don't try to move this to DXRMissions
    //When it's there, it won't apply with goal rando disabled
    if(dxr.flags.settings.swapitems > 0 || dxr.flags.loadout != 0) {
        e = DXREnemies(dxr.FindModule(class'DXREnemies'));
        if( e != None ) {
            r = initchance();
            for(i=0; i < ArrayCount(e._randommelees); i++ ) {
                if( e._randommelees[i].type == None ) break;
                if( chance( e._randommelees[i].chance, r ) ) iclass = e._randommelees[i].type;
            }
            chance_remaining(r);
        }
        else iclass = class'#var(prefix)WeaponCombatKnife';

        // make sure Stick With the Prod and Ninja JC can beat this
        loadout = DXRLoadouts(dxr.FindModule(class'DXRLoadouts'));
        if(loadout != None && loadout.is_banned(iclass)) {
            iclass = loadout.get_starting_item();
        }

        freebieLocNames[0]="Unlocked Jail Cell";
        freebieLocNames[1]="Crate past the Desk";
        freebieLocNames[2]="Desk";
        freebieLocNames[3]="Locked Jail Cell";

        //Define the locations by mod
        if (VanillaMaps){
            freebieLocs[0]=vectm(-2688.502686, 1424.474731, -158.099915); //Unlocked Jail Cell
            freebieLocs[1]=vectm(-1838.230225, 1250.242676, -110.399773); //Crate past the desk
            freebieLocs[2]=vectm(-2105.412598, 1232.926758, -134.400101); //Desk
            freebieLocs[3]=vectm(-3020.846924, 910.062134, -201.399750);  //Locked Jail Cell
        } else { //Revision
            freebieLocs[0]=vectm(-2690,1420,-190); //Unlocked Jail Cell
            freebieLocs[1]=vectm(-1893,1184,-110); //Crate past the desk
            freebieLocs[2]=vectm(-2190,1075,-130); //Desk
            freebieLocs[3]=vectm(-3024,910,-190);  //Locked Jail Cell
        }

        if (ArrayCount(freebieLocs) != ArrayCount(freebieLocNames)){
            err("DXRFixupM05 Freebie Weapon - freebieLocs and freebieLocNames sizes don't match!" @ ArrayCount(freebieLocs) @ ArrayCount(freebieLocNames));
        }

        #ifdef locdebug
        if("#var(locdebug)"~="JailFreebies") {
            for (i=0;i<ArrayCount(freebieLocs);i++){
                DebugMarkKeyPosition(freebieLocs[i], freebieLocNames[i]);
            }
        }
        #endif

        i=rng(ArrayCount(freebieLocs));
        nextItem = Spawn(iclass,,, freebieLocs[i]);
        l("spawned freebie weapon" @ freebieLocNames[i] @ iclass @ nextItem);

        //Give the weapon a light so that it stands out a bit more
        //The light will disappear when you grab the item
        dl = Spawn(class'DynamicLight',,,nextItem.Location+vect(0,0,6));
        dl.LightRadius=6;
        dl.SetBase(nextItem);

    }
}
//#endregion

function string GeneratePrisonManifestFullText(Inventory movedItems[50], int numMoved)
{
    local string manifest, itemList;
    local int i;

    manifest =            "Prisoner Manifest|n";
    manifest = manifest $ "Name: " $ player().TruePlayerName;
    if (player().TruePlayerName!=player().Default.TruePlayerName){
        manifest = manifest $ " (JC Denton)";
    }
    manifest = manifest $ "|n";
    manifest = manifest $ "|n";

    itemList = "";
    for (i=0;i<numMoved;i++){
        itemList = itemList $ GeneratePrisonManifestLine(movedItems[i],movedItems);
    }

    if (itemList!=""){
        manifest = manifest $ "Personal Belongings:|n";

        //Player had some items removed
        manifest = manifest $ itemList;

        //Strip the final newline off of the list
        manifest = Left(manifest,Len(manifest)-2);
    } else {
        //Prison Pocket, or you had no equipment somehow?
        manifest = manifest $ "Prisoner had no belongings to confiscate...";
    }

    return manifest;
}

function string GeneratePrisonManifestLine(Inventory item, out Inventory movedItems[50])
{
    local string line;
    local Pickup p;
    local int i, count;

    if (item==None) return "";

    line = " ~ "$item.ItemName;

    count = 0;

    p = Pickup(item);
    if (p!=None){
        if (Ammo(p)!=None){
            count = Ammo(p).AmmoAmount;
            if (count==0){
                //0 Ammo means nothing to steal
                return "";
            }
        } else if (p.bCanHaveMultipleCopies==False){
            for (i=0;i<ArrayCount(movedItems);i++){
                if(movedItems[i].class!=item.class) continue;
                count=count+1;
                movedItems[i]=None; //Clear out all other copies of the same class
            }
        } else if (p.NumCopies > 1){
            count = p.numCopies;
        }
    } else if (WeaponIsAmmo(item.class)) {
        count = Weapon(item).PickupAmmoCount;
    }

    if (count > 1){
        line = line $ " x " $ count;
    }

    line = line $"|n";

    return line;
}
