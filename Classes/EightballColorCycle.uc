//=============================================================================
// EightballColorCycle.uc
// v1.10: makes its owner (the Color Eightball launcher, a rocket pack or an
// alt-fire grenade) change to a random ball color every 3.5 seconds, never the
// same color twice in a row. Runs only in the player's own game: it is never sent over the network
// (RemoteRole=ROLE_None) and a dedicated server never spawns it.
// Switched off per player with Color_Eightball.bCycleColors=False.
//=============================================================================
class EightballColorCycle extends Actor;

var Texture Colors[8];
var int NumColors;
var int Current;
var int FirstSlot, LastSlot;
var float Interval;
var float NextChange;

simulated function SetSlots(int First, int Last)
{
	FirstSlot = First;
	LastSlot = Last;
	Paint();
}

simulated function Paint()
{
	local int i, Pick;

	if ( Owner == None || NumColors < 2 )
		return;

	if ( Current < 0 )
		Pick = Rand(NumColors);
	else
	{
		Pick = Rand(NumColors - 1);
		if ( Pick >= Current )
			Pick++;
	}
	Current = Pick;

	for ( i = FirstSlot; i <= LastSlot; i++ )
		Owner.MultiSkins[i] = Colors[Current];

	NextChange = Level.TimeSeconds + Interval;
}

simulated function Tick(float DeltaTime)
{
	if ( Owner == None || Owner.bDeleteMe )
	{
		Destroy();
		return;
	}
	if ( Level.TimeSeconds >= NextChange )
		Paint();
}

defaultproperties
{
	Colors(0)=Texture'Rainbow.RedASMDAlt.RedASMDAlt_a00'
	Colors(1)=Texture'Rainbow.GoldASMDAlt.GoldASMDAlt_a00'
	Colors(2)=Texture'Rainbow.GrenASMDAlt.GrenASMDAlt_a00'
	Colors(3)=Texture'Rainbow.BlueASMDAlt.BlueASMDAlt_a00'
	Colors(4)=Texture'Rainbow.PurpleASMDAlt.PurpleASMDAlt_a00'
	Colors(5)=Texture'Rainbow.GreyASMDAlt.GreyASMDAlt_a00'
	Colors(6)=Texture'UnrealShare.s_Exp008'
	NumColors=7
	Current=-1
	Interval=3.500000
	RemoteRole=ROLE_None
	DrawType=DT_None
	bHidden=True
}
