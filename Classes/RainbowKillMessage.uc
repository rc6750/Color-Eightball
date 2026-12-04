//=============================================================================
// RainbowKillMessage
//=============================================================================
class RainbowKillMessage extends LocalMessagePlus;

static function float GetOffset(int Switch, float YL, float ClipY)
{
	return (Default.YPos / 768.0) * ClipY - 2 * YL;
}

static function string PlayerName(PlayerReplicationInfo PRI)
{
	if (PRI == None)
		return "someone";

	return PRI.PlayerName;
}

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	local string VictimName;
	local string KillerName;

	VictimName = PlayerName(RelatedPRI_1);
	KillerName = PlayerName(RelatedPRI_2);

	// v1.09: 200 + effect = your own Color Eightball shot killed you.
	if (Switch >= 200)
	{
		switch (Switch - 200)
		{
			case 1: return "You blasted yourself.";
			case 2: return "You nuked yourself.";
			case 3: return "You disintegrated yourself.";
			case 4: return "You froze yourself.";
			case 5: return "You inflated yourself until you popped.";
			case 6: return "You melted yourself.";
			case 7: return "You crushed yourself with your own black hole.";
			case 8: return "You teleported yourself somewhere fatal.";
			case 10: return "Your own black hole flung you to your death.";
		}
		return "";
	}

	if (Switch < 100)
	{
		switch (Switch)
		{
			case 1: return "You blasted " $ VictimName $ ".";
			case 2: return "You nuked " $ VictimName $ ".";
			case 3: return "You disintegrated " $ VictimName $ ".";
			case 4: return "You froze " $ VictimName $ ".";
			case 5: return "You inflated " $ VictimName $ " until they popped.";
			case 6: return "You melted " $ VictimName $ ".";
			case 7: return "You crushed " $ VictimName $ " with a black hole.";
			case 8: return "You teleported " $ VictimName $ " somewhere fatal.";
			case 9: return "You knocked " $ VictimName $ " to their death.";
			case 10: return "Your black hole flung " $ VictimName $ " to their death.";
		}
	}
	else
	{
		switch (Switch - 100)
		{
			case 1: return "You were blasted by " $ KillerName $ ".";
			case 2: return "You were nuked by " $ KillerName $ ".";
			case 3: return "You were disintegrated by " $ KillerName $ ".";
			case 4: return "You were frozen by " $ KillerName $ ".";
			case 5: return "You were inflated by " $ KillerName $ " until you popped.";
			case 6: return "You were melted by " $ KillerName $ ".";
			case 7: return "You were crushed by " $ KillerName $ "'s black hole.";
			case 8: return "You were teleported somewhere fatal by " $ KillerName $ ".";
			case 9: return "You were knocked to your death by " $ KillerName $ ".";
			case 10: return "You were flung to your death by " $ KillerName $ "'s black hole.";
		}
	}

	return "";
}

defaultproperties
{
	FontSize=2
	bIsSpecial=True
	bIsUnique=False
	bFadeMessage=True
	DrawColor=(R=0,G=128,B=255)
	YPos=360.000000
	bCenter=True
}
