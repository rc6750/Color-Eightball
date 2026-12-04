Color Eightball is an Unreal Tournament (1999) mutator that replaces the regular rocket launcher with a rocket launcher that shoots randomly colored balls with different effects. Effects include: freeze, fat explosion, redeemer, regular missile, disintegrate, lava, teleport, shockwave, and black hole. Available as a regular mutator and as Arena.

There are 9 random effects that will spawn out of the Color Eightball launcher:

Blue Projectile - This projectile just does normal rocket damage.
Green Projectile - This projectile will disintegrate the victim and spawn goo.
Yellow Projectile - This projectile will cause the victim to increase in fatness until they explode.
White Projectile - This projectile will freeze the victim and leave an ice statue in place.
Red Projectile - This projectile is a redeemer from the game.
Purple Projectile - This projectile is a redeemer shockwave with no damage - pushes players around.
Lava Projectile - This projectile is a lava ball that spawns lava splash.
Teleport Projectile - This projectile will teleport you to a random location in the map.
Black Hole Projectile - This will launch and spawn a black hole for pure chaos.


There is a menu setting to flag redeemer on and off.

Since v1.09 a server admin can choose which projectiles the launcher fires, for everyone: from the settings menu (presets such as Lava Arena or Freeze Arena, or tick the ones you want and press Apply to Server or Finished), or with mutate commands: EightballStatus (anyone), EightballPreset<Name>, EightballPool<Name,Name,...>, EightballEnable<Name>, EightballDisable<Name>. The choice is saved on the server until changed; All Colors (or EightballPresetAll) turns everything back on.

Kill messages: the killer and the victim of a Color Eightball kill see a line naming the effect ("You froze ..."); everyone else keeps the normal kill feed. If a Purple shockwave, a black hole or a teleport sends someone to a death with no killer (a fall, space, a kill area, slime or lava), the shooter gets the kill. A Color Eightball shot that kills its own shooter shows them their own line ("You nuked yourself."). Server admins can log every kill line by setting bLogEightballKills=True in the server's ini (off by default).


Since v1.10 the launcher, its rocket packs and its grenades change to a random ball color every few seconds. Players who prefer one steady glow can set bCycleColors=False under [Rainbow.Color_Eightball] in their own UnrealTournament.ini. v1.10 also uses Unreal Tournament's own launcher, rocket pack, grenade and teleport models and the stock lava and shockwave textures instead of copies, so Rainbow.u is about half the size (a faster download when joining a server), fixes the left-handed launcher's ammo counter, and fixes players staying in third person after a teleport. Falls get credited too: hit someone in the air (or knock them off their feet) and they fall to their death, and the kill is yours; your own teleport or black hole sending you to your death now shows its own line.

Originally built by me (as Bog_Wraith) back in 2000, I released it GitHub in 2017. 

I have been enhancing and adding to it since. Follow along at

https://github.com/rc6750/Color-Eightball