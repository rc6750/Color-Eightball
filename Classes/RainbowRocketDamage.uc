//=============================================================================
// RainbowRocketDamage
//=============================================================================
class RainbowRocketDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%o was blasted by %k's %w.";
}

defaultproperties
{
	Name="blasted"
	AltName="blasted"
}
