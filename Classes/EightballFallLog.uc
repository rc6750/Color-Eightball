//=============================================================================
// EightballFallLog.uc
// v1.10, logging only (bLogEightballKills): notes how every fall starts, so an
// unexplained death (a fall, space, a kill area) can say whether the player
// jumped, dodged, was knocked or stepped off an edge, what they were doing and
// how far they were from the map's paths. Server only; changes nothing in the
// game. One for the whole level, started by the mutator.
//=============================================================================
class EightballFallLog extends Actor;

var Pawn   Who[64];
var byte   WasFalling[64];  // 1 while falling (bool arrays are not allowed)
var float  StartTime[64];
var vector StartVel[64];
var name   StartState[64];
var name   StartTarget[64];
var float  StartGravity[64];
var name   StartPath[64];
var float  StartPathDist[64];

function int Slot(Pawn P, bool bCreate)
{
	local int i, Free;

	Free = -1;
	for (i = 0; i < 64; i++)
	{
		if (Who[i] == P)
			return i;
		if (Free < 0 && (Who[i] == None || Who[i].bDeleteMe))
			Free = i;
	}
	if (bCreate && Free >= 0)
	{
		Who[Free] = P;
		WasFalling[Free] = 0;
		StartTime[Free] = 0;
		return Free;
	}
	return -1;
}

function Tick(float DeltaTime)
{
	local Pawn P;
	local int i;
	local bool bNow;

	for (P = Level.PawnList; P != None; P = P.NextPawn)
	{
		if (P.PlayerReplicationInfo == None)
			continue;
		i = Slot(P, true);
		if (i < 0)
			continue;
		if (P.Health <= 0)
		{
			WasFalling[i] = 0;
			continue;
		}
		bNow = (P.Physics == PHYS_Falling);
		if (bNow && WasFalling[i] == 0)
			NoteStart(P, i);
		if (bNow)
			WasFalling[i] = 1;
		else
			WasFalling[i] = 0;
	}
}

function NoteStart(Pawn P, int i)
{
	local NavigationPoint N, Best;
	local float D, BestD;

	StartTime[i] = Level.TimeSeconds;
	StartVel[i] = P.Velocity;
	StartState[i] = P.GetStateName();
	StartTarget[i] = 'None';
	if (P.MoveTarget != None)
		StartTarget[i] = P.MoveTarget.Name;
	StartGravity[i] = P.Region.Zone.ZoneGravity.Z;

	BestD = 100000;
	for (N = Level.NavigationPointList; N != None; N = N.nextNavigationPoint)
	{
		D = VSize(N.Location - P.Location);
		if (D < BestD)
		{
			BestD = D;
			Best = N;
		}
	}
	StartPathDist[i] = BestD;
	StartPath[i] = 'None';
	if (Best != None)
		StartPath[i] = Best.Name;
}

// How the fall began, from the speed at its first moment: no speed at all means
// they were put there (a teleport); a jump goes up at
// about JumpZ, a dodge goes up a little (160) and sideways fast (1.5x ground
// speed), a knock is faster than either, stepping off an edge has no lift.
function string How(Pawn P, int i)
{
	local vector V;
	local float H;

	V = StartVel[i];
	H = VSize(V * vect(1,1,0));
	// Not moving at all as the fall began: put there (a teleport), not a step.
	if (VSize(V) < 5)
		return "placed";
	if (H > 2.0 * P.GroundSpeed || V.Z > 1.5 * P.JumpZ)
		return "knocked";
	if (V.Z > 0.8 * P.JumpZ && V.Z > 200)
		return "jumped";
	if (V.Z > 100 && H > 1.2 * P.GroundSpeed)
		return "dodged";
	if (V.Z < 50)
		return "stepped-off";
	return "unclear";
}

function string Describe(Pawn P)
{
	local int i;
	local string Which;

	i = Slot(P, false);
	if (i < 0 || StartTime[i] <= 0)
		return "fall=unknown";

	Which = "fall=";
	if (P.Physics != PHYS_Falling)
		Which = "lastfall=";

	return Which $ How(P, i)
		$ " fellfor=" $ string(Level.TimeSeconds - StartTime[i]) $ "s"
		$ " start(state=" $ string(StartState[i])
		$ " heading=" $ string(StartTarget[i])
		$ " h=" $ string(int(VSize(StartVel[i] * vect(1,1,0))))
		$ " vz=" $ string(int(StartVel[i].Z))
		$ " ground=" $ string(int(P.GroundSpeed))
		$ " jumpz=" $ string(int(P.JumpZ))
		$ " gravity=" $ string(int(StartGravity[i]))
		$ " nearestpath=" $ string(StartPath[i]) $ "/" $ string(int(StartPathDist[i])) $ ")";
}

defaultproperties
{
	RemoteRole=ROLE_None
	DrawType=DT_None
	bHidden=True
	bCollideActors=False
	bCollideWorld=False
}
