//=============================================================================
// RainbowFrozenDamage
//=============================================================================
class RainbowFrozenDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%k froze %o solid.";
}

defaultproperties
{
	Name="froze"
	AltName="froze"
}
