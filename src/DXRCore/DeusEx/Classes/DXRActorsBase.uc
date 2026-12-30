class DXRActorsBase extends DXRBase abstract;

var class<Actor> _skipactor_types[6];

struct LocationNormal {
    var vector loc;
    var vector norm;
};

struct FMinMax {
    var float min;
    var float max;
};

struct ActorSort {
    var Actor a;
    var int sortVal;
};


struct safe_rule {
    var name item_name;
    var string package_name;
    var vector min_pos;
    var vector max_pos;
    var bool allow;
};

function CheckConfig()
{
    local int i;

    i=0;
    _skipactor_types[i++] = class'#var(prefix)NanoKey';
    if(#defined(gmdx))
        _skipactor_types[i++] = class'#var(prefix)CrateUnbreakableLarge';

    Super.CheckConfig();
}

function NudgeOutOfOverlap(Actor a)
{
    local Actor other,basedActor;
    local Actor based[10];
    local vector baseOffset[10];
    local vector newLoc;
    local int i;

    foreach a.RadiusActors(class'Actor',other,Max(a.CollisionHeight,a.CollisionRadius)*2){ //A bit of radius slop, since this is spherical radius, afaik
        if (other==a) continue; //Don't nudge yourself
        if (Inventory(Other)==None && #var(prefix)InformationDevices(Other)==None) continue; //Only nudge inventory objects and information devices for now
        if (class'DXRActorsBase'.static.ActorOverlappingOther(other,a,1.01)==False) continue; //Check for cylindrical overlap (1.0 slop factor seemed not *quite* right for really bad edge cases)

        for(i=0;i<ArrayCount(based);i++){ based[i]=None; } //Clear the array
        i=0;
        foreach other.BasedActors(class'Actor',basedActor){
            if (DynamicLight(basedActor)==None) continue; //Skip everything but dynamic lights (For datacubes) for now?
            baseOffset[i]=basedActor.Location - other.Location;
            based[i++]=basedActor;
            basedActor.SetBase(Level); //Temporarily store this based on the level (Dynamic Light self destructs with None base)
        }

        //Nudge it up
        newLoc = other.Location;
        newLoc.Z = a.Location.Z + a.CollisionHeight + other.CollisionHeight + 5;
        other.SetLocation(newLoc);
        other.SetPhysics(PHYS_Falling);
        other.SetBase(None); //SetLocation should have nuked it already, but just in case

        if (other.bCollideActors && !other.bBlockActors){
            //Make sure bBlockActors is set so the nudged object doesn't
            //fall through whatever we're nudging it out of
            other.SetCollision(true, true, other.bBlockPlayers);
        }

        //Put the based actors back
        for(i=0;i<ArrayCount(based);i++){
            if (based[i]==None) continue;
            based[i].SetLocation(newLoc+baseOffset[i]);
            based[i].SetBase(other);
        }

        //player().ClientMessage("Nudging "$other$" up out of "$a);
    }
}

function SwapAll(string classname, float percent_chance, optional bool fix_based)
{
    local Actor temp[4096];
    local Actor a;
    local int num, i, slot;
    local class<Actor> c;

    SetSeed( "SwapAll " $ classname );
    num=0;
    c = GetClassFromString(classname, class'Actor');
    foreach AllActors(c, a)
    {
        if( SkipActor(a) ) continue;
        temp[num++] = a;
    }

    if(num<2) {
        l("SwapAll(" $ classname $ ", " $ percent_chance $ ") only found " $ num);
        return;
    }

    for(i=num-1; i>=0; i--) { // Fisher-Yates shuffle the array before swapping the actor locations (swapping actor locations can fail, shuffling the array cannot fail, Fisher-Yates works better for unfailable shuffles)
        slot = rng(i+1);
        a = temp[i];
        temp[i] = temp[slot];
        temp[slot] = a;
    }

    for(i=0; i<num; i++) {
        if( percent_chance<100 && !chance_single(percent_chance) ) continue;
        slot=rng(num-1);// -1 because we skip ourself
        if(slot >= i) slot++;
        Swap(temp[i], temp[slot],,fix_based);
    }
}

static function vector AbsEach(vector v)
{// not a real thing in math? but it's convenient
    v.X = abs(v.X);
    v.Y = abs(v.Y);
    v.Z = abs(v.Z);
    return v;
}

static function bool AnyGreater(vector a, vector b)
{
    return a.X > b.X || a.Y > b.Y || a.Z > b.Z;
}

function bool CarriedItem(Actor a)
{// I need to check Engine.Inventory.bCarriedItem
    if( PlayerPawn(a.Base) != None )
        return true;
    return a.Owner != None && a.Owner.IsA('Pawn');
}

static function bool IsHuman(class<Actor> a)
{
    return ClassIsChildOf(a, class'#var(prefix)HumanMilitary') || ClassIsChildOf(a, class'#var(prefix)HumanThug') || ClassIsChildOf(a, class'#var(prefix)HumanCivilian');
}

static function bool IsRobot(class<Actor> a)
{
    return ClassIsChildOf(a, class'Robot');
}

static function bool IsCombatRobot(class<Actor> a)
{
    return
        IsRobot(a) &&
        !ClassIsChildOf(a, class'#var(prefix)MedicalBot') &&
        !ClassIsChildOf(a, class'#var(prefix)RepairBot') &&
        !ClassIsChildOf(a, class'#var(prefix)CleanerBot');
}

static function bool IsCombatAnimal(class<Actor> a)
{
    return
        ClassIsChildOf(a, class'#var(prefix)Animal') && (
            ClassIsChildOf(a, class'#var(prefix)Doberman') ||
            ClassIsChildOf(a, class'#var(prefix)Gray') ||
            ClassIsChildOf(a, class'#var(prefix)Greasel') ||
            ClassIsChildOf(a, class'#var(prefix)Karkian')
        );
}

// Returns True if the class is an animal that never starts as an enemy
static function bool IsCritter(class<Actor> a)
{
    return ClassIsChildOf(a, class'#var(prefix)Animal') && !IsCombatAnimal(a);
}

// Returns True if the class ever starts as an enemy, even if some instances don't
static function bool IsCombatPawn(class<Actor> a)
{
    return IsHuman(a) || IsCombatRobot(a) || IsCombatAnimal(a);
}

static function bool IsRelevantPawn(class<Actor> a)
{
    return IsCombatPawn(a) && !ClassIsChildOf(a, class'Merchant');
}

static function bool IsInitialEnemy(ScriptedPawn p)
{
    return p.GetAllianceType( class'#var(PlayerPawn)'.default.Alliance ) == ALLIANCE_Hostile;
}

static function bool IsGrenade(class<Inventory> i) {
    return i == class'#var(prefix)WeaponLAM' || i == class'#var(prefix)WeaponGasGrenade' || i == class'#var(prefix)WeaponEMPGrenade' || i == class'#var(prefix)WeaponNanoVirusGrenade';
}

//Thrown weapons have "fake" ammo, that shouldn't be looted independently of the weapon itself
static function bool WeaponIsAmmo(class<Inventory> i)
{
    switch(i){
        case class'#var(prefix)WeaponLAM':
        case class'#var(prefix)WeaponGasGrenade':
        case class'#var(prefix)WeaponEMPGrenade':
        case class'#var(prefix)WeaponNanoVirusGrenade':
        case class'#var(prefix)WeaponShuriken':
            return true;
    }
    return false;

}

static function bool RemoveItem(Pawn p, class c)
{
    local ScriptedPawn sp;
    local Inventory Inv, next;
    local int i;
    local bool found;
    sp = ScriptedPawn(p);
    found = false;

    if( sp != None ) {
        for (i=0; i<ArrayCount(sp.InitialInventory); i++)
        {
            if ((sp.InitialInventory[i].Inventory != None) && (sp.InitialInventory[i].Count > 0))
            {
                if( ClassIsChildOf(sp.InitialInventory[i].Inventory, c) ) {
                    sp.InitialInventory[i].Count = 0;
                    found = True;
                }
            }
        }
    }

    for( Inv=p.Inventory; Inv!=None; Inv=next ) {
        next = Inv.Inventory;
        if ( ClassIsChildOf(Inv.class, c) ) {
            Inv.Destroy();
            found = true;
        }
    }

    return found;
}

static function bool HasItem(Pawn p, class c)
{
    local ScriptedPawn sp;
    local int i;
    sp = ScriptedPawn(p);

    if( sp != None ) {
        for (i=0; i<ArrayCount(sp.InitialInventory); i++)
        {
            if ((sp.InitialInventory[i].Inventory != None) && (sp.InitialInventory[i].Count > 0))
            {
                if( sp.InitialInventory[i].Inventory == c ) return True;
            }
        }
    }
    return p.FindInventoryType(c) != None;
}

static function bool HasItemSubclass(Pawn p, class<Inventory> c)
{
    local Inventory Inv;
    local ScriptedPawn sp;
    local int i;
    sp = ScriptedPawn(p);

    if( sp != None ) {
        for (i=0; i<ArrayCount(sp.InitialInventory); i++)
        {
            if ((sp.InitialInventory[i].Inventory != None) && (sp.InitialInventory[i].Count > 0))
            {
                if( ClassIsChildOf(sp.InitialInventory[i].Inventory, c) ) return True;
            }
        }
    }

    for( Inv=p.Inventory; Inv!=None; Inv=Inv.Inventory )
        if ( ClassIsChildOf(Inv.class, c) )
            return true;
    return false;
}

static function bool HasMeleeWeapon(Pawn p)
{
    return HasItem(p, class'#var(prefix)WeaponBaton')
        || HasItem(p, class'#var(prefix)WeaponCombatKnife')
        || HasItem(p, class'#var(prefix)WeaponCrowbar')
        || HasItem(p, class'#var(prefix)WeaponSword')
        || HasItem(p, class'#var(prefix)WeaponNanoSword');
}

static function bool IsMeleeWeapon(Inventory item)
{
    return item.IsA('#var(prefix)WeaponBaton')
        || item.IsA('#var(prefix)WeaponCombatKnife')
        || item.IsA('#var(prefix)WeaponCrowbar')
        || item.IsA('#var(prefix)WeaponSword')
        || item.IsA('#var(prefix)WeaponNanoSword');
}

static function Ammo GiveAmmoForWeapon(Pawn p, DeusExWeapon w, int add_ammo)
{
    local int i, v;
    local class<Ammo> origAmmoClass;

    if( w == None || add_ammo <= 0 )
        return None;

#ifdef vmd2
    if (w.VMDIsThrownWeapon()){
        v = class'DXRando'.static.GetVMDVersion();
        if (v>=225){
            //VMD 2.25 makes throwables track their ammo directly themselves in NumThrowables
            //Unfortunately, this property is new to 2.25, but shares a build with 2.0, so...
            i = int(w.GetPropertyText("NumThrowables"));
            //m = int(w.GetPropertyText("MaxThrowables"));
            //i = Min(m,i+add_ammo); //Don't go over the maximum
            i=i+add_ammo;
            w.SetPropertyText("NumThrowables",string(i));
            return None;
        }
    }
#endif

    origAmmoClass = w.AmmoName;
    // check if the pawn already has one of the alternate ammo types, really only useful for crossbow
    // sabot doesn't do anything different to players, 20mm and WP rockets are both pretty mean
    for(i=0; i<ArrayCount(w.AmmoNames); i++) {
        if(w.AmmoNames[i]==None || w.AmmoNames[i]==class'AmmoNone') continue;
        if(P.FindInventoryType(w.AmmoNames[i]) == None) continue;
        w.AmmoName = w.AmmoNames[i];
        break;
    }

    if ( w.AmmoName == None || w.AmmoName == Class'AmmoNone' )
        return None;

    for(i=0; i<add_ammo; i++)
        w.AmmoType = Ammo(GiveItem(p, w.AmmoName));

    if (w.AmmoName!=origAmmoClass) {
        w.AmmoName = None;
        w.LoadAmmoType(w.AmmoType);
        if (w.AmmoName == None) w.AmmoName = w.AmmoType.class;
    }
    return w.AmmoType;
}

static function Inventory GiveExistingItem(Pawn p, Inventory item, optional int add_ammo)
{
    local DeusExWeapon w;
    local Ammo a;
    local DeusExPickup pickup;
    local DeusExPlayer player;
    local bool PlayerTraveling;
    local bool VMD225Throwable;
    local int i, v;

    if( item == None ) return None;
    player = #var(PlayerPawn)(p);

    VMD225Throwable = False;
#ifdef vmd2
    if (DeusExWeapon(item)!=None && DeusExWeapon(item).VMDIsThrownWeapon()){
        v = class'DXRando'.static.GetVMDVersion();
        VMD225Throwable = (v >= 225);
    }
#endif

    if( Ammo(item) != None ) {
        a = Ammo(p.FindInventoryType(item.class));
        if( a != None ) {
            a.AmmoAmount += a.default.AmmoAmount + add_ammo;
            a.AmmoAmount = min(a.AmmoAmount, a.MaxAmmo);
            if( player != None )
                player.UpdateAmmoBeltText(a);
            item.Destroy();
            return a;
        } else {
            //Make sure the extra ammo is included even if the pawn doesn't have it already
            a = Ammo(item);
            a.AmmoAmount += add_ammo;
            a.AmmoAmount = min(a.AmmoAmount, a.MaxAmmo);
        }
    }

    if( DeusExWeapon(item) != None ) {
        if (!VMD225Throwable){
            w = DeusExWeapon(p.FindInventoryType(item.class));
            if( w != None) {
                GiveAmmoForWeapon(p, w, 1 + add_ammo);
                item.Destroy();
                return w;
            }
        } else {
            //For VMD 2.25 throwables, set the ammo in the weapon directly
            i = int(item.GetPropertyText("NumThrowables"));
            i += (add_ammo);
            item.SetPropertyText("NumThrowables",string(i));
        }
    }

    if( DeusExPickup(item) != None ) {
        pickup = DeusExPickup(p.FindInventoryType(item.class));
        if( pickup != None ) {
            if( pickup.bCanHaveMultipleCopies && pickup.NumCopies < pickup.MaxCopies ) {
                pickup.NumCopies++;
                item.Destroy();
                if( player != None )
                    player.UpdateBeltText(pickup);
                return pickup;
            } else if (pickup.bCanHaveMultipleCopies && pickup.NumCopies >= pickup.MaxCopies) {
                //Player has some, but can't get more.  Don't try to pick it up or set them as the base.
                //Disown the player entirely, otherwise if they try to pick it up again, it will follow them
                item.SetOwner(None);
                return item;
            }
        }
    }

    item.InitialState='Idle2';
    item.SetLocation(p.Location);

    if( (#defined(gmdx) || #defined(revision) ) && player != None ) {
        PlayerTraveling = player.FlagBase.GetBool('PlayerTraveling');
        if(PlayerTraveling) {
            player.FlagBase.SetBool('PlayerTraveling', false);
        }
    }

    if( player != None ) {
        player.FrobTarget = item;
        item.SetOwner(None);// just in case the right click fails
        player.ParseRightClick();
    } else {
        item.GiveTo(p);
        item.SetBase(p);

        #ifdef vmd2
        if (VMDBufferPawn(p)!=None && ChargedPickup(item)!=None){
            //At least right now, this stuff only applies to things that are ChargedPickups
            //So we can cut down how much this runs at least a little bit
            VMDBufferPawn(p).PostSpecialStatCheck();
        }
        #endif
    }

    if(PlayerTraveling) {
        player.FlagBase.SetBool('PlayerTraveling', true);
    }

    if (!VMD225Throwable){
        GiveAmmoForWeapon(p, DeusExWeapon(item), add_ammo);
    }

    if( player != None )
        player.UpdateBeltText(item);

    return item;
}

static function ApplyDefaultAugmentiqueSkin(Inventory w, Pawn p)
{
#ifdef gmdxae
    local WeaponSkinManagerBase skinman;
    local DeusExWeapon dxw;

    dxw = DeusExWeapon(w); //See if it's a weapon
    if (dxw==None) return;

    skinman = class'WeaponSkinManagerBase'.static.GetManager(dxw);
    if (skinman==None) return;

    skinman.SetDefaultSkin(dxw,p);
#endif
}

static function int GiveVMD225ThrowableAmmo(Inventory w, Pawn p, int amount)
{
    local int i, v;
    local DeusExWeapon dxw;

#ifdef vmd2
    dxw = DeusExWeapon(w);
    if (dxw==None) return amount;
    if (dxw.VMDIsThrownWeapon()){
        v = class'DXRando'.static.GetVMDVersion();
        if (v>=225){
            if (amount==0) amount=dxw.PickupAmmoCount;
            //VMD 2.25 makes throwables track their ammo directly themselves in NumThrowables
            //Unfortunately, this property is new to 2.25, but shares a build with 2.0, so...
            i = int(w.GetPropertyText("NumThrowables"));
            //m = int(w.GetPropertyText("MaxThrowables"));
            i = amount; //Theoretically we want to check against the maximum, but...
            dxw.SetPropertyText("NumThrowables",string(i));
            amount = 0;
        }
    }
#endif
    return amount;
}

static function inventory GiveItem(Pawn p, class<Inventory> iclass, optional int amount)
{
    local inventory item;
    local ScriptedPawn sp;
    local vector spawnLoc;

    spawnLoc = p.Location;
    sp = ScriptedPawn(p);
    if (sp!=None && sp.bInWorld==False){
        //This helps for non-vanilla (at least GMDX) where
        //these spawns seem to fail for out-of-world clones
        spawnLoc = sp.WorldPosition;
    }

    item = p.Spawn(iclass, p,,spawnLoc);
    if( item == None ) return None;

    ApplyDefaultAugmentiqueSkin(item,p);
    amount = GiveVMD225ThrowableAmmo(item,p,amount);

    if(DeusExPickup(item)!=None && amount > 0) {
        DeusExPickup(item).NumCopies = amount;
        amount = 0;
    }
    return GiveExistingItem(p, item, amount);
}

static function ThrowItem(Inventory item, float VelocityMult)
{
    local Actor a;
    local vector loc, rot;
    local int i;

    a = item.Owner;
    if( Pawn(a) != None )
        Pawn(a).DeleteInventory(item);
    if( a != None ) {
        loc = a.Location;
        rot = vector(a.Rotation);
    } else {
        loc = item.Location;
        rot = vector(item.Rotation);
    }
    // retain PickupAmmoCount, vanilla DropFrom ditches the PickupAmmoCount because it assumes the player is doing this
    if(DeusExWeapon(item) != None)
        i = DeusExWeapon(item).PickupAmmoCount;
    item.DropFrom(loc + (VRand()*vect(32,32,16)) + vect(0,0,16) );
    if(DeusExWeapon(item) != None && DeusExWeapon(item).PickupAmmoCount < i)
        DeusExWeapon(item).PickupAmmoCount = i;

    // Nanokeys glow
    if(NanoKey(item) != None)
        GlowUp(item);

    // kinda copied from DeusExPlayer DropItem function
    item.Velocity = rot * 300 + vect(0,0,220) + VRand()*32;
    item.Velocity *= VelocityMult;
    item.SetCollision(true, false, false); // prevent this from blocking NPCs
}

static function bool WeaponIsModded(Inventory i)
{
    local #var(DeusExPrefix)Weapon w;

    w = #var(DeusExPrefix)Weapon(i);

    if (w==None) return false;

    //Is weapon modded?
    if (w.bHasScope!=w.Default.bHasScope){return true;} //Scope
    if (w.bHasLaser!=w.Default.bHasLaser){return true;} //Laser
    if (w.bHasSilencer!=w.Default.bHasSilencer){return true;} //Silencer
    if (w.ModBaseAccuracy!=w.Default.ModBaseAccuracy){return true;} //Accuracy
    if (w.ModReloadCount!=w.Default.ModReloadCount){return true;} //Clip
    if (w.ModAccurateRange!=w.Default.ModAccurateRange){return true;} //Range
    if (w.ModRecoilStrength!=w.Default.ModRecoilStrength){return true;} //Recoil
    if (w.ModReloadTime!=w.Default.ModReloadTime){return true;} //Reload
#ifdef gmdx
    if (w.ModShotTime!=w.Default.ModShotTime){return true;} //Rate of Fire
    if (w.ModDamage!=w.Default.ModDamage){return true;} //Damage
    if (w.bFullAuto!=w.Default.bFullAuto){return true;} //Full Auto
#endif

    return false;
}

function Inventory MoveNextItemTo(Inventory item, vector Location, name Tag, out Inventory movedItem)
{
    // code similar to Revision Mission05.uc
    local Inventory nextItem;
    local #var(PlayerPawn) player;
    local int i;
    l("MoveNextItemTo("$item@Location@Tag$")");
    // Find the next item we can process.
    while(item != None && (item.IsA('NanoKeyRing') || (!item.bDisplayableInv) || Ammo(item) != None || MemConUnit(item) != None))
        item = item.Inventory;

    if(item == None) {
        movedItem = None;
        return None;
    }

    nextItem = item.Inventory;
    player = #var(PlayerPawn)(item.owner);
    l("MoveNextItemTo found: " $ item $ "(" $ item.Location $ ") with owner: " $ item.owner $ ", nextItem: " $ nextItem);

    //== Y|y: Turn off any charged pickups we were using and remove the associated HUD.  Per Lork on the OTP forums
    if(player != None) {
        if (item.IsA('ChargedPickup'))
            ChargedPickup(item).ChargedPickupEnd(player);
    }

    for(i=0; i<100; i++) {
        if(item.SetLocation(Location)) {
            break;
        }
        Location.Z += 20;
    }
    item.DropFrom(Location);
    item.Tag = Tag;// so we can find the item again later
    item.bIsSecretGoal = true;// so they don't get deleted by DXRReduceItems
    l("MoveNextItemTo "$item$" drop from: ("$Location$"), now at ("$item.Location$"), attempts: "$i);

    // restore any ammo amounts for a weapon to default; Y|y: except for grenades
    if (item.IsA('Weapon') && (Weapon(item).AmmoType != None) && !item.IsA('WeaponLAM') && !item.IsA('WeaponGasGrenade') && !item.IsA('WeaponEMPGrenade') && !item.IsA('WeaponNanoVirusGrenade') && !item.IsA('WeaponShuriken'))
        Weapon(item).PickupAmmoCount = Weapon(item).Default.PickupAmmoCount;

    movedItem = item;
    return nextItem;
}

static function DataVaultImage GiveImage(DeusExPlayer p, class<DataVaultImage> imageClass)
{
    local DataVaultImage image;

    for(image=p.FirstImage; image!=None; image=image.nextImage) {
        if(image.class == imageClass) return None;
    }

    image = p.Spawn(imageClass);
    if(image != None) {
        image.ItemName = imageClass.default.imageDescription;
        image.ItemArticle = "-";
        image.BecomeItem();
        image.GotoState('Idle2');
        image.bHidden = true;
        p.AddImage(image);
    }
    return image;
}

static function #var(prefix)Nanokey GiveKey(Pawn p, name keyID, string desciption)
{
    local #var(prefix)Nanokey key;

    key = p.Spawn(class'#var(prefix)Nanokey', p);
    key.KeyID = keyID;
    key.Description = desciption;
    key.GiveTo(p);
    key.SetBase(p);

    return key;
}

function bool SkipActorBase(Actor a)
{
    if( a.Owner != None || a.bStatic || a.bHidden || a.bMovable==False || a.bIsSecretGoal || a.bDeleteMe )
        return true;
    return false;
}

function bool SkipActor(Actor a)
{
    local int i;
    if( SkipActorBase(a) ) {
        return true;
    }
    for(i=0; i < ArrayCount(_skipactor_types); i++) {
        if(_skipactor_types[i] == None) break;
        if( a.IsA(_skipactor_types[i].name) ) return true;
    }
    return false;
}

function bool SetActorLocation(Actor a, vector newloc, optional bool retainOrders)
{
    local ScriptedPawn p;
    local #var(DeusExPrefix)Decoration dec;
    local Effects gen,gens[5]; //I don't expect there to be 5, but to be careful
    local int numGens,i;

    dec = #var(DeusExPrefix)Decoration(a);
    if (dec!=None){
        //Look for any generators that might be associated with the decoration
        if(dec.flyGen!=None){
            gens[numGens++]=dec.flyGen;
        }
        foreach dec.BasedActors(class'Effects', gen){
            if (numGens>=ArrayCount(gens)){
                break;
            }
            gens[numGens++]=gen;
        }
    }

#ifdef injections
    if (#var(prefix)DataCube(a) != None) {
        #var(prefix)DataCube(a).GlowOff();
    }
#else
    if (DXRInformationDevices(a) != None) {
        DXRInformationDevices(a).GlowOff();
    }
#endif


    if( ! a.SetLocation(newloc) ) {
        if (a.Mesh == class'#var(prefix)DataCube'.default.Mesh) {
            GlowUp(a);
        }
        return false;
    }

    p = ScriptedPawn(a);
    if( p != None && p.Orders == 'Patrolling' && !retainOrders ) {
        p.SetOrders('Wandering');
        p.HomeTag = 'Start';
        p.HomeLoc = p.Location;
    }

    //Move any effects to the new location of the decoration
    if (dec!=None && numGens>0){
        for (i=0;i<numGens;i++){
            gens[i].SetLocation(dec.Location);

            //Don't base a fly generator onto the decoration since it
            //will make the object too heavy to pick up (and there's
            //already hack logic in DeusExDecoration to make it follow
            //the location of the decoration without being based)
            if (gens[i]!=dec.flyGen){
                gens[i].SetBase(dec);
            }
        }
    }

    if (a.Mesh == class'#var(prefix)DataCube'.default.Mesh) {
        GlowUp(a);
    }

    return true;
}

function SetPawnLocAsHome(#var(prefix)ScriptedPawn p)
{
    p.ClearHomeBase();
    p.HomeTag='Start';
    p.InitializeHomeBase();
}

function RemoveFears(ScriptedPawn p)
{
    if( p == None ) {
        err("RemoveFears "$p);
        return;
    }
    p.bFearHacking = false;
    p.bFearWeapon = false;
    p.bFearShot = false;
    p.bFearInjury = false;
    p.bFearIndirectInjury = false;
    p.bFearCarcass = false;
    p.bFearDistress = false;
    p.bFearAlarm = false;
    p.bFearProjectiles = false;
    p.ResetReactions();
}

function RemoveReactions(ScriptedPawn p)
{
    if( p == None ) {
        err("RemoveReactions "$p);
        return;
    }
    RemoveFears(p);
    p.bHateHacking = false;
    p.bHateWeapon = false;
    p.bHateShot = false;
    p.bHateInjury = false;
    p.bHateIndirectInjury = false;
    p.bHateCarcass = false;
    p.bHateDistress = false;
    p.bReactFutz = false;
    p.bReactPresence = false;
    p.bReactLoudNoise = false;
    p.bReactAlarm = false;
    p.bReactShot = false;
    p.bReactCarcass = false;
    p.bReactDistress = false;
    p.bReactProjectiles = false;
    p.ResetReactions();
}

function SetPawnHealth(ScriptedPawn p, int health)
{
    // we need to set defaults so that GenerateTotalHealth() works properly
    p.default.Health = health;
    p.default.HealthHead = health;
    p.default.HealthTorso = health;
    p.default.HealthLegLeft = health;
    p.default.HealthLegRight = health;
    p.default.HealthArmLeft = health;
    p.default.HealthArmRight = health;
    p.HealthHead = health;
    p.HealthTorso = health;
    p.HealthLegLeft = health;
    p.HealthLegRight = health;
    p.HealthArmLeft = health;
    p.HealthArmRight = health;
    p.GenerateTotalHealth();
}

static function HateEveryone(ScriptedPawn sp, optional name except)
{
    local ScriptedPawn other;
    sp.ChangeAlly('Player',-1,True);
    foreach sp.AllActors(class'ScriptedPawn',other) {
        if(IsCritter(other.class)) continue;
        if(other.Alliance != except && other.Alliance != sp.Alliance) {
            sp.ChangeAlly(other.Alliance,-1,True);
        }
    }
}

static function bool PawnIsInCombat(Pawn p)
{
    local #var(prefix)ScriptedPawn npc;
    local Pawn CurPawn;

    // check a 100 foot radius around me for combat
    // XXXDEUS_EX AMSD Slow Pawn Iterator
    //foreach RadiusActors(class'ScriptedPawn', npc, 1600)
    for (CurPawn = p.Level.PawnList; CurPawn != None; CurPawn = CurPawn.NextPawn)
    {
        npc = #var(prefix)ScriptedPawn(CurPawn);
        if ((npc != None) && (VSize(npc.Location - p.Location) < (1600 + npc.CollisionRadius)))
        {
            if ((npc.GetStateName() == 'Attacking') && (npc.Enemy == p))
            {
                return true;
            }
        }
    }

    return false;
}

function bool Swap(Actor a, Actor b, optional bool retainOrders, optional bool fixBased)
{
    local vector newloc, oldloc, aloc, bloc;
    local Vector HitLocation, HitNormal;
    local rotator newrot;
    local bool asuccess, bsuccess;
    local Actor abase, bbase, HitActor, basedActor;
    local bool AbCollideActors, AbBlockActors, AbBlockPlayers, AbOwned;
    local EPhysics aphysics, bphysics;

    if( a == b ) return true;

    l("swapping "$ActorToString(a)$" and "$ActorToString(b)$" distance == " $ VSize(a.Location - b.Location) );

    if (fixBased) {
        //give things physics again, before the base is swapped out
        foreach a.BasedActors(class'Actor',basedActor){
            if (basedActor.Region.Zone.bWaterZone) continue; //Just don't
            if (basedActor.bCollideActors==False) continue;
            if (basedActor.bBlockActors==False) continue;
            basedActor.SetPhysics(PHYS_Falling);
        }
        foreach b.BasedActors(class'Actor',basedActor){
            if (basedActor.Region.Zone.bWaterZone) continue; //Just don't
            if (basedActor.bCollideActors==False) continue;
            if (basedActor.bBlockActors==False) continue;
            basedActor.SetPhysics(PHYS_Falling);
        }
    }

    AbCollideActors = a.bCollideActors;
    AbBlockActors = a.bBlockActors;
    AbBlockPlayers = a.bBlockPlayers;
    a.SetCollision(false, false, false);

    oldloc = a.Location;
    newloc = b.Location;

    bloc = oldloc + (b.CollisionHeight - a.CollisionHeight) * vect(0,0,1);
    bsuccess = SetActorLocation(b, bloc, retainOrders );
    a.SetCollision(AbCollideActors, AbBlockActors, AbBlockPlayers);
    if( bsuccess == false ) {
        warning("bsuccess failed to move " $ ActorToString(b) $ " into location of " $ ActorToString(a) );
        return false;
    } else {
        //Move succeeded, but was kind of far from where it should be
        if (VSize(bloc - b.Location)>5){
            HitActor=Trace(HitLocation,HitNormal,b.Location,bloc,False);
            if (HitActor!=None){
                //There's a wall or something between the locations, this new location shouldn't have succeeded
                //Move it back to the original location and give up
                warning("Should have moved to "$bloc$" but ended up at "$b.Location$" instead (distance="$VSize(bloc - b.Location)$")");
                SetActorLocation(b, newloc, retainOrders);
                warning("bsuccess moved " $ ActorToString(b) $ " into location of " $ ActorToString(a) $ ", but was moved out of line of sight of intended location ("$HitActor$" in the way)");
                return False;
            }
        }
    }

    aloc = newloc + (a.CollisionHeight - b.CollisionHeight) * vect(0,0,1);
    asuccess = SetActorLocation(a, aloc, retainOrders);
    if( asuccess == false ) {
        warning("asuccess failed to move " $ ActorToString(a) $ " into location of " $ ActorToString(b) );
        SetActorLocation(b, newloc, retainOrders);
        return false;
    } else if (VSize(aloc - a.Location)>5) {
        //Move succeeded, but was kind of far from where it should be
        HitActor=Trace(HitLocation,HitNormal,a.Location,aloc,False);
        if (HitActor!=None){
            //There's a wall or something between the locations, this new location shouldn't have succeeded
            //Move it back to the original location and give up
            warning("Should have moved to "$aloc$" but ended up at "$a.Location$" instead (distance="$VSize(aloc - a.Location)$")");
            SetActorLocation(a, oldloc, retainOrders);
            SetActorLocation(b, newloc, retainOrders);
            warning("asuccess moved " $ ActorToString(a) $ " into location of " $ ActorToString(b) $ ", but was moved out of line of sight of intended location ("$HitActor$" in the way)");
            return False;
        }
    }

    newrot = b.Rotation;
    b.DesiredRotation = a.Rotation;
    b.SetRotation(a.Rotation);
    a.DesiredRotation=newrot;
    a.SetRotation(newrot);

    aphysics = a.Physics;
    bphysics = b.Physics;
    abase = a.Base;
    bbase = b.Base;

    a.SetPhysics(bphysics);
    if(abase != bbase) a.SetBase(bbase);
    b.SetPhysics(aphysics);
    if(abase != bbase) b.SetBase(abase);

    AbOwned = a.bOwned;
    a.bOwned = b.bOwned;
    b.bOwned = AbOwned;

    //Move all inventory objects back to the owner
    RebaseInventory(a);
    RebaseInventory(b);

    //Move the shadow of scripted pawns
    RebaseShadow(a);
    RebaseShadow(b);

    return true;
}

//Logic borrowed from the Shadow class itself
function RebaseShadow(Actor a)
{
    local Vector loc;
    local ScriptedPawn sp;

    sp = ScriptedPawn(a);

    if (sp==None) return;
    if (sp.bHasShadow==false) return;
    if (sp.Shadow==None) return;
    if (Shadow(sp.Shadow)==None) return;
    if (Shadow(sp.Shadow).bHasDecal==false) return;

    sp.Shadow.DetachDecal();

    //Put it in the same spot the regular spawn logic would put it
    loc = sp.Location-vect(0,0,1)*sp.CollisionHeight;

    sp.Shadow.SetLocation(loc);
    sp.Shadow.AttachDecal(32,vect(0.1,0.1,0));
}

function RebaseInventory(Actor a)
{
    local Inventory inv;

    if (Pawn(a)!=None){
        inv = Pawn(a).Inventory;
    } else if (#var(DeusExPrefix)Carcass(a)!=None){
        inv = #var(DeusExPrefix)Carcass(a).Inventory;
    } else {
        //Doesn't have inventory to rebase
        return;
    }

    //Move the inventory back to the location of the person who holds it,
    //and make it based on them, so it follows along
    for (inv=inv;inv!=None;inv = inv.Inventory){
        inv.SetLocation(a.Location);
        inv.SetBase(a);
    }
}

function SwapNames(out Name a, out Name b) {
    local Name t;
    t = a;
    a = b;
    b = t;
}

function SwapVector(out vector a, out vector b) {
    local vector t;
    t = a;
    a = b;
    b = t;
}

function SwapProperty(Actor a, Actor b, string propname) {
    local string t;
    t = a.GetPropertyText(propname);
    a.SetPropertyText(propname, b.GetPropertyText(propname));
    b.SetPropertyText(propname, t);
}

function ResetOrders(ScriptedPawn p) {
    p.OrderActor = None;
    p.NextState = '';
    p.NextLabel = '';

    if(p.Orders == 'Idle') {
        p.Orders = 'Standing';
        p.OrderTag = '';
    }
    p.SetOrders(p.Orders, p.OrderTag, false);
    p.FollowOrders();
}

function bool HasConversation(Actor a) {
    local ConListItem i;

    for(i=ConListItem(a.ConListItems); i!=None; i=i.next) {
        //warning(a$" HasConversation "$i.con.conName@i.con.bFirstPerson@i.con.bNonInteractive@i.con.bDataLinkCon@i.con.conOwnerName@i.con.bCanBeInterrupted@i.con.bCannotBeInterrupted);
        return true;
    }
    return false;
}

function bool HasBased(Actor a) {
    return a.StandingCount > 0;
}

function bool DestroyActor( Actor d )
{
    // If this item is in an inventory chain, unlink it.
    if( d.IsA('Inventory') && d.Owner != None )
    {
        if (Pawn(d.Owner)!=None) {
            Pawn(d.Owner).DeleteInventory( Inventory(d) );
        } else if (#var(DeusExPrefix)Carcass(d.Owner)!=None){
            #var(DeusExPrefix)Carcass(d.Owner).DeleteInventory( Inventory(d) );
        }
    }
    return d.Destroy();
}

//Move the actor away from the world before destroying it
//Useful for destroying things like water coolers or trash
//that spawn things when destroyed (puddles or debris)
function DestroyOutOfWorld(Actor a)
{
    a.SetCollision(false,false,false);
    a.bCollideWorld=false;
    a.SetLocation(a.Location+vect(0,0,20000));
    a.Destroy();
}

// only used by DXRMemes title screen? doesn't copy the tag or event or anything
function Actor ReplaceActor(Actor oldactor, string newclassstring)
{
    local Actor a;
    local class<Actor> newclass;
    local vector loc;
    local float scalefactor;
    local float largestDim;

    loc = oldactor.Location;
    oldactor.bHidden = true;
    newclass = class<Actor>(DynamicLoadObject(newclassstring, class'class'));
    if( newclass == None) {
        err("ReplaceActor(" $ newclassstring $ ") can't find class");
        oldactor.bHidden = false;
        return None;
    }
    if( newclass.default.bStatic ) warning("ReplaceActor: " $ newclassstring $ " defaults to bStatic, Spawn probably won't work");

    a = Spawn(newclass,,,loc);

    if( a == None ) {
        warning("ReplaceActor("$oldactor$", "$newclassstring$"), failed to spawn in location "$oldactor.Location);
        oldactor.bHidden = false;
        return None;
    }

    //Get the scaling to match
    if (a.CollisionRadius > a.CollisionHeight) {
        largestDim = a.CollisionRadius;
    } else {
        largestDim = a.CollisionHeight;
    }
    scalefactor = oldactor.CollisionHeight/largestDim;

    //DrawScale doesn't work right for Inventory objects
    a.DrawScale = scalefactor;
    if (a.IsA('Inventory')) {
        Inventory(a).PickupViewScale = scalefactor;
    }

    //Floating decorations don't rotate
    if (a.IsA('DeusExDecoration')) {
        DeusExDecoration(a).bFloating = False;
    }

    //Get it at the right height
    a.move(a.PrePivot);
    oldactor.Destroy();

    return a;
}

function Conversation GetConversation(Name conName)
{
    local Conversation c, fallback;
    local Name fallbackConName;

    fallbackConName='';
    if (dxr.flagbase.GetBool('LDDPJCIsFemale')) {
        fallbackConName=conName;
        conName = StringToName("FemJC"$string(conName));
    }
    foreach AllObjects(class'Conversation', c) {
        if( c.conName == conName ) return c;
        if( c.conName == fallbackConName ) fallback = c;
    }

    if (fallbackConName!='') return fallback;

    return None;
}

function MarkConvPlayed(string flagname, bool bFemale)
{
    flagname = flagname$"_Played";
    dxr.flagbase.SetBool(StringToName(flagname),true,,-1);
    if(bFemale) {
        flagname = "FemJC"$flagname;
        dxr.flagbase.SetBool(StringToName(flagname),true,,-1);
    }
}

static function RemoveConvEventByLabel(Conversation conv, string label)
{
    local ConEvent prev, ce;

    for(ce=conv.eventList; ce != None; ce=ce.nextEvent) {
        if(ce.label == label) {
            FixConversationDeleteEvent(ce, prev);
            break;
        }
        prev = ce;
    }
}

static function ConEvent FixConversationDeleteEvent(ConEvent del, ConEvent prev)
{
    local ConEvent next;
    if(del == del.Conversation.eventList) {
        del.Conversation.eventList = del.nextEvent;
    }
    if(prev != None) {
        prev.nextEvent = del.nextEvent;
    }
    next = del.nextEvent;
    if(next != None && next.label == "") {
        next.label = del.label;
    }
    del.Conversation = None;
    del.nextEvent = None;
    CriticalDelete(del);
    return next;
}

static function InitConEventType(ConEvent ce)
{
    if (ce==None) return;

    switch (ce.class){
        case class'ConEventAddCredits':     ce.eventType=ET_AddCredits; break;
        case class'ConEventAddGoal':        ce.eventType=ET_AddGoal; break;
        case class'ConEventAddNote':        ce.eventType=ET_AddNote; break;
        case class'ConEventAddSkillPoints': ce.eventType=ET_AddSkillPoints; break;
        case class'ConEventAnimation':      ce.eventType=ET_Animation; break;
        case class'ConEventCheckFlag':      ce.eventType=ET_CheckFlag; break;
        case class'ConEventCheckObject':    ce.eventType=ET_CheckObject; break;
        case class'ConEventCheckPersona':   ce.eventType=ET_CheckPersona; break;
        case class'ConEventChoice':         ce.eventType=ET_Choice; break;
        case class'ConEventComment':        ce.eventType=ET_Comment; break;
        case class'ConEventEnd':            ce.eventType=ET_End; break;
        case class'ConEventJump':           ce.eventType=ET_Jump; break;
        case class'ConEventMoveCamera':     ce.eventType=ET_MoveCamera; break;
        case class'ConEventRandomLabel':    ce.eventType=ET_Random; break;
        case class'ConEventSetFlag':        ce.eventType=ET_SetFlag; break;
        case class'ConEventSpeech':         ce.eventType=ET_Speech; break;
        case class'ConEventTrade':          ce.eventType=ET_Trade; break;
        case class'ConEventTransferObject': ce.eventType=ET_TransferObject; break;
        case class'ConEventTrigger':        ce.eventType=ET_Trigger; break;
    }
}

static function ConEvent NewConEvent(Conversation c, ConEvent prev, class<ConEvent> newclass)
{
    local ConEvent e;
    e = new(c) newclass;
    InitConEventType(e); //Make sure the eventType is populated
    AddConEvent(c, prev, e);
    return e;
}

static function ConEventSpeech NewConEventSpeech(Conversation c, ConEvent prev, string speech, optional int soundID)
{
    local ConEventSpeech e;

    e = ConEventSpeech(NewConEvent(c,prev,class'ConEventSpeech'));

    e.conSpeech = new(c) class'ConSpeech';
    e.conSpeech.speech = speech;
    e.conSpeech.soundID = soundID;

    return e;
}

static function ConEventSetFlag NewConEventSetFlag(Conversation c, ConEvent prev, name flagName, bool value, int expiry)
{
    local ConEventSetFlag e;

    e = ConEventSetFlag(NewConEvent(c,prev,class'ConEventSetFlag'));

    e.flagRef = new(c) class'ConFlagRef';
    e.flagRef.flagName=flagName;
    e.flagRef.value=value;
    e.flagRef.expiration=expiry;

    return e;
}

static function ConEventMoveCamera NewConEventMoveCamera(Conversation c, ConEvent prev, int camPos)
{
    local ConEventMoveCamera cam;

    cam = ConEventMoveCamera(NewConEvent(c,prev,class'ConEventMoveCamera'));

    cam.cameraType = CT_Predefined;
    switch (camPos){
        case 0:  cam.cameraPosition = CP_SideTight; break;
        case 1:  cam.cameraPosition = CP_SideMid; break;
        case 2:  cam.cameraPosition = CP_SideAbove; break;
        case 3:  cam.cameraPosition = CP_SideAbove45; break;
        case 4:  cam.cameraPosition = CP_ShoulderLeft; break;
        case 5:  cam.cameraPosition = CP_ShoulderRight; break;
        case 6:  cam.cameraPosition = CP_HeadShotTight; break;
        case 7:  cam.cameraPosition = CP_HeadShotMid; break;
        case 8:  cam.cameraPosition = CP_HeadShotLeft; break;
        case 9:  cam.cameraPosition = CP_HeadShotRight; break;
        case 10: cam.cameraPosition = CP_HeadShotSlightRight; break;
        case 11: cam.cameraPosition = CP_HeadShotSlightLeft; break;
        case 12: cam.cameraPosition = CP_StraightAboveLookingDown; break;
        case 13: cam.cameraPosition = CP_StraightBelowLookingUp; break;
        case 14: cam.cameraPosition = CP_BelowLookingUp; break;

        //Randomized in groups
        //For when you maybe want a bit of variation, but still want a somewhat consistent shot
        //Note that these use unseeded RNG, so will change on level load
        case 20: //Side shots
            switch(Rand(4)){
                case 0: cam.cameraPosition = CP_SideTight; break;
                case 1: cam.cameraPosition = CP_SideMid; break;
                case 2: cam.cameraPosition = CP_SideAbove; break;
                case 3: cam.cameraPosition = CP_SideAbove45; break;
            }
            break;
        case 21: //Shoulder shots
            switch(Rand(2)){
                case 0: cam.cameraPosition = CP_ShoulderLeft; break;
                case 1: cam.cameraPosition = CP_ShoulderRight; break;
            }
            break;
        case 22: //Head shots
            switch(Rand(6)){
                case 0: cam.cameraPosition = CP_HeadShotTight; break;
                case 1: cam.cameraPosition = CP_HeadShotMid; break;
                case 2: cam.cameraPosition = CP_HeadShotLeft; break;
                case 3: cam.cameraPosition = CP_HeadShotRight; break;
                case 4: cam.cameraPosition = CP_HeadShotSlightRight; break;
                case 5: cam.cameraPosition = CP_HeadShotSlightLeft; break;
            }
            break;
        case 23: //Bad ones, really don't
            switch(Rand(3)){
                case 0: cam.cameraPosition = CP_StraightAboveLookingDown; break;
                case 1: cam.cameraPosition = CP_StraightBelowLookingUp; break;
                case 2: cam.cameraPosition = CP_BelowLookingUp; break;
            }
            break;
    }
    cam.cameraTransition = TR_Jump;

    return cam;
}

static function ConEventTrigger NewConEventTrigger(Conversation c, ConEvent prev, name triggerTag)
{
    local ConEventTrigger e;

    e = ConEventTrigger(NewConEvent(c,prev,class'ConEventTrigger'));
    e.triggerTag = triggerTag;

    return e;
}

//AddFlagRef sucks, use this instead
//AddFlagRef will leak a ConFlag if flag already is in the refs
static function ConAddFlagRef(Conversation c, Name flagName, Bool value)
{
    local ConFlagRef newFlagRef;
    local ConFlagRef refChain;
    local ConFlagRef refMatch;

    //newFlagRef = CreateFlagRef( flagName, value ); //Don't do this unless we need to

    // Now search through our flag refs to see if we already have a
    // flag ref by this name

    refChain = c.flagRefList;
    refMatch = None;

    while( refChain != None )
    {
        if ( refChain.flagName == flagName )
        {
            refMatch = refChain;
            break;
        }
        refChain = refChain.nextFlagRef;
    }

    // If we found a match, then update the value.  Otherwise
    // insert this flag ref at the top of the food chain

    if ( refMatch != None )
    {
        refMatch.value = value;
    }
    else
    {
        newFlagRef = c.CreateFlagRef( flagName, value ); //Rando: OK, we need to
        newFlagRef.nextFlagRef = c.flagRefList;
        c.flagRefList = newFlagRef;
    }
}

function ConAddFlagRefByConName(name conName, Name flagName, Bool value, optional bool silent)
{
    local Conversation c;

    c = GetConversation(conName);

    if (c==None) {
        if (!silent) l("ConAddFlagRefByConName: Couldn't find con "$conName$" to add "$flagName$": "$value);
        return;
    }

    ConAddFlagRef(c,flagName,value);
}


function ConEventTrigger AddTransferRepairTrigger(Conversation c, ConEvent prev)
{
    local ConEventTrigger e;
    local RepairConObjTransferTrigger rt;
    local string tagName;

    tagName="ConEventTransferObjectRepair"$c.conName; //Append the bindname to the end

    e = NewConEventTrigger(c,prev,StringToName(tagName));

    //Make sure the Repair Triggers actually exist
    foreach AllActors(class'RepairConObjTransferTrigger',rt,e.triggerTag){break;}
    if (rt==None){
        rt=Spawn(class'RepairConObjTransferTrigger',,e.triggerTag);
        rt.conName = c.conName;
        rt.AddPackage("#var(package)"); //Add our package to the list of possibilities
    }

    return e;
}

static function AddConEvent(Conversation c, ConEvent prev, ConEvent e)
{
    e.conversation = c;
    if( prev != None ) {
        e.nextEvent = prev.nextEvent;
        prev.nextEvent = e;
    }
    else {
        e.nextEvent = c.eventList;
        c.eventList = e;
    }
}

static function DeleteConversationFlag(Conversation c, name Name, bool Value)
{
    local ConFlagRef f, prev;
    if( c == None ) return;
    for(f = c.flagRefList; f!=None; f=f.nextFlagRef) {
        if( f.flagName == Name && f.value == Value ) {
            if( prev == None )
                c.flagRefList = f.nextFlagRef;
            else
                prev.nextFlagRef = f.nextFlagRef;
            return;
        }
        prev = f;
    }
}

static function bool ConversationFlagExists(Conversation c, name Name, bool Value)
{
    local ConFlagRef f;
    if( c == None ) return false;
    for(f = c.flagRefList; f!=None; f=f.nextFlagRef) {
        if( f.flagName == Name && f.value == Value ) {
            return true;
        }
    }
    return false;
}

static function DeleteChoiceFlag(ConChoice c, name Name, bool Value)
{
    local ConFlagRef f, prev;
    if( c == None ) return;
    for(f = c.flagRef; f!=None; f=f.nextFlagRef) {
        if( f.flagName == Name && f.value == Value ) {
            if( prev == None )
                c.flagRef = f.nextFlagRef;
            else
                prev.nextFlagRef = f.nextFlagRef;
            return;
        }
        prev = f;
    }
}

static function ConEventSpeech GetSpeechEvent(ConEvent start, string speech) {
    while (start != None) {
        if (start.eventType == ET_Speech && InStr(ConEventSpeech(start).conSpeech.speech, speech) != -1) {
            return ConEventSpeech(start);
        }
        start = start.nextEvent;
    }
    return None;
}

static function ConEventAddGoal GetGoalConEventStatic(name goalName, Conversation con, optional int which, optional out ConEvent prevCe)
{
    local ConEvent ce;
    local ConEventAddGoal ceag;

    if (con == None || goalName == '' || which < 0) return None;

    for (ce = con.eventList; ce != None; ce = ce.nextEvent) {
        ceag = ConEventAddGoal(ce);
        if (ceag != None && ceag.goalName == goalName) {
            if (which == 0) // keep looping until we find the version of the goal we want
                return ceag;
            which--;
        }
        prevCe = ce;
    }

    return None;
}

function ConEventAddGoal GetGoalConEvent(name goalName, name convname, optional int which, optional out ConEvent prevCe)
{
    return GetGoalConEventStatic(goalName, GetConversation(convname), which, prevCe);
}

// Creates or updates a goal with text taken from a Conversation
function DeusExGoal GiveGoalFromCon(#var(PlayerPawn) player, name goaltag, name convname, optional int which, optional bool replaceText)
{
    local DeusExGoal goal;
    local ConEventAddGoal ceag;

    ceag = GetGoalConEvent(goaltag, convname, which);
    if (ceag == None)
        return None;
    goal = player.FindGoal(goaltag);

    if (goal == None)
        goal = player.AddGoal(goaltag, ceag.bPrimaryGoal);
    else if (replaceText == false)
        return goal;

    goal.SetText(ceag.goalText);

    return goal;
}

function bool RemoveGoalFromCon(name goalName, name convname, optional int which)
{
    local Conversation con;
    local ConEventAddGoal ceag;
    local ConEvent prevCe;

    con = GetConversation(convname);
    ceag = GetGoalConEvent(goalName, convname, which, prevCe);

    if (con.eventList == ceag) {
        con.eventList = ceag.nextEvent;
        return true;
    } else if (prevCe != None && prevCe.nextEvent != None) {
        prevCe.nextEvent = prevCe.nextEvent.nextEvent;
        return true;
    }

    return false;
}

function ConversationFrobOnly(Conversation c)
{
    info("ConversationFrobOnly "$c);
    if( c == None ) return;

    c.bInvokeBump = false;
    c.bInvokeSight = false;
    c.bInvokeRadius = false;
}

static function string GetActorName(Actor a)
{
    local #var(PlayerPawn) player;
    local #var(prefix)ScriptedPawn sp;

    if(a == None)
        return "";

    player = #var(PlayerPawn)(a);
    sp = #var(prefix)ScriptedPawn(a);

#ifdef hx
    if(player != None) {
        return Left(player.PlayerReplicationInfo.PlayerName,32); //Truncate the player name (see below)
    }
#else
    if(player != None) {
        return Left(player.TruePlayerName,32); //Truncate the player name to 32 characters, just in case (This is the limit on the New Game input box)
    }
#endif
    // bImportant ScriptedPawns don't get their names randomized
    else if(sp != None && (sp.bImportant || sp.bIsSecretGoal))
        return a.FamiliarName;
    // randomized names aren't really meaningful here so use their default name
    else if(a.default.FamiliarName != "")
        return a.default.FamiliarName;

    return string(a.class.name);
}

static function #var(DeusExPrefix)Decoration _AddSwitch(Actor a, vector loc, rotator rotate, name Event, optional string description)
{
    local #var(prefix)Switch2 s;
    s = #var(prefix)Switch2(_AddActor(a, class'#var(prefix)Switch2', loc, rotate));
    s.Buoyancy = 0; //This technically doesn't matter, since I guess ZoneChange has already run during the spawn process
    s.bFloating = False; //The button is attached to the wall, so it can't be floating!
    s.Event = Event;
    s.FamiliarName=description;
    s.UnfamiliarName=description;
    return s;
}

// DON'T PASS A VECTM OR ROTM TO THIS FUNCTION! PASS A PLAIN VECT AND ROT!
function #var(DeusExPrefix)Decoration AddSwitch(vector loc, rotator rotate, name Event, optional string description)
{
    loc = vectm(loc.X, loc.Y, loc.Z);
    rotate = rotm(rotate.pitch, rotate.yaw, rotate.roll, 16384);
    return _AddSwitch(Self, loc, rotate, Event, description);
}

static function Actor _AddActor(Actor a, class<Actor> c, vector loc, rotator rotate, optional Actor owner, optional Name tag)
{
    local Actor d;
    local bool oldCollideWorld;

    oldCollideWorld = c.default.bCollideWorld;
    c.default.bCollideWorld = false;
    d = a.Spawn(c, owner, tag, loc, rotate );
    if(d == None) {
        return None;
    }

    d.bCollideWorld = false;
    d.SetLocation(loc);
    d.SetRotation(rotate);
    d.bCollideWorld = oldCollideWorld;
    c.default.bCollideWorld = oldCollideWorld;
    return d;
}

//DO NOT ASSUME THIS LIST IS COMPLETE!
//THIS IS UPDATED AS WE ENCOUNTER ISSUES!
//IF SOMETHING ISN'T LISTED HERE AND ISN'T ROTATING CORRECTLY, GET IN THE EDITOR AND DOUBLE CHECK!
//YOU CAN ALSO CHECK THE LIST IN THE unreal-map-flipper REPOSITORY INSIDE MapLibs/actor.py AND LOOK AT THE classes_rot_offsets DICTIONARY!
static function int GetRotationOffset(class<Actor> c)
{
    if(ClassIsChildOf(c, class'Pawn'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)HackableDevices'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)Vehicles'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)ThrownProjectile'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)WHRedCandleabra'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)WeaponNanoSword'))
        return 10755;
    if(ClassIsChildOf(c, class'#var(prefix)ComputerSecurity'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)ComputerPublic'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)ATM'))
        return 16384;
    if(ClassIsChildOf(c, class'ProjectileGenerator'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)Button1'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)Switch1'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)Switch2'))
        return 16384;
    if(ClassIsChildOf(c, class'#var(prefix)VendingMachine'))
        return 16384;
    //ComputerPersonal is fine without this, so just leave it commented out
    //if(ClassIsChildOf(c, class'#var(prefix)ComputerPersonal'))
    //    return 32768;
    if(ClassIsChildOf(c, class'Brush')) {
        log("WARNING: GetRotationOffset for "$c$", Brushes/Movers have negative scaling so they don't need rotation adjustments!");
        return -1;
    }
    return 0;
}

// DON'T PASS A VECTM OR ROTM TO THIS FUNCTION! PASS A PLAIN VECT AND ROT!
function Actor AddActor(class<Actor> c, vector loc, optional rotator rotate, optional Actor owner, optional Name tag)
{
    local int offset;
    offset = GetRotationOffset(c);
    loc = vectm(loc.X, loc.Y, loc.Z);
    rotate = rotm(rotate.pitch, rotate.yaw, rotate.roll, offset);
    return _AddActor(Self, c, loc, rotate, owner, tag);
}

function Actor Spawnm(class<actor> SpawnClass, optional actor SpawnOwner, optional name SpawnTag, optional vector SpawnLocation, optional rotator SpawnRotation)
{
    local int offset;
    offset = GetRotationOffset(SpawnClass);
    SpawnLocation = vectm(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z);
    SpawnRotation = rotm(SpawnRotation.pitch, SpawnRotation.yaw, SpawnRotation.roll, offset);
    return Spawn(SpawnClass, SpawnOwner, SpawnTag, SpawnLocation, SpawnRotation);
}

//Replace a random placeholder with a newly spawned actor
function Actor ReplacePlaceholderWith(class<Actor> PlaceholderClass, class<Actor> SpawnClass, optional actor SpawnOwner, optional name SpawnTag, optional bool dont_force)
{
    local Actor placeholder,out;
    local vector SpawnLocation;
    local rotator SpawnRotation;
    local bool bOldCollideActors, bOldBlockActors, bOldBlockPlayers;

    placeholder = FindRandomPlaceholder(PlaceholderClass);
    if (placeholder!=None){
        SpawnLocation=placeholder.Location;
        SpawnRotation=placeholder.Rotation;
        l("Replacing "$placeholder$" with new "$SpawnClass);
        bOldCollideActors=placeholder.bCollideActors;
        bOldBlockActors=placeholder.bBlockActors;
        bOldBlockPlayers=placeholder.bBlockPlayers;
        placeholder.SetCollision(False,False,False);
    } else {
        SpawnLocation=GetRandomPositionFine();
        SpawnRotation=GetRandomYaw();
        l("Spawning new "$SpawnClass$" in random location "$SpawnLocation);
    }

    if (dont_force){
        out = Spawn(SpawnClass, SpawnOwner, SpawnTag, SpawnLocation, SpawnRotation);
    } else {
        out = _AddActor(Self, SpawnClass, SpawnLocation, SpawnRotation, SpawnOwner, SpawnTag);
    }

    if (placeholder!=None && out!=None){
        //Replacing a placeholder and the new item spawned successfully
        l("Replaced "$placeholder$" with "$out);
        placeholder.Destroy();
    } else if (placeholder!=None && out==None){
        //Replacing a placeholder but the new item didn't spawn
        l("Failed to spawn "$SpawnClass$" in place of "$placeholder);
        placeholder.SetCollision(bOldCollideActors,bOldBlockActors,bOldBlockPlayers);
    }

    return out;
}

function Actor FindRandomPlaceholder(class<Actor> PlaceholderClass)
{
    local Actor a;
    local Actor places[50];
    local int num;

    foreach AllActors(PlaceholderClass,a){
        if (num>=ArrayCount(places)) break; //Don't overfill the array
        if (a.bDeleteMe) continue; //Skip over placeholders that are being deleted
        places[num++]=a;
    }

    return places[rng(num)];
}

//Destroy an actor and leave a placeholder where it was
//If the actor is owned (meaning it's in an inventory), destroy it and don't create a placeholder
function Actor ReplaceWithPlaceholder(Actor a, class<Actor> PlaceholderClass)
{
    local vector SpawnLocation;
    local rotator SpawnRotation;
    local bool owned;

    SpawnLocation = a.Location;
    SpawnRotation = a.Rotation;
    owned = a.Owner!=None;
    a.Destroy();

    if (owned) return None; //Don't spawn placeholders for owned objects (they're probably in an inventory, though this is a pretty vague check)

    return _AddActor(Self, PlaceholderClass, SpawnLocation, SpawnRotation);
}

function CompressContainerContents(#var(prefix)Containers c)
{
    if (c.Content2==None){
        c.Content2=c.Content3;
        c.Content3=None;
    }
    if (c.Contents==None){
        c.Contents=c.Content2;
        c.Content2=c.Content3;
        c.Content3=None;
    }
}

function RemoveClassFromContainers(class<Actor> RemoveClass)
{
    local #var(prefix)Containers c;
    local bool found;

    foreach AllActors(class'#var(prefix)Containers',c){
        found = false;
        if (c.Contents==RemoveClass) {
            c.Contents=None;
            found=true;
        }
        if (c.Content2==RemoveClass) {
            c.Content2=None;
            found=true;
        }
        if (c.Content3==RemoveClass) {
            c.Content3=None;
            found=true;
        }

        if (found){
            CompressContainerContents(c);
        }
    }
}

function #var(prefix)Containers AddBox(class<#var(prefix)Containers> c, vector loc, optional rotator rotate)
{
    local #var(prefix)Containers box;
    box = #var(prefix)Containers(_AddActor(Self, c, loc, rotate));
    box.bInvincible = true;
    box.bIsSecretGoal = true;
    return box;
}

function #var(injectsprefix)InformationDevices SpawnDatacube(vector loc, rotator rot, optional bool dont_move, optional bool dont_add_note)
{
#ifdef injections
    local #var(prefix)DataCube dc;
    dc = Spawn(class'#var(prefix)DataCube',,, loc, rot);
#else
    local DXRInformationDevices dc;
    dc = Spawn(class'DXRInformationDevices',,, loc, rot);
#endif

    if(dc != None) {
        dc.bIsSecretGoal = dont_move;
        info("SpawnDatacube "$dc$" at ("$loc$"), ("$rot$")");
        if(dxr.flags.settings.infodevices > 0)
            GlowUp(dc);

        dc.bAddToVault = !dont_add_note; //Datacubes normally add notes by default, but the InformationDevices class has it set to False

        if (#defined(hx)){
            //Add all datacubes to the vault in HX
            dc.bAddToVault = True;
        }

    } else {
        warning("SpawnDatacube failed at "$loc);
    }
    return dc;
}


function #var(injectsprefix)InformationDevices SpawnDatacubePlaintext(vector loc, rotator rot, string text, string plaintextTag, optional bool dont_move, optional bool dont_add_note)
{
    local #var(injectsprefix)InformationDevices dc;

    dc = SpawnDatacube(loc,rot,dont_move,dont_add_note);

    if(dc != None) {
        dc.plaintext = text;
        dc.plaintextTag=plaintextTag;
    }
    return dc;
}

function #var(injectsprefix)InformationDevices SpawnDatacubeTextTag(vector loc, rotator rot, name texttag, optional bool dont_move, optional bool dont_add_note)
{
    local #var(injectsprefix)InformationDevices dc;

    dc = SpawnDatacube(loc,rot,dont_move,dont_add_note);

    if(dc != None) {
        SetInfoDeviceTextTag(dc,texttag);
    }
    return dc;
}

function #var(injectsprefix)InformationDevices SpawnDatacubeImage(vector loc, rotator rot, class<DataVaultImage> imageClass, optional bool dont_move, optional bool dont_add_note)
{
    local #var(injectsprefix)InformationDevices dc;

    dc = SpawnDatacube(loc,rot,dont_move,dont_add_note);

    if(dc != None) {
        dc.imageClass = imageClass;
    }
    return dc;
}

static function SetInfoDeviceTextTag(#var(prefix)InformationDevices id, name textTag, optional name femTextTag, optional string textPackage)
{
    if (textPackage == ""){
        textPackage="DeusExText";
    }

    id.textPackage=textPackage;
    id.textTag = textTag;

#ifdef vanilla || vmd || gmdxae
    if (textPackage=="DeusExText" && femTextTag=='' && textTag!=''){
        //Update the female text tag as well with the default option
        femTextTag = class'DXRInfo'.static.StringToName("FemJC"$string(textTag));
    }
    id.FemaleTextTag = femTextTag;
#endif
}

// used by DXRReplaceActors
function Actor SpawnReplacement(Actor a, class<Actor> newclass, optional bool dont_copy_appearance)
{
    local int i;
    local Actor newactor;
    local bool bCollideActors, bCollideWorld, bBlockActors, bBlockPlayers;
    local name tag, event;

    if(a.class == newclass)
        return None;

    bCollideActors = a.bCollideActors;
    bBlockActors = a.bBlockActors;
    bBlockPlayers = a.bBlockPlayers;
    bCollideWorld = a.bCollideWorld;
    a.SetCollision(false, false, false);
    tag = a.Tag;
    a.Tag = '';
    event = a.Event;
    a.Event = '';

    newactor = _AddActor(a, newclass, a.Location, a.Rotation, a.Owner, tag);
    if(newactor == None) {
        err("SpawnReplacement("$a$", "$newclass$") failed");
        a.SetCollision(bCollideActors, bBlockActors, bBlockPlayers);
        a.Tag = tag;
        a.Event = event;
        return None;
    }

    l("SpawnReplacement("$a$", "$newclass$") " $ newactor);

    newactor.RotationRate=a.RotationRate;
    newactor.SetPhysics(a.Physics);
    newactor.SetBase(a.Base);
    newactor.Event = event;
    newactor.bHidden = a.bHidden;

    if(!dont_copy_appearance) {
        newactor.SetCollisionSize(a.CollisionRadius, a.CollisionHeight);
        newactor.DrawScale = a.DrawScale;
        newactor.Mass = a.Mass;
        newactor.Buoyancy = a.Buoyancy;
        newactor.Texture = a.Texture;
        newactor.Skin = a.Skin;
        newactor.Mesh = a.Mesh;
        for(i=0; i<ArrayCount(a.Multiskins); i++) {
            newactor.Multiskins[i] = a.Multiskins[i];
        }
        newactor.LightType=a.LightType;
        newactor.LightEffect=a.LightEffect;
        newactor.LightBrightness=a.LightBrightness;
        newactor.LightHue=a.LightHue;
        newactor.LightRadius=a.LightRadius;
    }

    if(#defined(hx)){
        newactor.SetPropertyText("PrecessorName", a.GetPropertyText("PrecessorName"));
    }

    //SetBase resets the collision to... defaults?
    //Do this last for safety
    newactor.SetCollision(bCollideActors, bBlockActors, bBlockPlayers);
    newactor.bCollideWorld=bCollideWorld;

    return newactor;
}

static function #var(prefix)Containers SpawnItemInContainer(Actor a, class<Inventory> contents, vector loc, optional rotator rot, optional float scale, optional class<#var(prefix)Containers> forcedContainerType)
{
    local class<#var(prefix)Containers> contClass;
    local #var(prefix)Containers box;

    if (scale==0){
        scale=1.0;
    }

    if (forcedContainerType!=None){
        contClass = forcedContainerType;
    } else if (a.ClassIsChildOf(contents,class'Weapon') || a.ClassIsChildOf(contents,class'Ammo') || a.ClassIsChildOf(contents,class'#var(prefix)WeaponMod')){
        contClass=class'#var(prefix)CrateBreakableMedCombat';
    } else if (a.ClassIsChildOf(contents,class'#var(prefix)Medkit')) { //Medkit or any subclass
        contClass=class'#var(prefix)CrateBreakableMedMedical';
    } else {
        contClass=class'#var(prefix)CrateBreakableMedGeneral';
    }

    box = a.Spawn(contClass,,, loc, rot);

    if (box!=None){
        box.contents = contents;

        box.DrawScale = box.Default.DrawScale * scale;
        box.SetCollisionSize(box.Default.CollisionRadius * scale, box.Default.CollisionHeight * scale);
        box.Mass = box.Default.Mass * scale;
    }

    return box;
}

static function DestroyMover(#var(DeusExPrefix)Mover m)
{
    local DeusExDecal D;

    // force the mover to stop
    if (m.Leader != None)
        m.Leader.MakeGroupStop();

    // destroy all effects that are on us
    foreach m.BasedActors(class'DeusExDecal', D)
        D.Destroy();

    m.DropThings();

    //DEUS_EX AMSD Mover is dead, make it a dumb proxy so location updates
    m.RemoteRole = ROLE_DumbProxy;
    m.SetLocation(m.Location+vect(0,0,20000));		// move it out of the way
    m.SetCollision(False, False, False);			// and make it non-colliding
    m.bDestroyed = True;
}

static function SetActorScale(Actor a, float scale)
{
    local Vector newloc;

    scale *= a.DrawScale;
    newloc = a.Location + ( (a.CollisionHeight*scale - a.CollisionHeight*a.DrawScale) * vect(0,0,1) );
    a.SetCollisionSize(a.CollisionRadius / a.DrawScale * scale, a.CollisionHeight / a.DrawScale * scale);
    a.SetLocation(newloc);
    a.DrawScale = scale;
}

function RandomizeSize(Actor a)
{
    local Decoration carried;
    local DeusExPlayer p;
    local float scale;

    p = DeusExPlayer(a);
    if( p != None && p.carriedDecoration != None ) {
        carried = p.carriedDecoration;
        p.DropDecoration();
        carried.SetPhysics(PHYS_None);
    }

    scale = rngrange(1, 0.9, 1.1);
    SetActorScale(a, scale);
    a.Fatness += rng(10) + rng(10) - 10;

    if( carried != None ) {
        p.carriedDecoration = carried;
        p.PutCarriedDecorationInHand();
    }
}

function bool CheckFreeSpace(out vector loc, float radius, float height)
{
    local bool success;

    SetCollisionSize(radius, height);
    SetCollision(true, true, true);
    bCollideWhenPlacing = true;
    bCollideWorld = true;

    success = SetLocation(loc);

    SetCollision(false, false, false);
    bCollideWhenPlacing = false;
    bCollideWorld = false;

    if(!success || VSize(Location - loc) > 128) {
        l("CheckFreeSpace failed for " $ loc);
        return false;
    }
    loc = Location;
    return true;
}

function ZoneInfo GetZone(vector loc)
{
    SetLocation(loc);
    return Region.Zone;
}

function vector GetRandomPosition(optional vector target, optional float mindist, optional float maxdist, optional bool allowWater, optional bool allowPain, optional bool allowSky)
{
    local NavigationPoint temp[4096];
    local NavigationPoint p;
    local int num, slot;
    local float dist;

    if( maxdist <= mindist )
        maxdist = 9999999;

    foreach RadiusActors(class'NavigationPoint', p, maxdist, target) {
        if (p.bIsSecretGoal) continue;
        if(Teleporter(p)!=None) continue;
        if(MapExit(p)!=None) continue;
        if(InventorySpot(p)!=None) continue;
        if( (!allowSky) && p.Region.Zone.IsA('SkyZoneInfo') ) continue;
        if( (!allowWater) && p.Region.Zone.bWaterZone ) continue;
        if( (!allowPain) && (p.Region.Zone.bKillZone || p.Region.Zone.bPainZone ) ) continue;
        dist = VSize((p.Location-target) * vect(1,1,3));// multiply the weight of the Z axis so things are usually on the correct floor
        if( dist < mindist ) continue;
        if( dist > maxdist ) continue;
        temp[num++] = p;
    }
    if( num == 0 ) return target;
    slot = rng(num);
    return temp[slot].Location;
}

function vector JitterPosition(vector loc, optional bool skipTrace)
{
    local vector jittered;
    local Vector HitLocation, HitNormal;
    local Actor hit;

    jittered = GetRandomPositionNear(loc,160.0); //10 feet in any direction, this could be in a wall though

    if (skipTrace){
        //We don't want to do the trace for probably performance reasons
        return jittered;
    }

    //Trace between the original location and the location we hope to jitter to
    hit = Trace(HitLocation, HitNormal, jittered, loc);
    if (hit!=None){
        //There's something (presumably level geometry!) in the way, spawn where we hit it
        return HitLocation;
    }

    //Go as far as we wanted!
    return jittered;
}

function vector GetRandomPositionNear(vector loc, float range)
{
    loc.X += rngfn() * range;
    loc.Y += rngfn() * range;
    return loc;
}

function vector GetRandomPositionFine(optional vector target, optional float mindist, optional float maxdist, optional bool allowWater, optional bool allowPain, optional bool allowSky, optional bool skipJitterTrace)
{
    local vector loc;
    loc = GetRandomPosition(target, mindist, maxdist, allowWater, allowPain, allowSky);
    loc = JitterPosition(loc,skipJitterTrace);
    return loc;
}

function vector GetCloserPosition(vector target, vector current, optional float maxdist)
{
    local PathNode p;
    local float dist, farthest_dist, dist_move;
    local vector farthest;

    if( maxdist == 0.0 || VSize(target-current) < maxdist )
        maxdist = VSize(target-current);
    farthest = current;
    foreach AllActors(class'PathNode', p) {
        dist = VSize(target-p.Location);
        dist_move = VSize(p.Location-current);//make sure the distance that we're moving is shorter than the distance to the target (aka move forwards, not to the opposite side)
        if( dist > farthest_dist && dist < maxdist && dist > maxdist/2 && dist > dist_move ) {
            farthest_dist = dist;
            farthest = p.Location;
        }
    }
    return farthest;
}

//Returns the closer of 2 actors to a specified location.
//If both are equally far, return the first actor.
static function Actor GetCloserActor(vector loc, Actor a1, Actor a2)
{
    if (a1==None && a2==None) return None;
    if (a1==None) return a2;
    if (a2==None) return a1;

    if (VSize(a1.Location - loc) < VSize(a2.Location - loc)){
        return a2;
    }
    return a1;

}

function rotator GetRandomYaw(optional bool unseeded)
{
    local rotator r;

    r.Pitch=0;
    r.Roll=0;

    if (unseeded){
        r.Yaw = Rand(65536);
    } else {
        r.Yaw = rng(65536);
    }

    return r;
}

//This version just makes secret goal boxes for basically everything
function MassSetSecretGoalBoxAll(vector minLoc, vector maxLoc, bool IsSecret, optional bool OppositeOutside)
{
    MassSetSecretGoalBox(class'NavigationPoint', minLoc, maxLoc, IsSecret, OppositeOutside);
    MassSetSecretGoalBox(class'ScriptedPawn', minLoc, maxLoc, IsSecret, OppositeOutside);
    MassSetSecretGoalBox(class'Inventory', minLoc, maxLoc, IsSecret, OppositeOutside);
    MassSetSecretGoalBox(class'Decoration', minLoc, maxLoc, IsSecret, OppositeOutside);
}

function MassSetSecretGoalBox(class<Actor> classToFind, vector minLoc, vector maxLoc, bool IsSecret, optional bool OppositeOutside)
{
    local float spare;
    local Actor a;
    local bool outside;

    if (minLoc.X > maxLoc.X){
        spare = minLoc.X;
        minLoc.X = maxLoc.X;
        maxLoc.X = spare;
    }
    if (minLoc.Y > maxLoc.Y){
        spare = minLoc.Y;
        minLoc.Y = maxLoc.Y;
        maxLoc.Y = spare;
    }
    if (minLoc.Z > maxLoc.Z){
        spare = minLoc.Z;
        minLoc.Z = maxLoc.Z;
        maxLoc.Z = spare;
    }

    if (#bool(debug)){
        class'DebugBox'.static.CreateDB(self,minLoc,maxLoc,,'SecretGoalBox',String(classToFind),"Is Secret: "$IsSecret$"  Opposite Outside: "$ OppositeOutside);
    }

    foreach AllActors(classToFind,a){
        //Skip over items that belong to someone
        if (a.Owner!=None) continue;

        outside=False;
        if (a.Location.X < minLoc.X) outside=True;
        if (a.Location.Y < minLoc.Y) outside=True;
        if (a.Location.Z < minLoc.Z) outside=True;
        if (a.Location.X > maxLoc.X) outside=True;
        if (a.Location.Y > maxLoc.Y) outside=True;
        if (a.Location.Z > maxLoc.Z) outside=True;

        if (!outside){
            a.bIsSecretGoal = IsSecret;
        } else if (OppositeOutside) {
            a.bIsSecretGoal = !IsSecret;
        }
    }
}

function MassSetSecretGoalRadius(class<Actor> classToFind, vector loc, float radius, bool IsSecret)
{
    local Actor a;

    foreach RadiusActors(classToFind,a,radius,loc){
        a.bIsSecretGoal = IsSecret;
    }
}

function Actor findNearestToActor(class<Actor> nearestClass, Actor nearThis, optional float maxRange, optional bool allowOwned){
    local Actor thing,nearestThing;
    local float thisRange,nearestRange;

    if (maxRange==0.0){
        maxRange = 999999;
    }

    foreach nearThis.RadiusActors(nearestClass,thing,maxRange) {
        if (thing.Owner!=None && !allowOwned) continue;

        thisRange = VSize(nearThis.Location-thing.Location);

        if (nearestThing==None){
            nearestThing = thing;
            nearestRange = VSize(nearThis.Location-nearestThing.Location);
        } else {
            if (thisRange < nearestRange){
                nearestThing = thing;
                nearestRange = VSize(nearThis.Location-nearestThing.Location);
            }
        }
    }
    return nearestThing;
}

function RemoveComputerUser(#var(prefix)Computers comp, string userName)
{
    local int i, num;
    // we can't have empty slots in the middle
    for(i=0; i<ArrayCount(comp.userList); i++) {
        if(comp.userList[i].userName ~= userName) {
            comp.userList[i].userName = "";
            comp.userList[i].Password = "";
        }
        if(comp.userList[i].userName == "") continue;
        if(i != num) {
            comp.userList[num] = comp.userList[i];
            comp.userList[i].userName = "";
            comp.userList[i].Password = "";
        }
        num++;
    }
}

function AddComputerUserAt(#var(prefix)Computers comp, string userName, string Password, int slot)
{
    local int i;

    for(i=ArrayCount(comp.userList)-2; i>=slot; i--) {
        comp.userList[i+1] = comp.userList[i];
    }
    comp.userList[slot].userName = userName;
    comp.userList[slot].Password = Password;
}

function RemoveComputerSpecialOption(#var(prefix)Computers comp, Name TriggerEvent)
{
    local int i, num;
    // we can't have empty slots in the middle
    for(i=0; i<ArrayCount(comp.specialOptions); i++) {
        if(comp.specialOptions[i].TriggerEvent == TriggerEvent) {
            comp.specialOptions[i].TriggerEvent = '';
            comp.specialOptions[i].Text = "";
        }
        if(comp.specialOptions[i].Text == "") continue;
        if(i != num) {
            comp.specialOptions[num] = comp.specialOptions[i];
            comp.specialOptions[i].TriggerEvent = '';
            comp.specialOptions[i].Text = "";
        }
        num++;
    }
}

function AddDelayEvent(Name tag, Name event, float time)
{
    local Dispatcher d;
    d = Spawn(class'Dispatcher',, tag);
    d.OutEvents[0] = event;
    d.OutDelays[0] = time;
    d.SetCollision(false,false,false);
}

function AddDelay(Actor trigger, float time)
{
    local name tagname;
    tagname = StringToName( "dxr_delay_" $ trigger.Event );
    AddDelayEvent(tagname, trigger.Event, time);
    trigger.Event = tagname;
}

//I could have fuzzy logic and allow these Is___Normal functions to have overlap? or make them more strict where some normals don't classify as any of these?
function bool IsWallNormal(vector n)
{
    return n.Z > -0.5 && n.Z < 0.5;
}

function bool IsFloorNormal(vector n)
{
    return n.Z > 0.5;
}

function bool IsCeilingNormal(vector n)
{
    return n.Z < -0.5;
}

function bool NearestSurface(vector StartTrace, vector EndTrace, out LocationNormal ret)
{
    local Actor HitActor;
    local vector HitLocation, HitNormal;

    HitActor = Trace(HitLocation, HitNormal, EndTrace, StartTrace, false);
    if( StartTrace == HitLocation ) {
        return false;
    }
    if ( HitActor == Level ) {
        ret.loc = HitLocation;
        ret.norm = HitNormal;
        return true;
    }
    return false;
}

function float GetDistanceFromSurface(vector StartTrace, vector EndTrace)
{
    local LocationNormal locnorm;
    locnorm.loc = EndTrace;
    NearestSurface(StartTrace, EndTrace, locnorm);
    return VSize( StartTrace - locnorm.loc );
}

function bool NearestCeiling(out LocationNormal out, FMinMax distrange, optional float away_from_wall)
{
    local vector EndTrace;
    EndTrace = out.loc;
    EndTrace.Z += distrange.max;
    if( NearestSurface(out.loc + (vect(0,0,1)*distrange.min), EndTrace, out) == false ) {
        return false;
    }
    if( ! IsCeilingNormal(out.norm) ) {
        return false;
    }
    out.loc += out.norm * away_from_wall;
    return true;
}

function bool NearestFloor(out LocationNormal out, FMinMax distrange, optional float away_from_wall)
{
    local vector EndTrace;
    EndTrace = out.loc;
    EndTrace.Z -= distrange.max;
    if( NearestSurface(out.loc - (vect(0,0,1)*distrange.min), EndTrace, out) == false ) {
        return false;
    }
    if( ! IsFloorNormal(out.norm) ) {
        return false;
    }
    out.loc += out.norm * away_from_wall;
    return true;
}

function bool _FindWallAlongNormal(out LocationNormal out, vector against, FMinMax distrange)
{
    local LocationNormal t, ret;
    local vector end, along;
    local float closest_dist, dist;
    local int i;

    closest_dist = distrange.max;
    along = Normal(against cross vect(0, 0, 1));

    for(i=0; i<2; i++) {
        end = out.loc;
        along *= -1;//negative first and then positive
        end += along * closest_dist;
        t = out;
        t.loc += along * distrange.min;
        if( NearestSurface(t.loc, end, t) ) {
            if( IsWallNormal(t.norm) ) {
                ret = t;
                dist = VSize(t.loc - out.loc);
                closest_dist = dist;
            }
        }
    }

    if( closest_dist >= distrange.max ) {
        return false;
    }
    out = ret;
    return true;
}

function bool _NearestWall(out LocationNormal out, FMinMax distrange)
{
    local LocationNormal t, ret;
    local vector along;
    local float closest_dist, dist;
    local int i;

    closest_dist = distrange.max;
    along = vect(1,0,0);//first we do the X axis

    for(i=0; i<2; i++) {
        t = out;
        if( _FindWallAlongNormal(t, along, distrange) ) {
            dist = VSize(t.loc - out.loc);
            if( dist < closest_dist ) {
                ret = t;
                closest_dist = dist;
            }
        }
        along = vect(0,1,0);//next we do the Y axis
    }

    if( closest_dist >= distrange.max ) {
        return false;
    }
    out = ret;
    return true;
}

function bool NearestWall(out LocationNormal out, FMinMax distrange, optional float away_from_wall)
{
    if( _NearestWall(out, distrange) == false ) {
        return false;
    }
    out.loc += out.norm * away_from_wall;
    return true;
}

function bool NearestWallSearchZ(out LocationNormal out, FMinMax distrange, float z_range, vector target, optional float away_from_wall)
{
    local LocationNormal wall, ret;
    local float closest_dist, dist;
    local int i;
    local float len;

    closest_dist = distrange.max;
    len = 4.0;// 4 checks plus the center
    for(i=0; i<5; i++) {
        wall = out;
        wall.loc.Z += z_range * (Float(i) / len * 2.0 - 1.0);
        if( _NearestWall(wall, distrange) ) {
            dist = VSize(wall.loc - target);
            if( dist < closest_dist && dist >= distrange.min ) {
                closest_dist = dist;
                ret = wall;
            }
        }
    }

    if( closest_dist >= distrange.max ) {
        return false;
    }
    ret.loc += ret.norm * away_from_wall;
    out = ret;
    return true;
}

function bool NearestCornerSearchZ(out LocationNormal out, FMinMax distrange, vector against, float z_range, vector target, optional float away_from_wall)
{
    local LocationNormal wall, ret;
    local float closest_dist, dist;
    local int i;
    local float len;

    closest_dist = distrange.max;
    len = 4.0;// 4 checks plus the center
    for(i=0; i<5; i++) {
        wall = out;
        wall.loc.Z += z_range * (Float(i) / len * 2.0 - 1.0);
        if( _FindWallAlongNormal(wall, against, distrange) ) {
            dist = VSize(wall.loc - target);
            if( dist < closest_dist && dist >= distrange.min ) {
                closest_dist = dist;
                ret = wall;
            }
        }
    }

    if( closest_dist >= distrange.max ) {
        return false;
    }
    ret.loc += ret.norm * away_from_wall;
    out = ret;
    return true;
}

function Vector GetCenter(Actor test)
{
    local Vector MinVect, MaxVect;

    test.GetBoundingBox(MinVect, MaxVect);
    return (MinVect+MaxVect)/2;
}

const EXTENT_BUFFER=100;
function FindActorExtents(out vector min_ext, out vector max_ext, optional bool force_test)
{
    local Actor a;
    local Vector actLoc;
    local #var(prefix)ScriptedPawn sp;
    local #var(prefix)Vehicles v;

    if (DXRandoTests(Level.Game)!=None && force_test==False){
        //Don't do this in tests unless explicitly forced
        return;
    }

    foreach AllActors(class'Actor',a){
        if (a.Region.iLeaf==-1) continue; //Skip actors that aren't inside the BSP
        if (a.Region.Zone==None) continue; //Skip actors that aren't in a zone at all (doesn't the above cover that?  Apparently not.)
        if (a.Region.Zone.IsA('SkyZoneInfo')) continue; //Skip actors in sky boxes
        //if (Info(a)!=None) continue;

        actLoc = a.Location;
        if (#var(prefix)ScriptedPawn(a)!=None){
            sp = #var(prefix)ScriptedPawn(a);
            if (sp.bInWorld==False){
                actLoc = sp.WorldPosition;
            }
        } else if (#var(prefix)Vehicles(a)!=None){
            v = #var(prefix)Vehicles(a);
            #ifndef hx
            if (v.bInWorld==False){
                actLoc = v.WorldPosition;
            }
            #endif
        }

        //Expand the extents based on this actor
        if (actLoc.X > max_ext.X) max_ext.X = actLoc.X;
        if (actLoc.Y > max_ext.Y) max_ext.Y = actLoc.Y;
        if (actLoc.Z > max_ext.Z) max_ext.Z = actLoc.Z;

        if (actLoc.X < min_ext.X) min_ext.X = actLoc.X;
        if (actLoc.Y < min_ext.Y) min_ext.Y = actLoc.Y;
        if (actLoc.Z < min_ext.Z) min_ext.Z = actLoc.Z;
    }

    min_ext.X = min_ext.X - EXTENT_BUFFER;
    min_ext.Y = min_ext.Y - EXTENT_BUFFER;
    min_ext.Z = min_ext.Z - EXTENT_BUFFER;

    max_ext.X = max_ext.X + EXTENT_BUFFER;
    max_ext.Y = max_ext.Y + EXTENT_BUFFER;
    max_ext.Z = max_ext.Z + EXTENT_BUFFER;
}

function safe_rule FixSafeRule(safe_rule r, optional vector min_ext, optional vector max_ext)
{
    local float a, b;
    local bool use_extents;

    use_extents = (min_ext.X!=0 || min_ext.Y!=0 || min_ext.Z!=0 || max_ext.X!=0 || max_ext.Y!=0 || max_ext.Z!=0);

    r.min_pos *= coords_mult;
    r.max_pos *= coords_mult;

    a = FMin(r.min_pos.X, r.max_pos.X);
    b = FMax(r.min_pos.X, r.max_pos.X);
    r.min_pos.X = a;
    r.max_pos.X = b;

    a = FMin(r.min_pos.Y, r.max_pos.Y);
    b = FMax(r.min_pos.Y, r.max_pos.Y);
    r.min_pos.Y = a;
    r.max_pos.Y = b;

    a = FMin(r.min_pos.Z, r.max_pos.Z);
    b = FMax(r.min_pos.Z, r.max_pos.Z);
    r.min_pos.Z = a;
    r.max_pos.Z = b;

    if (use_extents){
        r.min_pos = ApplyVectorExtents(r.min_pos,min_ext,max_ext);
        r.max_pos = ApplyVectorExtents(r.max_pos,min_ext,max_ext);
    }

    return r;
}

function int GetSafeRule(safe_rule rules[16], coerce string item_name, string package_name, vector newpos)
{
    local int i;

    for(i=0; i<ArrayCount(rules); i++) {
        if( !(item_name ~= string(rules[i].item_name) )) continue;
        if( !(package_name ~= rules[i].package_name )) continue;
        if( AnyGreater( rules[i].min_pos, newpos ) ) continue;
        if( AnyGreater( newpos, rules[i].max_pos ) ) continue;
        return i;
    }
    return -1;
}

function bool _PositionIsSafeOctant(Vector oldloc, Vector TestPoint, Vector newloc)
{
    local Vector distsold, diststest, distsoldtest;
    //l("results += testbool( _PositionIsSafeOctant(vect("$oldloc$"), vect("$ TestPoint $"), vect("$newloc$")), truefalse, \"test\");");
    distsoldtest = AbsEach(oldloc - TestPoint);
    distsold = AbsEach(newloc - oldloc) - (distsoldtest*0.999);
    diststest = AbsEach(newloc - TestPoint);
    if ( AnyGreater( distsold, diststest ) ) return False;
    return True;
}

function bool PositionIsSafe(Vector oldloc, Actor test, Vector newloc)
{// https://github.com/Die4Ever/deus-ex-randomizer/wiki#smarter-key-randomization
    local Vector TestPoint;
    local float distold, disttest;

    TestPoint = GetCenter(test);

    distold = VSize(newloc - oldloc);
    disttest = VSize(newloc - TestPoint);

    return _PositionIsSafeOctant(oldloc, TestPoint, newloc);
}

function bool PositionIsSafeLenient(Vector oldloc, Actor test, Vector newloc)
{// https://github.com/Die4Ever/deus-ex-randomizer/wiki#smarter-key-randomization
    return _PositionIsSafeOctant(oldloc, GetCenter(test), newloc);
}

function RemoveMoverPrePivot(Mover m)
{
    local vector pivot;
    local bool AbCollideActors, AbBlockActors, AbBlockPlayers;

    AbCollideActors = m.bCollideActors;
    AbBlockActors = m.bBlockActors;
    AbBlockPlayers = m.bBlockPlayers;

    m.SetCollision(false,false,false);
    pivot = m.PrePivot >> m.Rotation;
    m.BasePos = m.BasePos - vectm(pivot.X,pivot.Y,pivot.Z);
    m.PrePivot=vect(0,0,0);
    m.SetLocation(m.BasePos);
    m.SetCollision(AbCollideActors, AbBlockActors, AbBlockPlayers);
}

function Vector GetMoverCenter(Mover m)
{
    return m.Location-(m.PrePivot >> m.Rotation);
}

static function Vector ApplyVectorExtents(vector in_vect, vector ext_min, vector ext_max)
{
    if (in_vect.X < ext_min.X) in_vect.X = ext_min.X;
    if (in_vect.Y < ext_min.Y) in_vect.Y = ext_min.Y;
    if (in_vect.Z < ext_min.Z) in_vect.Z = ext_min.Z;

    if (in_vect.X > ext_max.X) in_vect.X = ext_max.X;
    if (in_vect.Y > ext_max.Y) in_vect.Y = ext_max.Y;
    if (in_vect.Z > ext_max.Z) in_vect.Z = ext_max.Z;

    return in_vect;
}

static function Actor GlowUp(Actor a, optional byte hue, optional byte saturation)
{
    local DynamicLight dl;
    // if `a` is a datacube, spawn a new light instead
    // Weirdly generalized check here, since non-vanilla replaces with InformationDevices
    if (#var(prefix)InformationDevices(a) != None && a.Mesh == class'#var(prefix)DataCube'.default.Mesh) {
        foreach a.BasedActors(class'DynamicLight',dl){break;}
        if (dl==None){
            dl = a.Spawn(class'DynamicLight', a,, a.Location + vect(0, 0, 6.0));
            dl.SetBase(a);
        }
        a=dl;
        a.LightSaturation = 0;
    }

    a.LightType=LT_Steady;
    a.LightEffect=LE_None;
    a.LightBrightness=160;
    if(hue == 0) hue = class'MenuChoice_ColorVision'.static.GetDatacubeKeyHue();
    a.LightHue=hue;
    if(saturation !=0) a.LightSaturation=saturation;
    a.LightRadius=6;

    return a;
}

function DebugMarkKeyActor(Actor a, coerce string id)
{
    local ActorDisplayWindow actorDisplay;
    if( ! #bool(locdebug)) {
        err("Don't call DebugMarkKeyActor without locdebug mode! Add locdebug to the compiler_settings.default.json file");
        return;
    }

    if(DeusExDecoration(a) != None) {
        DeusExDecoration(a).ItemName = id @ DeusExDecoration(a).ItemName;
    } else if(Inventory(a) != None) {
        Inventory(a).ItemName = id @ Inventory(a).ItemName;
    } else if(DXRGoalMarker(a) != None) {
        a.BindName = id;
        a.bHidden = False;
    }
    GlowUp(a);
    debug("DebugMarkKeyActor "$a$ " ("$a.Location$") " $ id);

    actorDisplay = DeusExRootWindow(player().rootWindow).actorDisplay;
    actorDisplay.SetViewClass(a.class);
    actorDisplay.ShowLOS(false);
    actorDisplay.ShowPos(true);
    if(!#defined(injections))
        actorDisplay.ShowBindName(true);
}

function DebugMarkKeyPosition(vector pos, coerce string id)
{
    local Actor a;
    if( ! #bool(locdebug)) {
        err("Don't call DebugMarkKeyPosition without locdebug mode! Add locdebug to the compiler_settings.default.json file");
        return;
    }

    a = Spawn(class'DXRGoalMarker',,,pos);
    DebugMarkKeyActor(a, id);
}

static function bool IsNonlethal(coerce string damageType)
{
    return (damageType == "Stunned") || (damageType == "KnockedOut") || (damageType == "Poison") || (damageType == "PoisonEffect");
}

// returns true if the damage type can knock the pawn out
static function bool CanKnockUnconscious(ScriptedPawn sp, coerce string damageType)
{
    if (#defined(injections)) {
        if (#var(prefix)Robot(sp)!=None){
            //EMP "Knocks Out" robots
            return damageType=="EMP";
        }
        return sp.mass > 5.0 && IsNonlethal(damageType) && (Animal(sp) != None || IsHuman(sp.class));
    } else {
        return IsNonlethal(damageType) && IsHuman(sp.class);
    }
}

static function LogInventory(Actor actor)
{
    local Inventory item;

    log(actor.class @ actor @ actor.bindname $ " inventory:");
    for (item = actor.inventory; item != None; item = item.inventory) {
        log("  " $ item);
    }
}

static function bool ChangeInitialAlliance(ScriptedPawn pawn, Name allianceName, float allianceLevel, bool bPermanent) {
    local int i;

    for (i = 0; i < ArrayCount(pawn.InitialAlliances); i++) {
		if ((pawn.InitialAlliances[i].AllianceName == allianceName) || (pawn.InitialAlliances[i].AllianceName == ''))
			break;
    }
    if (i == ArrayCount(pawn.InitialAlliances))
        return false;

    pawn.InitialAlliances[i].AllianceName = allianceName;
    pawn.InitialAlliances[i].AllianceLevel = FClamp(allianceLevel, -1.0, 1.0);
    pawn.InitialAlliances[i].bPermanent = bPermanent;

    return true;
}

static function ClearDataVaultImages(#var(PlayerPawn) p)
{
    local DataVaultImage image;

    while (p.FirstImage!=None){
        image = p.FirstImage;
        p.FirstImage=image.nextImage;
        //Theoretically if we were being more discriminating with the image deletion,
        //we'd want to also fix the prevImage value, but since we're just trashing
        //everything, it's unnecessary
        image.Destroy();
    }

    class'DXRActorsBase'.static.RemoveItem(p, class'DataVaultImage');
}

static function MarkDataVaultImagesAsViewed(#var(PlayerPawn) p)
{
    local DataVaultImage image;

    for (image=p.FirstImage; image!=None; image=image.nextImage){
        image.bPlayerViewedImage = true;
    }
}

static function bool IsUsingOggMusic(#var(PlayerPawn) player)
{
#ifdef revision
    if (!class'DXRMapVariants'.static.IsRevisionMaps(player)) {
        //Vanilla Maps in Revision only support the original tracker music
        return False;
    }else if (class'RevJCDentonMale'.Default.bUseRevisionSoundtrack){
        //If it's Revision Maps and we're using the Revision soundtrack, use OGG options
        return True;
    }
    return False;
#elseif vmd2
    if (!class'DXRMapVariants'.static.IsRevisionMaps(player)) {
        //Vanilla Maps only support the original tracker music
        return False;
    }else if (class'VMDBufferPlayer'.Default.bUseRevisionSoundtrack){
        //If it's Revision Maps and we're using the Revision soundtrack, use OGG options
        return True;
    }
    return False;
#else
    return False;
#endif
}

// spawns a `what` in front of `who` but on the floor
// assumes the Z position of the class is halfway up and that the spawned location is above the floor
function Actor SpawnInFrontOnFloor(Actor who, class<Actor> what, float distance, optional Rotator spawnedRot)
{
    local Vector loc;
    local LocationNormal ln;
    local FMinMax mm;
    local Rotator forwardRot;
    local Vector HitLocation, HitNormal;
    local Actor hit;

    // pick a location for the spawned Actor in front of `who`
    forwardRot.Yaw = who.Rotation.Yaw;
    loc = vector(forwardRot) * distance;
    loc += who.Location;

    //trace forward so it doesn't try to place it in a wall
    hit = Trace(HitLocation, HitNormal, loc, who.Location, False);

    if (LevelInfo(hit)!=None){
        loc = HitLocation;
    }

    // move it down to the floor
    ln.loc = loc;
    mm.min = 0.1;
    mm.max = who.CollisionHeight * 2.0; // maybe worth increasing, for things in the air?
    if (NearestFloor(ln, mm)) {
        loc.z = ln.loc.Z + (what.default.CollisionHeight / 2.0);
    }

    l("Spawning "$what$" at "$loc$" (Dist: "$VSize(loc-who.Location)$")");

    //Maybe this could use _AddActor instead of a plain Spawn?
    return Spawn(what,,, loc, spawnedRot);
}

function CreateInterpolationPoints(Name PathTag, vector loc, optional rotator rotate)
{
    local InterpolationPoint p;
    local int i;

    foreach AllActors(class'InterpolationPoint', p, PathTag)
        return;// don't do anything if PathTag already exists

    for(i=0; i<10 ; i++) {
        p = Spawn(class'InterpolationPoint',, PathTag, loc, rotate );
        p.Position = i;
        p.RateModifier = 2;
        loc.Z += 20*i;

        if( i > 6 ) p.bEndOfPath = true;
    }

    foreach AllActors(class'InterpolationPoint', p, PathTag)
        p.BeginPlay();// find the Prev and Next

    info("CreateInterpolationPoints "$PathTag$" spawned points");
}

function CreateCameraInterpolationPoints(Name oldtag, Name newtag, vector offset)
{
    local InterpolationPoint p, pnew;
    local vector loc;
    local rotator rot;

    foreach AllActors(class'InterpolationPoint', p, newtag)
        return;// don't do anything if newtag already exists

    foreach AllActors(class'InterpolationPoint', p, oldtag) {
        loc = (10+p.Position) * 0.1 * offset;
        loc += p.Location;
        rot = Rotator(p.Location - loc);
        pnew = Spawn(class'InterpolationPoint',, newtag, loc, rot);
        pnew.bEndOfPath = p.bEndOfPath;
        pnew.bSkipNextPath = p.bSkipNextPath;
        pnew.Position = p.Position;
        pnew.RateModifier = p.RateModifier;
    }

    foreach AllActors(class'InterpolationPoint', pnew, newtag)
        pnew.BeginPlay();// find the Prev and Next

    info("CreateCameraInterpolationPoints "$oldtag@newtag$" spawned camera points");
}

//Start and end positions ARE included in the rate adjustment
function AdjustInterpolationPathRates(name pathTag, int startPos, int endPos, float mult)
{
    local InterpolationPoint p;

    foreach AllActors(class'InterpolationPoint', p, pathTag) {
        if (p.Position < startPos) continue;
        if (p.Position > endPos) continue;
        p.RateModifier = p.RateModifier * mult;
    }
}

function ReduceHelicopterDelay(name dispTag, optional int idx, optional float newDelay)
{
    local Dispatcher disp;

    if (!class'MenuChoice_BalanceMaps'.static.ModerateEnabled()) return;

    if (newDelay==0.0){
        //If there is no delay, you're gonna see JC T-Pose as
        //you start animating during the conversation exit.
        //Treat 0 as a default value, since it's not actually
        //a good value.
        newDelay=0.65;
    }

    foreach AllActors(class'Dispatcher',disp,dispTag){
        disp.OutDelays[idx]=newDelay;
    }
}

function AttachMoverTag(DeusExDecoration d)
{
    local Mover M;

    if (d.moverTag=='') return;

    //Copied from DeusExDecoration::BeginPlay
    foreach AllActors(class'Mover', M, d.moverTag)
    {
        d.SetBase(M);
        d.SetPhysics(PHYS_None);
        d.bInvincible = True;
        d.bCollideWorld = False;
    }
}


//This makes life easier and more consistent when starting infolinks from code.
//Don't use either of the functions below directly!
function bool DXRStartDataLinkTransmission( String DatalinkName )
{
#ifdef hx
    return HXGameInfo(Level.Game).StartDataLinkTransmission( DatalinkName );
#else
    return player().StartDataLinkTransmission( DatalinkName );
#endif
}

//GMDX makes Torso/Head max health increase with Medicine skill levels
static function int GetBodyPartMaxHealth(int HealthMax, #var(PlayerPawn) p, optional bool torso)
{
    local int spill;
    local Skill sk;

    //If it's not GMDX, we're just happy reporting back the maximum health as-is
    if (!#defined(gmdx)) return HealthMax;

#ifdef gmdxae
    if (torso){
        return HealthMax + p.GetTorsoHealthAdjustment();
    } else {
        return HealthMax + p.GetHeadHealthAdjustment();
    }

#endif

    //If it's GMDX, figure out how much health there is on top of the defaults
    if (p.SkillSystem==None) return HealthMax;

    sk = p.SkillSystem.GetSkillFromClass(Class'DeusEx.SkillMedicine');
    if (sk==None) return HealthMax;

    return (HealthMax + sk.CurrentLevel*10);

}

//#region Belt Slots
static function bool IsAssignableBeltPos(int pos)
{
    return pos >= 1 && pos <= 9;
}

function SwapBeltItems(int posA, int posB)
{
    local HUDObjectBelt belt;
    local Inventory itemA, itemB;

    if (!IsAssignableBeltPos(posA) || !IsAssignableBeltPos(posB)) return;

    belt = DeusExRootWindow(dxr.player.rootWindow).hud.belt;

    itemA = belt.GetObjectFromBelt(posA);
    itemB = belt.GetObjectFromBelt(posB);
    belt.ClearPosition(posA);
    belt.ClearPosition(posB);
    belt.AddObjectToBelt(itemA, posB, false);
    belt.AddObjectToBelt(itemB, posA, false);
}

function PercolateBeltItem(int posStart, int posEnd)
{
    while (posStart < posEnd) {
        SwapBeltItems(posStart, posStart + 1);
        posStart++;
    }
    while (posStart > posEnd) {
        SwapBeltItems(posStart, posStart - 1);
        posStart--;
    }
}
//#endregion

//Is the Location of a inside the collision cylinder of other?
//Note that this does mean there still can be some overlap, we're
//just making sure the center of the object is outside the collision radius
static function bool ActorOverlappingOther(Actor a, Actor other, optional float slopFactor, optional bool allowHidden)
{
    local vector vA,vOther;

    if (slopFactor==0){
        slopFactor = 1.0;
    }

    if (a==None || other==None) return false; //Can't overlap nothing
    if (a==other) return false; //Can't overlap yourself
    if (!allowHidden && (a.bHidden || other.bHidden)) return false;  //Hidden objects can't overlap

    if (a.Location.Z > (other.Location.Z + (other.CollisionHeight*slopFactor))) return false; //Above the other
    if (a.Location.Z < (other.Location.Z - (other.CollisionHeight*slopFactor))) return false; //Below the other

    //Compare on a flat plane for the radius
    vA     =     a.Location * vect(1,1,0);
    vOther = other.Location * vect(1,1,0);

    if (a.VSize(vA-vOther) > (other.CollisionRadius*slopFactor)) return false; //Further away than the collision radius

    return true;
}

//#region Unit Handling
//Unit Conversion functions
static function float GetRealDistance(float dist){
    if (class'MenuChoice_MeasureUnits'.static.IsImperial()){
        //1 foot is 16 units
        return dist/16.0;
    } else {
        //1 meter is 3.281 feet, so...
        return dist/52.496;
    }
}

static function string GetDistanceUnit()
{
    if (class'MenuChoice_MeasureUnits'.static.IsImperial()){
        return "ft";
    } else {
        return "m";
    }
}

static function string GetDistanceUnitLong()
{
    if (class'MenuChoice_MeasureUnits'.static.IsImperial()){
        return "feet";
    } else {
        return "meters";
    }
}

//Speed is in unreal units per second
static function float GetRealSpeed(float speed, bool longDistance){
    if (class'MenuChoice_MeasureUnits'.static.IsImperial()){
        //miles per hour
        return speed/23.472; //divide feet/second by 1.467 to get to miles per hour
    } else {
        if (longDistance){
            //kilometers per hour
            return GetRealDistance(speed) * 3.6;
        } else {
            //meters per second
            return GetRealDistance(speed); //Straight conversion of units to meters is enough
        }
    }
}


static function string GetSpeedUnit(bool longDistance)
{
    if (class'MenuChoice_MeasureUnits'.static.IsImperial()){
        return "mph";
    } else {
        if (longDistance){
            return "km/h";
        } else {
            return "m/s";
        }
    }
}

static function float GetRealMass(float mass){
    if (class'MenuChoice_MeasureUnits'.static.IsImperial()){
        //Mass is directly in pounds
        return mass;
    } else {
        //1 kg is 2.205 lb
        return mass/2.205;
    }
}

static function string GetMassUnit()
{
    if (class'MenuChoice_MeasureUnits'.static.IsImperial()){
        return "lb";
    } else {
        return "kg";
    }
}
//#endregion
