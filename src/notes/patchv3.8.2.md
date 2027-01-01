## Major Changes
  - (GMDX v9) Randomizer will now use its own executable, GMDXv9Randomizer.exe, instead of the normal GMDX launch shortcut.  Make sure to use the new executable instead of the old one (or start fresh with a new GMDX install!)
  - (Revision) Support for new "Echelon" maps in progress
    - Goal randomization in Mission 1 and 5
    - General fixups and new item/enemy placements in M01 Liberty Island

## Minor Changes

<details>
<summary>Click to expand Minor Changes</summary>

  - The camera will no longer get stuck in third person or fixed camera modes if a clothes rack is destroyed shortly after using it to change clothes.
  - Many NPC-only weapons can no longer be used underwater (such as machine guns or rockets).
  - Crowd Control effects will no longer swap Halloween stalkers.
  - Crowd Control effects that give all enemies a weapon will only give certain weapons to Halloween stalkers and will never give a weapon to a zombie.
  - It is no longer possible to interact with a computer randomized into the Radioactive Chamber of the Versalife Level 1 Labs (Mission 6) from outside the chamber.
  - The TV in Jock's Hong Kong apartment (Mission 6) will now work for the "Catch the News" bingo goal.
  - Switching ammo types in the inventory will no longer prevent you from equipping or dropping the selected weapon.
  - Switching ammo types in the inventory will no longer sometimes crash the game.
  - Fixed display of throwing knives default damage.
  - (Non-Vanilla) The minimum damage thresholds on doors and other movers will now be calculated independently instead of being based directly on the door strength.  This had previously been done because the damage thresholds were not visible in the door highlights.  The simplified damage threshold logic will continue to be used in HX, since the highlight window cannot be modified there.
  - (GMDXv9) New option to adjust odds of certain enemies receiving unlootable grenades ("GMDX Grenadiers").  This is a replacement for an existing GMDX feature (Grenadiers) which allowed some enemies to throw unlimited grenades that could not be looted from their bodies.  Unfortunately, that feature caused fairly frequent crashes, so this new option should prevent those crashes from occurring.  If the original (crashing) behaviour is still desired, the new setting can be set to -1.
  - (GMDX:AE) Now compatible with beta 27
  - (Vanilla) NPCs will no longer turn to an arbitrary direction to speak voice lines to themselves.
  - Randomization of the appearance odds for weapon mods will no longer create such extreme differences between common and uncommon weapon mods.
  - When trying to remove unreachable gas grenades in the Superfreighter Lower Decks (Mission 9), it will no longer be able to remove gas grenades from your inventory.
  - The accuracy crosshairs should now line up with the central crosshairs at all resolutions and scaling multipliers (hopefully).
  - (VMD2) Hitting the third switch for the Tong ending now actually opens the glass case protecting the final button.
  - (GMDX) The security bot on the Liberty Island docks now is permanently hostile to the NSF robots, instead of having no defined alliance.  This means it will no longer be possible for the robot to become hostile against the player if it sees an NSF robot attacking the player.
  - (GMDX) Items in the Mission 2 Free Clinic receptionist's room will no longer be shuffled, since the room is generally not accessible.
  - Rolling carts will no longer stop being able to roll if they are picked up shortly after being pushed.
  - Medbots and Repairbots will no longer randomly spawn inside the locked jail cells of UNATCO HQ.
  - Allies of the NSF in the 747 Hangar (Mission 3) will now be more completely cleaned up after mission is completed.
  - (VMD2.25) Throwable weapons are now properly given to the player at the start of the game with a correct amount of ammo.
  - (VMD2.25) Wearable items show up properly on enemies when given by the randomizer and after helmet randomization occurs.
  - (VMD2.25) Medbots now show the "Preview" button on the Augmentations screen to see the aug upgrade tree for installable augs.
  - (GMDX) Lasers in Smuggler's Lair (Missions 2, 4, 8) can no longer be triggered multiple times to close the bot door again.
  - (GMDXv9) It is no longer possible to walk through the locked grate on the storefront next to the flower shop in the Wan Chai Market (Mission 6).
  - Some crates and barrels in some maps will no longer sit on land but bob around as though they are floating in the water.  This was seen most often in Warehouse (Mission 2), but could also occur in the NYC sewers (Mission 2 and 8), or Vandenberg Command (Mission 12).
  - Randomizer-added switches that were placed in the water will no longer bob around as though they are floating in the water.
  - (Revision) Location of security camera showing Paul's location in the MJ12 Lab (Mission 5) when he's in the armory is now adjusted so it can actually see him.

</details>
