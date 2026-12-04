//=============================================================================
// GreyTeleEffect.
//=============================================================================
class GreyTeleEffect extends Effects;



#exec TEXTURE IMPORT NAME=Grey_01 FILE=Textures\Grey.pcx GROUP=Skins


simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	LoopAnim('Teleport', 2.0, 0.0);  // v1.10: UT's own teleport mesh (Botpack.Tele2) in our grey
}

defaultproperties
{
     bAlwaysRelevant=True
     RemoteRole=ROLE_SimulatedProxy
     bNetTemporary=True
     LifeSpan=1.000000
     DrawType=DT_Mesh
     Style=STY_Translucent
     Mesh=LodMesh'Botpack.Tele2'
     MultiSkins(1)=Texture'Rainbow.Skins.Grey_01'
     bUnlit=True
}
