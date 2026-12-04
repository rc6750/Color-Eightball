//=============================================================================
// BlackHoleField.uc
// Pulls pawns inward and adds spin for a short duration, then collapses.
//=============================================================================
class BlackHoleField extends Actor;

var() float FieldRadius;
var() float PullStrength;
var() float SpinStrength;
var() float LifeTimeSeconds;

var() float FinalBlastDamage;
var() float FinalBlastRadius;
var() name  FinalDamageType;

var float StartTime;

replication
{
	reliable if (Role == ROLE_Authority)
		FieldRadius, LifeTimeSeconds;
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	// Do NOT start timers here; variables aren't set yet.
}

function InitField()
{
	if (Role != ROLE_Authority)
		return;

	StartTime = Level.TimeSeconds;
	// This actor is only the gameplay anchor.  Keep its fail-safe lifetime in
	// step with the configured field duration rather than the old 8-second
	// default, in case a destruction update is delayed for a client.
	LifeSpan = LifeTimeSeconds + 0.25;
	SetTimer(0.05, true); // start pull now that radius/time are valid
}

simulated function PostNetBeginPlay()
{
	local BlackHoleFX FX;

	Super.PostNetBeginPlay();

	// LifeTimeSeconds is replicated by the server before this callback.  The
	// client-side anchor gets the same short fail-safe timeout as the server.
	LifeSpan = LifeTimeSeconds + 0.25;

	// Clients: spawn visuals once we exist network-side
	if (Level.NetMode != NM_DedicatedServer)
	{
		FX = Spawn(class'Rainbow.BlackHoleFX', self);
		if (FX != None)
		{
			FX.Radius = FieldRadius;
			FX.LifeTimeSeconds = LifeTimeSeconds;
		}
	}
}

