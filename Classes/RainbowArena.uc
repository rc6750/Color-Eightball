//=============================================================================
// Color Eightball Launcher Arena.
// replaces all weapons and ammo with Rainbow Launchers and ammo
// well...except for the translocator because i like it.
//=============================================================================

class RainbowArena expands Arena;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	class'Rainbow.Color_Eightball'.static.ResetGlobalTestProjectileMode();

	if (Level.Game != None)
	{
		Level.Game.RegisterMessageMutator(Self);
		// v1.09, logging only: see who hit whom (EightballTouchLog).
		Level.Game.RegisterDamageMutator(Self);
	}
	// v1.10, logging only: how falls begin (EightballFallLog).
	class'Rainbow.RainbowKillMessageHelper'.static.StartFallLog(Self);
}

function MutatorTakeDamage(out int ActualDamage, Pawn Victim, Pawn InstigatedBy, out Vector HitLocation,
	out Vector Momentum, name DamageType)
{
	class'Rainbow.RainbowKillMessageHelper'.static.NoteHit(Victim, InstigatedBy, DamageType, Momentum);
	// v1.10: a hit in the air (or one that knocks you up) is credited for a fatal fall.
	class'Rainbow.RainbowKillMessageHelper'.static.NoteAirHit(Victim, InstigatedBy, Momentum);

	if (NextDamageMutator != None)
		NextDamageMutator.MutatorTakeDamage(ActualDamage, Victim, InstigatedBy, HitLocation, Momentum, DamageType);
}

function SetGlobalRainbowTestMode(PlayerPawn Sender, int RequestedMode, string ModeName, string ShortcutName)
{
	if (Sender == None)
		return;

	if (class'Rainbow.Color_Eightball'.static.ToggleGlobalTestProjectileMode(RequestedMode) == 0)
		Sender.ClientMessage("Color Eightball test: random rockets restored for everyone.");
	else
		Sender.ClientMessage("Color Eightball test: everyone fires " $ ModeName $ " only. Press " $ ShortcutName $ " again for random.");
}

function bool HandleRainbowPoolMutate(string MutateString, PlayerPawn Sender)
{
	// v1.09: one shared handler (Color_Eightball.HandlePoolMutate) for both mutators.
	return class'Rainbow.Color_Eightball'.static.HandlePoolMutate(MutateString, Sender, Level.NetMode == NM_Standalone);
}

function Mutate(string MutateString, PlayerPawn Sender)
{
	local string Cmd;

	if (HandleRainbowPoolMutate(MutateString, Sender))
		return;

	// v1.09: test hotkeys are "mutate EightballBlue" etc.; old "Rainbow..." binds still work.
	Cmd = class'Rainbow.Color_Eightball'.static.CommandName(MutateString);

	if (Cmd ~= "EightballBlue")
	{
		SetGlobalRainbowTestMode(Sender, 1, "blue", "Home");
		return;
	}

	if (Cmd ~= "EightballGreen")
	{
		SetGlobalRainbowTestMode(Sender, 2, "green", "Insert");
		return;
	}

	if (Cmd ~= "EightballGold")
	{
		SetGlobalRainbowTestMode(Sender, 3, "gold", "Page Up");
		return;
	}

	if (Cmd ~= "EightballGrey")
	{
		SetGlobalRainbowTestMode(Sender, 4, "grey", "Scroll Lock");
		return;
	}

	if (Cmd ~= "EightballPurple")
	{
		SetGlobalRainbowTestMode(Sender, 5, "purple", "Comma");
		return;
	}

	if (Cmd ~= "EightballTeleport")
	{
		SetGlobalRainbowTestMode(Sender, 7, "teleport", "F7");
		return;
	}

	if (Cmd ~= "EightballLava")
	{
		SetGlobalRainbowTestMode(Sender, 6, "lava", "F8");
		return;
	}

	if (Cmd ~= "EightballBlackHole")
	{
		SetGlobalRainbowTestMode(Sender, 8, "black hole", "Period");
		return;
	}

	if (Cmd ~= "EightballRedeemer")
	{
		SetGlobalRainbowTestMode(Sender, 9, "Redeemer", "E");
		return;
	}

	if (NextMutator != None)
		NextMutator.Mutate(MutateString, Sender);
}

// v1.09: Color Eightball sends its own kill line to the killer and the victim
// (RainbowKillMessageHelper). The stock line is hidden only for those two, and
// only for a real Color Eightball kill; everyone else keeps the normal kill feed.
// v1.09: also holds a death caused by a teleport or Purple push for one frame,
// so it can be credited to the shooter (TeleportDeathCredit).
function bool PreventDeath(Pawn Killed, Pawn Killer, name damageType, vector HitLocation)
{
	if (class'Rainbow.RainbowKillMessageHelper'.static.HoldForCredit(Killed, Killer, damageType))
		return true;

	if (NextMutator != None && NextMutator.PreventDeath(Killed, Killer, damageType, HitLocation))
		return true;

	class'Rainbow.RainbowKillMessageHelper'.static.NoteDeath(Killed, Killer, damageType);
	class'Rainbow.RainbowKillMessageHelper'.static.LogUnexplainedDeath(Killed, Killer, damageType);
	return false;
}

function bool MutatorBroadcastLocalizedMessage(
	Actor Sender,
	Pawn Receiver,
	out class<LocalMessage> Message,
	out optional int Switch,
	out optional PlayerReplicationInfo RelatedPRI_1,
	out optional PlayerReplicationInfo RelatedPRI_2,
	out optional Object OptionalObject
)
{
	if (class'Rainbow.RainbowKillMessageHelper'.static.HideStockKill(Receiver, Message, Switch, RelatedPRI_1, RelatedPRI_2))
		return false;

	if (NextMessageMutator != None)
		return NextMessageMutator.MutatorBroadcastLocalizedMessage(Sender, Receiver, Message, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);

	return true;
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	if ( Other.IsA('Translocator') )
		return true;

	return Super.CheckReplacement( Other, bSuperRelevant );
/*

	if ( Other.IsA('Ammo') )
	{
		if ((AmmoString != "") && !Other.IsA(AmmoName))
			ReplaceWith(Other, AmmoString);
		return false;
	}

	bSuperRelevant = 0;
	return true;
*/
}

defaultproperties
{
     WeaponName=Color_Eightball
     AmmoName=ColorRocketPack
     WeaponString="Rainbow.Color_Eightball"
     AmmoString="Rainbow.ColorRocketPack"
     DefaultWeapon=Class'Rainbow.Color_Eightball'
}
