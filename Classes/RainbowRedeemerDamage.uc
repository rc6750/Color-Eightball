//=============================================================================
// RainbowRedeemerDamage
//=============================================================================
class RainbowRedeemerDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%o was nuked by %k's %w.";
}

defaultproperties
{
	Name="nuked"
	AltName="nuked"
}
