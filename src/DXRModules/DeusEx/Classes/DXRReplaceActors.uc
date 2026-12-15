class DXRReplaceActors extends DXRActorsBase transient;

var DXRReplacedActors replacements;

struct ItemReplacement
{
    var string replace;
    var string with;
};

function PostFirstEntry()
{
    Super.PostFirstEntry();

    PopulateReplacedActors();

    ReplaceActors();
}

function PostAnyEntry()
{
    Super.PostAnyEntry();

    ReplaceActorTransfersInConversations();
}

//Look for references to certain actor types in conversation item transfers
//and switch them to a new type
function ReplaceActorTransfersInConversations()
{
    local int numSwaps, i;
    local ItemReplacement swapItems[5];
    local ConEventTransferObject ceto;

#ifdef gmdxnotae
    swapItems[numSwaps].replace="WeaponGEPGun";
    swapItems[numSwaps].with="#var(package).GMDXGepGun";
    numSwaps++;
#endif

    if (numSwaps==0) return; //Nothing to do

    //Find which conversations have relevant transfers
    foreach AllObjects(class'ConEventTransferObject',ceto){
        if (ceto.objectName=="") continue; //Probably not a thing, but just in case
        for(i=0;i<ArrayCount(swapItems);i++){
            if (swapItems[i].replace=="") continue;
            if (Caps(ceto.objectName)!=Caps(swapItems[i].replace)) continue;

            //Swap out the object name
            ceto.objectName = swapItems[i].with;

            //Stick a repair at the start of the conversation
            AddTransferRepairTrigger(ceto.Conversation,None);
        }
    }
}

function PopulateReplacedActors()
{
    if (replacements!=None) return;

    foreach AllActors(class'DXRReplacedActors',replacements){break;}
    if (replacements==None){
        replacements=Spawn(class'DXRReplacedActors');
    }
}

