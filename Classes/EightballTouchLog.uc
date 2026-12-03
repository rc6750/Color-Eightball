//=============================================================================
// EightballTouchLog.uc
// v1.09, logging only (bLogEightballKills): remembers who last moved a player
// with a black hole, a Purple push or a teleport, so a death with no killer
// (a fall, space, a kill area) can be logged with what touched them before.
// Used to find out whether black holes fling players to their deaths.
// It changes nothing in the game.
//=============================================================================
class EightballTouchLog extends Actor;

var Pawn  Victim;
var Pawn  BlackHoleBy;
var float BlackHoleTime;
var Pawn  PushBy;
var float PushTime;
var Pawn  TeleportBy;
var float TeleportTime;
var Pawn  HitBy;
var float HitTime;
var name  HitType;
var float HitMomentum;
var float LastTouch;

function Note(Pawn By, int Kind)
{
	LastTouch = Level.TimeSeconds;
	switch (Kind)
	{
		case 0: BlackHoleBy = By; BlackHoleTime = Level.TimeSeconds; break;
		case 1: PushBy = By;      PushTime = Level.TimeSeconds;      break;
		case 2: TeleportBy = By;  TeleportTime = Level.TimeSeconds;  break;
		case 3: HitBy = By;       HitTime = Level.TimeSeconds;       break;
	}
	SetTimer(1.0, true);
}

function Timer()
{
	// Forget after 20 seconds without a new touch.
	if (Victim == None || Victim.bDeleteMe || Level.TimeSeconds - LastTouch > 20.0)
		Destroy();
}

function string Ago(Pawn By, float When)
{
	local string Name;

	if (When <= 0)
		return "none";

	Name = "someone";
	if (By != None && By.PlayerReplicationInfo != None)
		Name = By.PlayerReplicationInfo.PlayerName;

	return Name $ "/" $ string(Level.TimeSeconds - When) $ "s";
}

function string Describe()
{
	return "blackhole=" $ Ago(BlackHoleBy, BlackHoleTime)
		$ " push=" $ Ago(PushBy, PushTime)
		$ " teleport=" $ Ago(TeleportBy, TeleportTime)
		$ " hit=" $ Ago(HitBy, HitTime)
		$ "/" $ string(HitType) $ "/mom=" $ string(int(HitMomentum));
}

defaultproperties
{
	RemoteRole=ROLE_None
	bHidden=True
	bCollideActors=False
	bCollideWorld=False
}
