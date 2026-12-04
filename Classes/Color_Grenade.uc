//=============================================================================
// Color Grenade.
//=============================================================================
class Color_Grenade extends Projectile;




var bool bCanHitOwner, bHitWater;
var float Count, SmokeRate;
var int NumExtraGrenades;
// v1.10: the grenade takes the launcher's random colors too (EightballColorCycle).
var EightballColorCycle ColorCycle;

simulated function PostBeginPlay()
{
	local vector X,Y,Z;

	Super.PostBeginPlay();
	if ( Level.NetMode != NM_DedicatedServer )
		PlayAnim('WingIn');
	if ( Level.NetMode != NM_DedicatedServer && class'Rainbow.Color_Eightball'.default.bCycleColors && ColorCycle == None )
	{
		ColorCycle = Spawn(class'Rainbow.EightballColorCycle', self);
		if ( ColorCycle != None )
			ColorCycle.SetSlots(1, 1);
	}
	SetTimer(2.5+FRand()*0.5,false);                  //Grenade begins unarmed

	if ( Role == ROLE_Authority )
	{
		GetAxes(Instigator.ViewRotation,X,Y,Z);	
		Velocity = X * (Instigator.Velocity Dot X)*0.4 + Vector(Rotation) * (Speed +
			FRand() * 100);
		Velocity.z += 210;
		MaxSpeed = 1000;
		RandSpin(50000);	
		bCanHitOwner = False;
		if (Instigator.HeadRegion.Zone.bWaterZone)
		{
			bHitWater = True;
			Disable('Tick');
			Velocity=0.6*Velocity;			
		}
	}	
}

simulated function BeginPlay()
{
	if ( Level.bHighDetailMode && !Level.bDropDetail ) 
		SmokeRate = 0.03;
	else 
		SmokeRate = 0.15;
}

simulated function ZoneChange( Zoneinfo NewZone )
{
	local waterring w;
	
	if (!NewZone.bWaterZone || bHitWater) Return;

	bHitWater = True;
	w = Spawn(class'WaterRing',,,,rot(16384,0,0));
	w.DrawScale = 0.2;
	w.RemoteRole = ROLE_None;
	Velocity=0.6*Velocity;
}

simulated function Timer()
{
	Explosion(Location+Vect(0,0,1)*16);
}

simulated function Tick(float DeltaTime)
{
	local UT_BlackSmoke b;

	if ( bHitWater || Level.bDropDetail ) 
	{
		Disable('Tick');
		Return;
	}
	Count += DeltaTime;
	if ( (Count>Frand()*SmokeRate+SmokeRate+NumExtraGrenades*0.03) && (Level.NetMode!=NM_DedicatedServer) ) 
	{
		b = Spawn(class'UT_BlackSmoke');
		b.RemoteRole = ROLE_None;		
		Count=0;
	}
}

simulated function Landed( vector HitNormal )
{
	HitWall( HitNormal, None );
}

simulated function ProcessTouch( actor Other, vector HitLocation )
{
	if ( (Other!=instigator) || bCanHitOwner )
		Explosion(HitLocation);
}

simulated function HitWall( vector HitNormal, actor Wall )
{
	bCanHitOwner = True;
	Velocity = 0.75*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
	RandSpin(100000);
	speed = VSize(Velocity);
	if ( Level.NetMode != NM_DedicatedServer )
		PlaySound(ImpactSound, SLOT_Misc, 1.5 );
	if ( Velocity.Z > 400 )
		Velocity.Z = 0.5 * (400 + Velocity.Z);	
	else if ( speed < 20 ) 
	{
		bBounce = False;
		SetPhysics(PHYS_None);
	}
}

///////////////////////////////////////////////////////
function BlowUp(vector HitLocation)
{
	local Pawn P;
	local Pawn HitPawn[32];
	local int HitHealth[32];
	local int HitCount;
	local int i;

	foreach RadiusActors(class'Pawn', P, 200, HitLocation)
		if (P != None && P != Instigator && P.Health > 0 && HitCount < 32)
		{
			HitPawn[HitCount] = P;
			HitHealth[HitCount] = P.Health;
			HitCount++;
		}

	HurtRadius(damage, 200, 'RainbowRocketDamage', MomentumTransfer, HitLocation);

	for (i = 0; i < HitCount; i++)
		if (HitPawn[i] != None && HitHealth[i] > 0 && HitPawn[i].Health <= 0)
			class'Rainbow.RainbowKillMessageHelper'.static.Send(Instigator, HitPawn[i], 1, 'Color_Grenade');

	MakeNoise(1.0);
}

simulated function Explosion(vector HitLocation)
{
	local UT_SpriteBallExplosion s;

	BlowUp(HitLocation);
	if ( Level.NetMode != NM_DedicatedServer )
	{
		spawn(class'Botpack.BlastMark',,,,rot(16384,0,0));
  		s = spawn(class'UT_SpriteBallExplosion',,,HitLocation);
		s.RemoteRole = ROLE_None;
	}
 	Destroy();
}

defaultproperties
{
     speed=600.000000
     MaxSpeed=1000.000000
     Damage=80.000000
     MomentumTransfer=50000
     MyDamageType=RainbowRocketDamage
     ImpactSound=Sound'UnrealShare.Eightball.GrenadeFloor'
     ExplosionDecal=Class'Botpack.BlastMark'
     Physics=PHYS_Falling
     RemoteRole=ROLE_SimulatedProxy
     AnimSequence=WingIn
     Mesh=LodMesh'Botpack.UTGrenade'
     MultiSkins(1)=Texture'Botpack.FlakGlow.fglow_a00'
     DrawScale=0.020000
     AmbientGlow=64
     bUnlit=True
     bBounce=True
     bFixedRotationDir=True
     DesiredRotation=(Pitch=12000,Yaw=5666,Roll=2334)
}
