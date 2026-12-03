//=============================================================================
// RainbowBlackHoleDamage
//=============================================================================
class RainbowBlackHoleDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%o was crushed by %k's black hole.";
}

defaultproperties
{
	Name="crushed"
	AltName="crushed"
}
