//=============================================================================
// GreenSplash.
// v1.09: the goo thrown by the disintegrate (green) shot. It is the stock bio
// splash (same look, same 'Corroded' damage and corroding bodies), plus the
// Color Eightball kill line: before this, a kill by the goo got only the
// normal kill message.
//=============================================================================
class GreenSplash extends BioSplash;

function Timer()
{
	local UT_GreenGelPuff f;
	local Pawn P;
	local float Radius;
	local Pawn HitPawn[32];
	local int HitHealth[32];
	local int HitCount;
	local int i;

	f = spawn(class'UT_GreenGelPuff',,,Location + SurfaceNormal*8);
	if (f != None)
	{
		f.numBlobs = numBio;
		if ( numBio > 0 )
			f.SurfaceNormal = SurfaceNormal;
	}
	PlaySound (MiscSound,,3.0*DrawScale);
	if ( (Mover(Base) != None) && Mover(Base).bDamageTriggered )
		Base.TakeDamage( Damage, instigator, Location, MomentumTransfer * Normal(Velocity), MyDamageType);

	Radius = FMin(250, DrawScale * 75);

	foreach RadiusActors(class'Pawn', P, Radius, Location)
		if (P != None && P != Instigator && P.Health > 0 && HitCount < 32)
		{
			HitPawn[HitCount] = P;
			HitHealth[HitCount] = P.Health;
			HitCount++;
		}

	// Marks deaths during this blast as Color Eightball kills, so the stock
	// kill line is hidden for the killer and victim (they get the line below).
	class'Rainbow.RainbowKillMessageHelper'.static.BeginSplash(Instigator);
	HurtRadius(damage * Drawscale, Radius, MyDamageType, MomentumTransfer * Drawscale, Location);
	class'Rainbow.RainbowKillMessageHelper'.static.EndSplash();

	for (i = 0; i < HitCount; i++)
		if (HitPawn[i] != None && HitHealth[i] > 0 && HitPawn[i].Health <= 0)
			class'Rainbow.RainbowKillMessageHelper'.static.Send(Instigator, HitPawn[i], 3, 'GreenSplash');

	Destroy();
}

defaultproperties
{
}
