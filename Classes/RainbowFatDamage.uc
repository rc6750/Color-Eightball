//=============================================================================
// RainbowFatDamage
//=============================================================================
class RainbowFatDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%k inflated %o until they popped.";
}

defaultproperties
{
	Name="inflated"
	AltName="inflated"
}
