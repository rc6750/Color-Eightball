//=============================================================================
// RainbowDisintegratedDamage
//=============================================================================
class RainbowDisintegratedDamage extends DamageType
	abstract;

static function string DeathMessage()
{
	return "%o was disintegrated by %k.";
}

defaultproperties
{
	Name="disintegrated"
	AltName="disintegrated"
}
