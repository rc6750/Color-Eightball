//=============================================================================
// TeleportDeathCredit.uc
// Credits the shooter for a death with no killer
// (a fall, flying into space, a kill area, slime or lava) soon after a Color
// Eightball teleport or Purple push.
//
// v1.09: it waits for the real death. When the victim dies with no killer
// while tagged, the mutator holds that death for one frame
// (PreventDeath) and this actor re-applies it with the shooter as killer.
// Before v1.09 the teleport credit guessed that a fall was fatal and killed
// the victim early, which could credit a fall they would have survived.
//
// The tag lasts until LandedGrace seconds after the victim is back on solid
// ground (time standing in slime or lava does not count as landed), and never
// longer than MaxTime (15 s: falls into space on DM-SpaceNoxx take 5-10 s; at
// 8 s, live 2026-12-03, ten push victims died just after the credit ended).
// A newer teleport, push or black hole pull replaces the shooter.
//
// v1.10: also used for a player's own teleport or black hole (Killer = the
// victim): never held or re-credited (HoldDeath refuses Killer == Victim), it
// only picks the victim's own line (RainbowKillMessageHelper.TagSelf). And a
// hit from another player in the air is credited the same way (NoteAirHit).
//=============================================================================
class TeleportDeathCredit extends Actor;

var Pawn  Victim;
var Pawn  Killer;
var name  CreditDamageType;
var int   CreditEffect;
var name  CreditSource;
var float TagTime;
var float MaxTime;
var float LandedTime;   // 0 while in the air or in a pain zone
var bool  bPending;     // the death is held; re-applied next tick
var float LandedGrace;

// Kept for older callers: a teleport credit.
function Init(Pawn V, Pawn K, float Duration, name DmgType)
{
	InitCredit(V, K, Duration, DmgType, 8, 'TeleportDeathCredit');
}

function InitCredit(Pawn V, Pawn K, float Duration, name DmgType, int Effect, name Source)
{
	if (bPending)
		return;

	Victim           = V;
	Killer           = K;
	CreditDamageType = DmgType;
	CreditEffect     = Effect;
	CreditSource     = Source;
	TagTime          = Level.TimeSeconds;
	MaxTime          = Duration;
	LandedTime       = 0;
	LandedGrace      = default.LandedGrace;  // v1.10: a mid-air hit shortens it (NoteAirHit)

	SetTimer(0.1, true);
}

// (Not "Expired": Actor already has an event by that name.)
function bool CreditOver()
{
	if (Level.TimeSeconds - TagTime > MaxTime)
		return true;

	if (LandedTime > 0 && Level.TimeSeconds - LandedTime > LandedGrace)
		return true;

	return false;
}

function Timer()
{
	if (bPending)
		return;

	if (Victim == None || Victim.bDeleteMe || Victim.Health <= 0 || CreditOver())
	{
		Destroy();
		return;
	}

	if (Victim.Physics == PHYS_Falling || (Victim.Region.Zone != None && Victim.Region.Zone.bPainZone))
		LandedTime = 0;
	else if (LandedTime == 0)
		LandedTime = Level.TimeSeconds;
}

// Asked by the mutator for a death about to happen. True = hold it.
function bool HoldDeath(Pawn Dying, Pawn DeathKiller, name DmgType)
{
	if (Dying != Victim)
		return false;

	if (bPending)
		return true;    // already held this frame (e.g. a second damage source)

	if (Killer == None || Killer == Victim || Killer.bDeleteMe)
		return false;

	// Only deaths with no killer are credited: a fall, a kill area or space,
	// slime or lava. A kill by anyone else's shot stands.
	// (The game names the victim as their own killer for kill areas and space:
	// live 2026-12-03, every "Unknown" death on DM-SpaceNoxx was Killer=self.)
	if (DeathKiller != None && DeathKiller != Victim)
		return false;

	// The victim's own Color Eightball shot stays a suicide (with its own line).
	if (DeathKiller == Victim && class'Rainbow.RainbowKillMessageHelper'.static.SelfEffect(Victim, DmgType) > 0)
		return false;

	// A typed "suicide" is the player's own choice; "dropped" is leaving the game.
	if (DmgType == 'Suicided' || DmgType == 'dropped')
		return false;

	if (CreditOver())
		return false;

	bPending = true;
	return true;
}

function Tick(float DeltaTime)
{
	if (!bPending)
		return;

	bPending = false;

	if (Victim != None && !Victim.bDeleteMe && Killer != None && !Killer.bDeleteMe
		&& !Level.Game.bGameEnded)
	{
		class'Rainbow.RainbowKillMessageHelper'.static.Send(Killer, Victim, CreditEffect, CreditSource);
		Victim.Died(Killer, CreditDamageType, Victim.Location);
	}

	Destroy();
}

defaultproperties
{
	LandedGrace=3.000000
	RemoteRole=ROLE_None
	bHidden=True
	bCollideActors=False
	bCollideWorld=False
}
