//=============================================================================
// ColorRocketPack.
//=============================================================================
class ColorRocketPack extends TournamentAmmo;

// v1.10: UT's own rocket pack model in the launcher's colors, flashing through
// them like the launcher (Color_Eightball.bCycleColors).
var EightballColorCycle ColorCycle;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	if ( Level.NetMode != NM_DedicatedServer && class'Rainbow.Color_Eightball'.default.bCycleColors && ColorCycle == None )
	{
		ColorCycle = Spawn(class'Rainbow.EightballColorCycle', self);
		if ( ColorCycle != None )
			ColorCycle.SetSlots(1, 1);
	}
}


defaultproperties
{
     AmmoAmount=24
     MaxAmmo=48
     UsedInWeaponSlot(5)=1
     PickupMessage="You picked up a Color Eightball Rocket pack."
     PickupViewMesh=LodMesh'Botpack.RocketPackMesh'
     MaxDesireability=0.300000
     Physics=PHYS_Falling
     Mesh=LodMesh'Botpack.RocketPackMesh'
     MultiSkins(1)=Texture'Botpack.BoltHit.phit_a00'
     CollisionRadius=27.000000
     CollisionHeight=12.000000
     bCollideActors=True
}