function Timer()
{
	local Pawn P;
	local vector Dir, Tangent, Accel;
	local float Dist, Alpha;
	local Projectile Pr;

	if (Role != ROLE_Authority)
		return;

	// collapse
	if ((Level.TimeSeconds - StartTime) >= LifeTimeSeconds)
	{
		Collapse();
		return;
	}

	foreach RadiusActors(class'Pawn', P, FieldRadius, Location)
	{
		if (P == None || P.Health <= 0 || P.bDeleteMe || P.IsA('Spectator'))  // never pull spectators (2026-11-05)
			continue;

		if (PlayerPawn(P) != None && FRand() < 0.50)  // don’t spam every tick
		{
    		PlayerPawn(P).ClientMessage("You are being sucked into a black hole!");
    		PlayerPawn(P).ReceiveLocalizedMessage(class'Rainbow.BlackHoled');
		}

		// Dir points from pawn -> center
		Dir = Location - P.Location;
		Dist = VSize(Dir);
		if (Dist < 1) continue;
		Dir = Dir / Dist;

		// 0..1, stronger near center
		Alpha = FClamp(1.0 - (Dist / FieldRadius), 0.0, 1.0);

		// Tangent around Z axis
		Tangent = Normal(vect(0,0,1) cross Dir);
		if (VSize(Tangent) < 0.1)
    		Tangent = Normal(vect(0,1,0) cross Dir);

		// Spiral: inward pull + strong sideways + slight vertical wobble
		Accel =
    		Dir     * (PullStrength * (0.35 + Alpha)) +
    		Tangent * (SpinStrength * (0.20 + 1.40*Alpha));

		// “Whip” boost when they’re mid-range (makes slingshot feel)
		Accel += Tangent * (SpinStrength * 0.8 * FClamp((Dist/FieldRadius), 0.0, 1.0));

		P.Velocity += Accel * 0.05;

		// v1.09, logging only: remember who pulled this player.
		class'Rainbow.RainbowKillMessageHelper'.static.NoteTouch(P, Instigator, 0);

		// v1.09: if the pull flings them to a death with no killer (space, a
		// fall, a kill area), the black hole's owner gets the kill. Your own
		// black hole stays a suicide. (Live 2026-12-03: 19 of 37 "Unknown"
		// deaths came 5-10 s after someone else's black hole let go.)
		if (Instigator != None && P != Instigator)
			class'Rainbow.RainbowKillMessageHelper'.static.TagCredit(P, Instigator, 15.0, 'RainbowFlungDamage', 10, 'BlackHoleField');
		// v1.10: your own black hole flinging you to your death gets its own line.
		else if (Instigator != None && P == Instigator)
			class'Rainbow.RainbowKillMessageHelper'.static.TagSelf(P, 10, 'BlackHoleField');

		// Force falling so they can get yanked off ledges
		if (P.Physics != PHYS_Falling && P.Physics != PHYS_Swimming)
			P.SetPhysics(PHYS_Falling);
	}

	foreach RadiusActors(class'Projectile', Pr, FieldRadius, Location)
	{
	    if (Pr == None || Pr.bDeleteMe)
	        continue;

	    // Don’t suck these (avoid recursion / visuals)
	    if (Pr.IsA('BlackHoleProj') || Pr.IsA('BlackHoleWisp'))
	        continue;

	    // Optional: ignore slow decorative stuff / or your own rainbow effects if needed
	    // if (Pr.IsA('SomeVisualProjClass')) continue;

	    Dir = Location - Pr.Location;
	    Dist = VSize(Dir);
	    if (Dist < 1)
	        continue;

	    Dir = Dir / Dist;

	    Alpha = FClamp(1.0 - (Dist / FieldRadius), 0.0, 1.0);

	    // Orbit tangent around Z axis
	    Tangent = Normal(vect(0,0,1) cross Dir);
	    if (VSize(Tangent) < 0.1)
	        Tangent = Normal(vect(0,1,0) cross Dir);

	    // Pull + spin (lighter than pawns so it feels fair)
	    Accel =
	        Dir     * (PullStrength * 0.20 * (0.35 + Alpha)) +
	        Tangent * (SpinStrength * 0.20 * (0.20 + 1.40*Alpha));

	    // Apply (scale by same timer interval you use, e.g. 0.05)
	    Pr.Velocity += Accel * 0.05;

	    // Clamp so rockets don’t go insane
	    if (VSize(Pr.Velocity) > Pr.MaxSpeed && Pr.MaxSpeed > 0)
	        Pr.Velocity = Normal(Pr.Velocity) * Pr.MaxSpeed;
	}
}

function Collapse()
{
	local Pawn P;
	local Pawn HitPawn[32];
	local int HitHealth[32];
	local int HitCount;
	local int i;

	if (Role != ROLE_Authority)
		return;

	foreach RadiusActors(class'Pawn', P, FinalBlastRadius, Location)
		if (P != None && P != Instigator && P.Health > 0 && HitCount < 32)
		{
			HitPawn[HitCount] = P;
			HitHealth[HitCount] = P.Health;
			HitCount++;
		}

	// Final pop
	HurtRadius(FinalBlastDamage, FinalBlastRadius, FinalDamageType, 0, Location);

	for (i = 0; i < HitCount; i++)
		if (HitPawn[i] != None && HitHealth[i] > 0 && HitPawn[i].Health <= 0)
			class'Rainbow.RainbowKillMessageHelper'.static.Send(Instigator, HitPawn[i], 7, 'BlackHoleField');

	// Quick visible cue (optional)
	Spawn(class'Rainbow.BlackHoleShockWave',,, Location);

	Destroy();
}

defaultproperties
{
	RemoteRole=ROLE_SimulatedProxy
	bAlwaysRelevant=True
	bNetTemporary=True

	// BlackHoleFX is the visible black hole.  This field stays hidden so its
	// fallback lifetime can never leave a second, projectile-like sprite behind.
	bHidden=True

	CollisionRadius=0
	CollisionHeight=0
	bCollideActors=False
	bCollideWorld=False

	LifeSpan=8.0
}