function ReplaceActors()
{
    local Actor a;
    foreach AllActors(class'Actor', a) {
        if( #var(prefix)InformationDevices(a) != None ) {
            ReplaceInformationDevice(#var(prefix)InformationDevices(a));
        }
#ifdef gmdxnotae
        else if( GMDXTutorialCube(a) != None ) {
            ReplaceGMDXTutorialCube(GMDXTutorialCube(a));
        }
        else if( NewClipboard2(a) != None ) {
            ReplaceGMDXClipboard(NewClipboard2(a));
        }
#endif
        else if( #var(prefix)AllianceTrigger(a) != None ) {
            ReplaceAllianceTrigger(#var(prefix)AllianceTrigger(a));
        }
        else if( #var(prefix)OrdersTrigger(a) != None ) {
            ReplaceOrdersTrigger(#var(prefix)OrdersTrigger(a));
        }
        else if( #var(prefix)ShakeTrigger(a) != None ) {
            ReplaceShakeTrigger(#var(prefix)ShakeTrigger(a));
        }
        else if( #var(prefix)ClothesRack(a) != None ) {
            ReplaceClothesRack(#var(prefix)ClothesRack(a));
        }
        else if( a.class==class'#var(prefix)Toilet') {
            ReplaceToilet(#var(prefix)Toilet(a));
        }
        else if( a.class==class'#var(prefix)Toilet2') {
            ReplaceToilet2(#var(prefix)Toilet2(a));
        }
        else if( #var(prefix)ShowerFaucet(a) != None ) {
            ReplaceShowerFaucet(#var(prefix)ShowerFaucet(a));
        }
        else if( #var(prefix)ShipsWheel(a) != None ) {
            ReplaceShipsWheel(#var(prefix)ShipsWheel(a));
        }
        else if( a.class==class'#var(prefix)WaterCooler' ) {
            ReplaceWaterCooler(#var(prefix)WaterCooler(a));
        }
        else if( a.class==class'#var(prefix)WaterFountain' ) {
            ReplaceWaterFountain(#var(prefix)WaterFountain(a));
        }
        else if( #var(prefix)Keypad(a) != None ) {
            ReplaceKeypad(#var(prefix)Keypad(a));
        }
        else if( #var(prefix)Button1(a) != None ) {
            ReplaceButton1(#var(prefix)Button1(a));
        }
        else if( #var(prefix)WHPiano(a) != None ) {
            ReplacePiano(#var(prefix)WHPiano(a));
        }
        else if( #var(prefix)MissionEndgame(a) != None && !#defined(hx) ) {
            ReplaceMissionEndgame(#var(prefix)MissionEndgame(a));
        }
#ifdef revision
        else if( RevisionMissionEndgame(a) != None) {
            ReplaceRevMissionEndgame(RevisionMissionEndgame(a));
        }
        else if( RevisionMissionIntro(a) != None) {
            ReplaceRevMissionIntro(RevisionMissionIntro(a));
        }
#elseif vmd2
        else if( a.class.name == 'RevisionMissionEndgame') {
            CreateRevMissionEndgamePiggyback(MissionScript(a));
        }
        else if( a.class.name == 'RevisionMissionIntro') {
            CreateRevMissionIntroPiggyback(MissionScript(a));
        }
#endif
        else if( #var(prefix)MissionIntro(a) != None ) {
            ReplaceMissionIntro(#var(prefix)MissionIntro(a));
        }
        else if( #var(prefix)Poolball(a) != None ) {
            ReplacePoolball(#var(prefix)Poolball(a));
        }
        else if( #var(prefix)Pinball(a) != None ) {
            ReplaceGenericDecoration(a,class'DXRPinball');
        }
        else if( #var(prefix)Trashbag(a) != None ) {
            ReplaceGenericDecoration(a,class'DXRTrashbag');
        }
        else if( #var(prefix)Trashbag2(a) != None ) {
            ReplaceGenericDecoration(a,class'DXRTrashbag2');
        }
        else if( #var(prefix)CeilingFan(a) != None ) {
            ReplaceCeilingFan(#var(prefix)CeilingFan(a));
        }
        else if( #var(prefix)ComputerPublic(a) != None ) {
            ReplaceComputerPublic(#var(prefix)ComputerPublic(a));
        }
#ifndef hx
        else if( #var(prefix)ComputerPersonal(a) != None ) {
            ReplaceComputerPersonal(#var(prefix)ComputerPersonal(a));
        }
        else if( #var(prefix)ComputerSecurity(a) != None ) {
            ReplaceComputerSecurity(#var(prefix)ComputerSecurity(a));
        }
        else if( #var(prefix)ATM(a) != None ) {
            ReplaceATM(#var(prefix)ATM(a));
        }
#endif
#ifdef hx
        else if( #var(prefix)Binoculars(a) != None ) {
            ReplaceBinoculars(#var(prefix)Binoculars(a));
        }
#endif
        else if( #var(prefix)Faucet(a) != None ) {
            ReplaceFaucet(#var(prefix)Faucet(a));
        }
        else if( #var(prefix)BarrelFire(a) != None ) {
            ReplaceGenericDecoration(a,class'DXRBarrelFire');
        }
        else if( #var(prefix)BoneSkull(a) != None ) {
            ReplaceGenericDecoration(a,class'DXRSkull');
        }
        else if( #var(prefix)BoneFemur(a) != None ) {
            ReplaceGenericDecoration(a,class'DXRFemur');
        }
        else if( a.class==class'#var(prefix)VendingMachine' ) {
            ReplaceVendingMachine(#var(prefix)VendingMachine(a));
        }
        else if( #var(prefix)CigaretteMachine(a) != None ) {
            ReplaceGenericDecoration(a,class'DXRCigaretteMachine');
        }
        else if( #var(prefix)Earth(a) != None ) {
            ReplaceGenericDecoration(a,class'DXREarth');
        }
        else if( #var(prefix)LuciusDeBeers(a) != None ) {
            ReplaceLucius(#var(prefix)LuciusDeBeers(a));
        }
        else if( #var(prefix)AlarmUnit(a) != None ) {
            ReplaceAlarmUnit(#var(prefix)AlarmUnit(a));
        }
        else if( #var(prefix)Cart(a) != None ) {
            ReplaceGenericDecoration(a,class'#var(injectsprefix)Cart');
        }
#ifdef gmdxnotae
        else if( WeaponGEPGun(a) != None ) {
            ReplaceGepGun(WeaponGEPGun(a));
        }
        else if( ScriptedGrenadeTrigger(a) != None ) {
            //These are being replaced to fix ADS triggering the scripted grenades
            //GMDX: AE already fixes this in a reasonable way, so no need to replace there
            ReplaceScriptedGrenadeTrigger(ScriptedGrenadeTrigger(a));
        }
#endif
        //Leave this at the end of the list (or at least make sure there are no containers after it)
        else if( #var(prefix)Containers(a) != None ) {
            ReplaceContainerContents(#var(prefix)Containers(a));
        }
    }
}
#ifdef revision
function class<Actor> ReplaceClassName(class<Actor> inv)
#else
function class<inventory> ReplaceClassName(class<inventory> inv)
#endif
{
    switch(inv){
#ifdef hx
        case class'#var(prefix)Binoculars':
            return class'DXRBinoculars';
#endif
#ifdef gmdxnotae
        case class'WeaponGEPGun':
            return class'GMDXGEPGun';
#endif
        default:
            return inv;
    }
    return inv;
}

function ReplaceContainerContents(#var(prefix)Containers a)
{
    a.contents = ReplaceClassName(a.contents);
    a.content2 = ReplaceClassName(a.content2);
    a.content3 = ReplaceClassName(a.content3);
}


function ReplaceInformationDevice(#var(prefix)InformationDevices a)
{
    local DXRInformationDevices n;
    local DynamicLight lt;

    n = DXRInformationDevices(SpawnReplacement(a, class'DXRInformationDevices'));
    if(n == None)
        return;

    if (#defined(hx)){
        //HX bingo reading goals get marked when added to vault.  Just add all of them.
        n.bAddToVault = True;
    } else {
        n.bAddToVault = a.bAddToVault;
    }

    SetInfoDeviceTextTag(n,a.TextTag,,a.TextPackage);

    n.imageClass = a.imageClass;
    n.msgNoText = a.msgNoText;
    n.ImageLabel = a.ImageLabel;
    n.AddedToDatavaultLabel = a.AddedToDatavaultLabel;
    n.defaultItemName = a.Default.ItemName;

    //Move dynamic lights that might be based on the info device
    foreach a.BasedActors(class'DynamicLight', lt) {
        lt.SetBase(n);
    }

    ReplaceDeusExDecoration(a, n);

    a.Destroy();
}

#ifdef gmdxnotae
//The GMDXv9 GMDXTutorialCube extends from DeusExDecoration, and is hacky as fuck.
//Pass the information into a DXRInformationDevices so that it can work like other ones
function ReplaceGMDXTutorialCube(GMDXTutorialCube a)
{
    local DXRInformationDevices n;
    local DynamicLight lt;
    local int GMDXTextNum;

    n = DXRInformationDevices(SpawnReplacement(a, class'DXRInformationDevices'));
    if(n == None)
        return;

    n.bAddToVault = true;

    //This gets the value of the enum, but the text strings are 1 indexed
    //Eg. GMDXTextNum=1 aligns to GMDXText2 in the GMDXTutorialCube
    GMDXTextNum = int(a.HackText);

    //Find the plaintext
    n.plaintext = a.GetPropertyText("GMDXText"$string(GMDXTextNum+1));

    //Make the plaintextTag (Try to align it to the AE ones)
    n.plaintextTag = "V9Datacube"$string(GMDXTextNum);

    //Just so it kind of aligns with AE
    n.TextPackage="GMDXText";

    n.msgNoText = class'Datacube'.default.msgNoText;
    n.ImageLabel = class'Datacube'.default.ImageLabel;
    n.AddedToDatavaultLabel = class'Datacube'.default.AddedToDatavaultLabel;
    n.defaultItemName = class'Datacube'.default.ItemName;

    //Move dynamic lights that might be based on the info device
    foreach a.BasedActors(class'DynamicLight', lt) {
        lt.SetBase(n);
    }

    ReplaceDeusExDecoration(a, n);

    a.Destroy();
}


//The GMDXv9 Clipboard2 also extends from DeusExDecoration, and is hacky as fuck.
//Pass the information into a DXRInformationDevices so that it can work like other ones
function ReplaceGMDXClipboard(NewClipboard2 a)
{
    local DXRInformationDevices n;
    local DynamicLight lt;
    local int GMDXTextNum;

    n = DXRInformationDevices(SpawnReplacement(a, class'DXRInformationDevices'));
    if(n == None)
        return;

    n.bAddToVault = true;

    //This gets the value of the enum, but the text strings are 1 indexed
    //Eg. GMDXTextNum=1 aligns to GMDXText2 in the GMDXTutorialCube
    if (a.sClip){
        GMDXTextNum=1;
        n.plaintext = a.HackText;
    } else if (a.sClip2){
        GMDXTextNum=2;
        n.plainText = a.hackText2;
    }

    //Make the plaintextTag (Try to align it to the AE ones)
    n.plaintextTag = "V9Clipboard"$string(GMDXTextNum);

    //Just so it kind of aligns with AE
    n.TextPackage="GMDXText";

    n.msgNoText = class'Datacube'.default.msgNoText;
    n.ImageLabel = class'Datacube'.default.ImageLabel;
    n.AddedToDatavaultLabel = class'Datacube'.default.AddedToDatavaultLabel;
    n.defaultItemName = class'NewClipboard2'.default.ItemName;

    //Move dynamic lights that might be based on the info device
    foreach a.BasedActors(class'DynamicLight', lt) {
        lt.SetBase(n);
    }

    ReplaceDeusExDecoration(a, n);

    a.Destroy();
}
#endif

function ReplaceKeypad(#var(prefix)Keypad a)
{
    local DXRKeypad n;
    local int i;
    local DXRPasswords pass;
#ifndef hx
    if(a.IsA('DXRKeypad'))
        return;

    n = DXRKeypad(SpawnReplacement(a, class'DXRKeypad'));
    if(n==None)
        return;
    n.validCode = a.validCode;
    n.successSound = a.successSound; //I doubt this is ever changed from default, but let's be safe
    n.failureSound = a.failureSound; //I doubt this is ever changed from default, but let's be safe
    n.FailEvent = a.FailEvent;
    n.bToggleLock = a.bToggleLock;
    n.hackStrength = a.hackStrength;
    n.initialhackStrength = a.initialhackStrength;
    n.bHackable = a.bHackable;
    for (i=0;i<ArrayCount(a.UnTriggerEvent);i++){
        n.UnTriggerEvent[i]=a.UnTriggerEvent[i];
    }

    //Make it look like the right kind of keypad
    n.Mesh = a.Mesh;
    n.SetCollisionSize(a.CollisionRadius,a.CollisionHeight);

    pass = DXRPasswords(class'DXRPasswords'.static.Find());
    if (pass!=None){
        pass.UpdateKnownPasswords(n);
    }

    ReplaceDeusExDecoration(a, n);
    a.Destroy();
#endif
}

function ReplaceAlarmUnit(#var(prefix)AlarmUnit a)
{
    local DXRAlarmUnit n;
    local int i;

#ifndef hx
    if(a.IsA('DXRAlarmUnit'))
        return;

    n = DXRAlarmUnit(SpawnReplacement(a, class'DXRAlarmUnit'));
    if(n==None)
        return;
    n.alarmTimeout = a.alarmTimeout;
    n.Alliance = a.Alliance;
    n.confusionTimer = a.confusionTimer;
    n.confusionDuration = a.confusionDuration;
    n.hackStrength = a.hackStrength;
    n.initialhackStrength = a.initialhackStrength;
    n.bHackable = a.bHackable;
    for (i=0;i<ArrayCount(a.UnTriggerEvent);i++){
        n.UnTriggerEvent[i]=a.UnTriggerEvent[i];
    }

    ReplaceDeusExDecoration(a, n);
    a.Destroy();
#endif
}

function ReplaceButton1(#var(prefix)Button1 a)
{
    local DXRButton1 n;
    if(a.IsA('DXRButton1'))
        return;

    n = DXRButton1(SpawnReplacement(a, class'DXRButton1'));
    if(n==None)
        return;
    n.ButtonType = a.ButtonType;
    n.RandoButtonType=RBT_Vanilla; //Default to the vanilla button textures

    ReplaceDeusExDecoration(a, n);
    a.Destroy();
    n.SetSkin(n.ButtonType,n.bLit); //Get the skins applied appropriately
}

function ReplaceFaucet(#var(prefix)Faucet a)
{
    local DXRFaucet n;
    if(a.IsA('DXRFaucet'))
        return;

    n = DXRFaucet(SpawnReplacement(a, class'DXRFaucet'));
    if(n==None)
        return;
    ReplaceDeusExDecoration(a, n);
    n.bOpen = a.bOpen;
    n.waterGen.bSpewing = a.waterGen.bSpewing;
    n.waterGen.SoundVolume = a.waterGen.SoundVolume;
    a.Destroy();
}

function ReplaceLucius(#var(prefix)LuciusDeBeers a)
{
    local DXRLuciusDeBeers n;
    if(a.IsA('DXRLuciusDeBeers'))
        return;

    n = DXRLuciusDeBeers(SpawnReplacement(a, class'DXRLuciusDeBeers'));
    if(n==None)
        return;
    ReplaceDeusExDecoration(a, n);
    n.minDamageThreshold=n.Default.minDamageThreshold;
    n.HitPoints=n.Default.HitPoints;
    n.BindName=a.BindName;
    n.ConBindEvents();
    a.Destroy();
}

function ReplacePiano(#var(prefix)WHPiano a)
{
    local DXRPiano n;
    if(a.IsA('DXRPiano'))
        return;

    n = DXRPiano(SpawnReplacement(a, class'DXRPiano'));
    if(n==None)
        return;
    ReplaceDeusExDecoration(a, n);
    n.HitPoints=n.Default.HitPoints; //Since the new piano has more hitpoints than the original...
    a.Destroy();
}

function ReplaceBinoculars(#var(prefix)Binoculars a)
{
    local DXRBinoculars n;
    if(a.IsA('DXRBinoculars'))
        return;

    n = DXRBinoculars(SpawnReplacement(a, class'DXRBinoculars'));
    if(n==None)
        return;
    ReplacePickup(a, n);
    a.Destroy();
}

function ReplaceGEPGun(WeaponGEPGUN a)
{
#ifdef gmdxnotae
    local GMDXGepGun n;
    n = GMDXGepGun(SpawnReplacement(a, class'GMDXGepGun'));
    if(n == None)
        return;

    ReplaceWeapon(a, n);
    a.Destroy();
#endif
}

#ifdef gmdxnotae
function ReplaceScriptedGrenadeTrigger(ScriptedGrenadeTrigger a)
{
    local DXRScriptedGrenadeTrigger n;

    n = DXRScriptedGrenadeTrigger(SpawnReplacement(a, class'DXRScriptedGrenadeTrigger'));
    if(n == None)
        return;

    n.bNoMoverCheck = a.bNoMoverCheck;
    n.CheckHumanRadius = a.CheckHumanRadius;
    n.CheckMoverRadius = a.CheckMoverRadius;
    n.CheckGasRadius = a.CheckGasRadius;

    ReplaceTrigger(a, n);
    a.Destroy();
}
#endif

function ReplaceAllianceTrigger(#var(prefix)AllianceTrigger a)
{
    local DXRAllianceTrigger n;
    local int i;
    n = DXRAllianceTrigger(SpawnReplacement(a, class'DXRAllianceTrigger'));
    if(n == None)
        return;

    n.Alliance = a.Alliance;
    for(i=0; i<ArrayCount(a.Alliances); i++) {
        n.Alliances[i].AllianceName = a.Alliances[i].AllianceName;
        n.Alliances[i].AllianceLevel = a.Alliances[i].AllianceLevel;
        n.Alliances[i].bPermanent = a.Alliances[i].bPermanent;
    }

    ReplaceTrigger(a, n);
    a.Destroy();
}

function ReplaceOrdersTrigger(#var(prefix)OrdersTrigger a)
{
    local DXROrdersTrigger n;
    n = DXROrdersTrigger(SpawnReplacement(a, class'DXROrdersTrigger'));
    if(n == None)
        return;

    n.Orders = a.Orders;
    n.ordersTag = a.ordersTag;

    ReplaceTrigger(a, n);
    a.Destroy();
}

function ReplaceShakeTrigger(#var(prefix)ShakeTrigger a)
{
    local DXRShakeTrigger n;
    n = DXRShakeTrigger(SpawnReplacement(a, class'DXRShakeTrigger'));
    if(n == None)
        return;

    n.shakeTime = a.shakeTime;
    n.shakeRollMagnitude = a.shakeRollMagnitude;
    n.shakeVertMagnitude = a.shakeVertMagnitude;

    ReplaceTrigger(a, n);
    a.Destroy();
}

function ReplaceShipsWheel(#var(prefix)ShipsWheel a)
{
    local DXRShipsWheel n;
    n = DXRShipsWheel(SpawnReplacement(a, class'DXRShipsWheel'));
    if(n == None)
        return;

    ReplaceDecoration(a, n);

    a.Destroy();
}

function ReplaceWaterFountain(#var(prefix)WaterFountain a)
{
    local DXRWaterFountain n;
    n = DXRWaterFountain(SpawnReplacement(a, class'DXRWaterFountain'));
    if(n == None)
        return;

    ReplaceDecoration(a, n);

    DestroyOutOfWorld(a);
}

function ReplaceWaterCooler(#var(prefix)WaterCooler a)
{
    local DXRWaterCooler n;
    n = DXRWaterCooler(SpawnReplacement(a, class'DXRWaterCooler'));
    if(n == None)
        return;

    ReplaceDecoration(a, n);

    DestroyOutOfWorld(a);
}

function ReplaceVendingMachine(#var(prefix)VendingMachine a)
{
    local DXRVendingMachine n;
    n = DXRVendingMachine(SpawnReplacement(a, class'DXRVendingMachine'));
    if(n == None)
        return;

    n.SkinColor=a.SkinColor;
    n.PreBeginPlay();
    n.BeginPlay();
    ReplaceDecoration(a, n);

    a.Destroy();
}

function ReplacePoolball(#var(prefix)Poolball a)
{
    local DXRPoolball n;
    local PoolTableManager ptm;

    n = DXRPoolball(SpawnReplacement(a, class'DXRPoolball'));
    if(n == None)
        return;

    n.SkinColor = a.SkinColor;
    n.Skin = a.Skin;
    ReplaceDecoration(a, n);

    //Update the PoolTableManager that this ball belongs to
    ptm = PoolTableManager(a.Owner);
    if (ptm!=None && ptm.BallOwnedHere(a)){
        ptm.AddBall(n,true); //Replace the old ball with the new one in the PTM
    }

    a.Destroy();
}

function ReplaceCeilingFan(#var(prefix)CeilingFan a)
{
    local Actor n;

    n = SpawnReplacement(a, class'DXRCeilingFan');

    ReplaceDeusExDecoration(a,#var(DeusExPrefix)Decoration(n));

    if(n == None)
        return;

    DXRCeilingFan(n).bHighlight=DXRCeilingFan(n).Default.bHighlight;
    DXRCeilingFan(n).RotationRate.Yaw=a.RotationRate.Yaw; //Copy the rotation speed across
    DXRCeilingFan(n).InitFanSpeed(); //Make sure this new fan is set up with the correctly copied RotationRate

    a.Destroy();
}

function ReplaceGenericDecoration(Actor a, class<Actor> newClass)
{
    local Actor n;

    n = SpawnReplacement(a, newClass);

    if(n == None)
        return;

    if (#var(DeusExPrefix)Decoration(n)!=None){
        ReplaceDeusExDecoration(#var(DeusExPrefix)Decoration(a),#var(DeusExPrefix)Decoration(n));
    } else if (Decoration(n)!=None) {
        //This shouldn't really be necessary, but just to cover my ass
        ReplaceDecoration(Decoration(a),Decoration(n));
    } else {
        //Seriously, how did we get here
        UpdateActorReferences(a, n);
    }

    DestroyOutOfWorld(a);
}

function ReplaceToilet(#var(prefix)Toilet a)
{
    local DXRToilet n;
    n = DXRToilet(SpawnReplacement(a, class'DXRToilet'));
    if(n == None)
        return;

    n.SkinColor = a.SkinColor;
    n.Skin = a.Skin;
    ReplaceDecoration(a, n);

    a.Destroy();
}

function ReplaceToilet2(#var(prefix)Toilet2 a)
{
    local DXRToilet2 n;
    n = DXRToilet2(SpawnReplacement(a, class'DXRToilet2'));
    if(n == None)
        return;

    n.SkinColor = a.SkinColor;
    n.Skin = a.Skin;
    ReplaceDecoration(a, n);
#ifdef hx
    n.PrecessorName = a.PrecessorName;
#endif
    a.Destroy();
}

function ReplaceShowerFaucet(#var(prefix)ShowerFaucet a)
{
    local DXRShowerFaucet n;
    local int i;

    if(a.IsA('DXRShowerFaucet'))
        return;

    n = DXRShowerFaucet(SpawnReplacement(a, class'DXRShowerFaucet'));
    if(n == None)
        return;

    n.Skin = a.Skin;
    n.bOpen = a.bOpen;

    ReplaceDecoration(a, n);
    n.PostBeginPlay();

    //Make sure the water generators are in the right mode
    //They seem to always start turned on
    for(i=0; i<ArrayCount(n.waterGen); i++) {
        if (n.bOpen != n.waterGen[i].bSpewing) {
            n.waterGen[i].Trigger(None,None);
        }
    }
#ifdef hx
    n.PrecessorName = a.PrecessorName;
#endif
    a.Destroy();
}

function ReplaceClothesRack(#var(prefix)ClothesRack a)
{
    local DXRClothesRack n;
    n = DXRClothesRack(SpawnReplacement(a, class'DXRClothesRack'));
    if(n == None)
        return;

    n.SkinColor = a.SkinColor;
    n.Skin = a.Skin;
    ReplaceDecoration(a, n);
#ifdef hx
    n.PrecessorName = a.PrecessorName;
#endif
    a.Destroy();
}

function ReplaceTrigger(#var(prefix)Trigger a, #var(prefix)Trigger n)
{
    n.TriggerType = a.TriggerType;
    n.Message = a.Message;
    n.bTriggerOnceOnly = a.bTriggerOnceOnly;
    n.bInitiallyActive = a.bInitiallyActive;
    n.ClassProximityType = a.ClassProximityType;
    n.RepeatTriggerTime = a.RepeatTriggerTime;
    n.ReTriggerDelay = a.ReTriggerDelay;
    n.TriggerTime = a.TriggerTime;
    n.DamageThreshold = a.DamageThreshold;
    n.TriggerActor = a.TriggerActor;
    n.TriggerActor2 = a.TriggerActor2;

    UpdateActorReferences(a,n);
}

function CopyAugmentiqueSkin(DeusExWeapon a, DeusExWeapon n)
{
#ifdef gmdxae
    local WeaponSkinManagerBase skinman;

    skinman = class'WeaponSkinManagerBase'.static.GetManager(self);
    if (skinman==None) return;

    n.currentWeaponSkin = a.currentWeaponSkin;
    skinman.UpdateWeaponSkinTextures(n);
    skinman.ApplyWeaponSkin(n,false);
#endif
}

function #var(DeusExPrefix)Weapon ReplaceWeapon(#var(DeusExPrefix)Weapon a, #var(DeusExPrefix)Weapon n)
{
    local ScriptedPawn owner;
    local bool bWasDrawn;
    owner = ScriptedPawn(a.Owner);
    if(owner != None && owner.Weapon == a) {
        bWasDrawn = true;
    }
    UpdateActorReferences(a, n); //Particularly for VMD2, but the other stuff is nice too
    a.Destroy();
    if(owner != None) {
        GiveExistingItem(owner, n);
        if(bWasDrawn) {
            owner.SetupWeapon(true, true);
            owner.SetWeapon(n);
        }
    }
    CopyAugmentiqueSkin(a,n);
}

function #var(DeusExPrefix)Pickup ReplacePickup(#var(DeusExPrefix)Pickup a, #var(DeusExPrefix)Pickup n)
{
    local ScriptedPawn owner;
    local #var(PlayerPawn) player;
    owner = ScriptedPawn(a.Owner);
    player = #var(PlayerPawn)(a.Owner);
    UpdateActorReferences(a, n); //Particularly for VMD2, but the other stuff is nice too
    a.Destroy();
    if(owner != None) {
        GiveExistingItem(owner, n);
    } else if (player != None) {
        GiveExistingItem(player, n);
    }
}


function ReplaceDeusExDecoration(#var(DeusExPrefix)Decoration a, #var(DeusExPrefix)Decoration n)
{
#ifdef hx
    n.PrecessorName = a.PrecessorName;
    n.bClientHighlight = a.bClientHighlight;
#endif
    n.bInvincible = a.bInvincible;
    n.HitPoints = a.HitPoints;
    n.minDamageThreshold = a.minDamageThreshold;
    n.FragType = a.FragType;
    n.bFlammable = a.bFlammable;
    n.Flammability = a.Flammability;
    n.explosionDamage = a.explosionDamage;
    n.explosionRadius = a.explosionRadius;
    n.bHighlight = a.bHighlight;
    n.ItemArticle = a.ItemArticle;
    n.ItemName = a.ItemName;
    n.bTravel = a.bTravel;
    n.bFloating = a.bFloating;
    n.origRot = a.origRot;
    n.moverTag = a.moverTag;
    n.bCanBeBase = a.bCanBeBase;
    n.bGenerateFlies = a.bGenerateFlies;
    n.pushSoundId = a.pushSoundId;

    //Duplicate any conversation information across (This is all in Actor)
    //Note that ConBindEvents only exists at the DeusExDecoration level,
    //so this can't be moved down to ReplaceDecoration
    n.BindName = a.BindName;
    n.BarkBindName = a.BarkBindName;
    n.FamiliarName = a.FamiliarName;
    n.UnfamiliarName = a.UnfamiliarName;
    n.ConBindEvents();

    AttachMoverTag(n);

    ReplaceDecoration(a, n);
}

function ReplaceDecoration(Decoration a, Decoration n)
{
    n.bPushable = a.bPushable;
    n.EffectWhenDestroyed = a.EffectWhenDestroyed;
    n.bIsSecretGoal = a.bIsSecretGoal;

    UpdateActorReferences(a,n);
    /*
var() bool bOnlyTriggerable;
var bool bSplash;
var bool bBobbing;
var bool bWasCarried;
var() sound PushSound;
var const int	 numLandings; // Used by engine physics.
var() class<inventory> contents;
var() class<inventory> content2;
var() class<inventory> content3;
var() sound EndPushSound;
var bool bPushSoundPlaying;

// DEUS_EX AJY
// Converstion Crap
var Float   BaseEyeHeight;
*/
}

function ReplaceMissionEndgame(#var(prefix)MissionEndgame a)
{
    local DXRMissionEndgame n;
    if(DXRMissionEndgame(a) != None) return;

    n = DXRMissionEndgame(SpawnReplacement(a, class'DXRMissionEndgame'));
    if(n == None)
        return;

    a.Destroy();
}

#ifdef revision
function ReplaceRevMissionEndgame(RevisionMissionEndgame a)
{
    //Theoretically, we'd want to replace with a DXRRevMissionEndgame,
    //except that RevJCDentonMale doesn't let you skip to the ending
    //when it's on a RevisionMissionEndgame, so let's not do this for now

    local DXRRevMissionEndgame n;
    local DXRMissionEndgame n2;

    if (dxr.localURL!="ENDGAME4" && dxr.localURL!="ENDGAME4REV"){
        if(DXRRevMissionEndgame(a) != None) return;

        n = DXRRevMissionEndgame(SpawnReplacement(a, class'DXRRevMissionEndgame'));
        if(n == None)
            return;

        a.Destroy();
    } else {
        //if(DXRRevMissionEndgame(a) != None) return;

        n2 = DXRMissionEndgame(SpawnReplacement(a, class'DXRMissionEndgame'));
        if(n2 == None)
            return;

        a.Destroy();
    }
}

function ReplaceRevMissionIntro(RevisionMissionIntro a)
{
    local DXRRevMissionIntro n;

    if(DXRRevMissionIntro(a) != None) return;

    n = DXRRevMissionIntro(SpawnReplacement(a, class'DXRRevMissionIntro'));
    if(n == None)
        return;

    a.Destroy();
}
#endif

#ifdef vmd2
//We can't create a hard dependency on the Revision package, so instead of replacing the script,
//create a piggyback script that runs alongside it to handle our own changes
function CreateRevMissionEndgamePiggyback(MissionScript a)
{
    local DXRMissionEndgamePiggyback n;

    if (a==None) return; //All the endgames (including 4) *should* have a script in Revision, and they should (obviously) always be an actual MissionScript

    n = Spawn(class'DXRMissionEndgamePiggyback');
    n.Init(a);

}

function CreateRevMissionIntroPiggyback(MissionScript a)
{
    local DXRMissionIntroPiggyback n;

    if (a==None) return;

    n = Spawn(class'DXRMissionIntroPiggyback');
    n.Init(a);

}
#endif

function ReplaceMissionIntro(#var(prefix)MissionIntro a)
{
    local DXRMissionIntro n;
    if(DXRMissionIntro(a) != None) return;

    n = DXRMissionIntro(SpawnReplacement(a, class'DXRMissionIntro'));
    if(n == None)
        return;

    a.Destroy();
}

function ReplaceComputerPublic(#var(prefix)ComputerPublic a)
{
    local DXRComputerPublic n;

    n = DXRComputerPublic(SpawnReplacement(a, class'DXRComputerPublic'));
    if(n == None)
        return;

    n.bulletinTag = a.bulletinTag;
    n.TextPackage = a.TextPackage;
    n.FamiliarName = a.FamiliarName;
    n.UnfamiliarName = a.UnfamiliarName;

    ReplaceDeusExDecoration(a, n);

    a.Destroy();
}

function ReplaceComputerPersonal(#var(prefix)ComputerPersonal a)
{
    local DXRComputerPersonal n;

    n = DXRComputerPersonal(SpawnReplacement(a, class'DXRComputerPersonal'));
    if(n == None)
        return;

    ReplaceComputers(a,n);

#ifdef gmdx
    n.secLevel = a.secLevel;
#endif

    a.Destroy();
}

function ReplaceComputerSecurity(#var(prefix)ComputerSecurity a)
{
    local DXRComputerSecurity n;
    local int i;

    n = DXRComputerSecurity(SpawnReplacement(a, class'DXRComputerSecurity'));
    if(n == None)
        return;

    ReplaceComputers(a,n);

    for (i=0;i<ArrayCount(n.Views);i++){
        n.Views[i].titleString=a.Views[i].titleString;
        n.Views[i].cameraTag=a.Views[i].cameraTag;
        n.Views[i].turretTag=a.Views[i].turretTag;
        n.Views[i].doorTag=a.Views[i].doorTag;
    }

#ifdef gmdx
    n.secLevel = a.secLevel;
#endif

    a.Destroy();
}

function ReplaceATM(#var(prefix)ATM a)
{
    local DXRATM n;
    local int i;
    local DXRPasswords pass;

    n = DXRATM(SpawnReplacement(a, class'DXRATM'));
    if(n == None)
        return;

    ReplaceDeusExDecoration(a, n);

#ifndef hx
    for (i=0;i<ArrayCount(n.userList);i++){
        n.userList[i].accountNumber=a.userList[i].accountNumber;
        n.userList[i].PIN=a.userList[i].PIN;
        n.userList[i].balance=a.userList[i].balance;
    }
#endif

    pass = DXRPasswords(class'DXRPasswords'.static.Find());
    if (pass!=None){
        pass.UpdateKnownPasswords(n);
    }

#ifdef gmdx
    n.ATMSecLevel = a.ATMSecLevel;
#endif

    n.lockoutDelay=a.lockoutDelay;

    a.Destroy();
}

function ReplaceComputers(#var(prefix)Computers a, #var(prefix)Computers n)
{
    local int i;
    local DXRPasswords pass;

    for(i=0;i<ArrayCount(n.specialOptions);i++){
        n.specialOptions[i].Text=a.specialOptions[i].Text;
        n.specialOptions[i].TriggerText=a.specialOptions[i].TriggerText;
        n.specialOptions[i].userName=a.specialOptions[i].userName;
        n.specialOptions[i].TriggerEvent=a.specialOptions[i].TriggerEvent;
        n.specialOptions[i].UnTriggerEvent=a.specialOptions[i].UnTriggerEvent;
        n.specialOptions[i].bTriggerOnceOnly=a.specialOptions[i].bTriggerOnceOnly;
        n.specialOptions[i].bAlreadyTriggered=a.specialOptions[i].bAlreadyTriggered;
    }

    for(i=0;i<ArrayCount(n.userList);i++){
        n.userList[i].userName=a.userList[i].userName;
        n.userList[i].password=a.userList[i].password;
        n.userList[i].accessLevel=a.userList[i].accessLevel;
    }

    pass = DXRPasswords(class'DXRPasswords'.static.Find());
    if (pass!=None){
        pass.UpdateKnownPasswords(n);
    }

    n.bOn = a.bOn;
    n.bAnimating=a.bAnimating;
    n.bLockedOut=a.bLockedOut;
    n.lockoutDelay=a.lockoutDelay;
    n.lockoutTime=a.lockoutTime;
    n.lastHackTime=a.lastHackTime;
    n.msgLockedOut=a.msgLockedOut;
    n.nodeName=a.nodeName;
    n.titleString=a.titleString;
    n.titleTexture=a.titleTexture;
    n.TextPackage=a.TextPackage;

    n.ComputerNode=a.ComputerNode;

    n.lastAlarmTime=a.lastAlarmTime;
    n.alarmTimeout=a.alarmTimeout;
    n.CompInUseMsg=a.CompInUseMsg;

    ReplaceDeusExDecoration(a, n);
}

function UpdateActorReferences(Actor a, Actor n)
{
    local DXRMissions missions;
    local DXREvents   events;
    local DXRHoverHint hoverhint;

    missions = DXRMissions(class'DXRMissions'.static.Find());
    events   = DXREvents(class'DXREvents'.static.Find());

    if (missions!=None){
        missions.ReplaceGoalActor(a,n);
    }

    if (events!=None){
        events.ReplaceWatchedActor(a,n);
    }

    foreach AllActors(class'DXRHoverHint',hoverhint){
        hoverhint.ReplaceActor(a,n);
    }

    UpdateVMD2PathRebuildReferences(a,n);

    PopulateReplacedActors();
    replacements.AddReplacement(a,n); //Log the replacement
}

//VMD2 does some tomfoolery that removes collision, then adds it back in a later frame
//In theory we can replace actors in between those two actions, leaving the replaced
//actor with no collision, preventing highlighting
function UpdateVMD2PathRebuildReferences(Actor a, Actor n)
{
#ifdef vmd2
    local VMDLadderPointAdder lpa;
    local int i;

    foreach AllActors(class'VMDLadderPointAdder',lpa){
        //Update any references to the old actor that might have already had collision changed
        lpa.SwapCollisionReferences(a,n);
    }
#endif
}
