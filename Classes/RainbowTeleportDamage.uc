//=============================================================================
// RainbowTeleportDamage
//=============================================================================
class RainbowTeleportDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%k teleported %o somewhere fatal.";
}

defaultproperties
{
	Name="teleported"
	AltName="teleported"
}
