//=============================================================================
// RainbowLavaDamage
//=============================================================================
class RainbowLavaDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%o was melted by %k.";
}

defaultproperties
{
	Name="melted"
	AltName="melted"
}
