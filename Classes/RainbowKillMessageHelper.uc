//=============================================================================
// RainbowKillMessageHelper
//=============================================================================
class RainbowKillMessageHelper extends Object
	abstract;

var int NextMessageSlot;
var PlayerReplicationInfo LastKillerPRI;
var PlayerReplicationInfo LastVictimPRI;
var int LastEffect;
var float LastSendTime;
// v1.09: the last death by a Color Eightball damage type (from the mutator's
// PreventDeath), so the stock kill line can be hidden only for real kills.
var PlayerReplicationInfo LastDeathPRI;
var float LastDeathTime;
// v1.09: set only while a disintegrate goo splash (GreenSplash) does its damage.
// Its damage is the stock 'Corroded', so deaths are matched by the shooter.
var PlayerReplicationInfo SplashKillerPRI;
// v1.09: the last self-kill by a Color Eightball shot (gets its own line).
var PlayerReplicationInfo SelfDeathPRI;
var float SelfDeathTime;

// Note (v1.09): the Rainbow*Damage classes used to have static ScoreKill
// functions that called Send. The game never calls them, so they were removed;
// every kill line is sent from the projectile or effect that did the killing.

static function int NextSlot()
{
	local int Slot;

	Slot = Default.NextMessageSlot;
	Default.NextMessageSlot++;
	if (Default.NextMessageSlot >= 6)
		Default.NextMessageSlot = 0;

	return Slot;
}

static function SendTo(PlayerPawn P, int Slot, int Switch, PlayerReplicationInfo VictimPRI, PlayerReplicationInfo KillerPRI)
{
	switch (Slot)
	{
		case 0:
			P.ReceiveLocalizedMessage(class'Rainbow.RainbowKillMessageLine0', Switch, VictimPRI, KillerPRI);
			return;
		case 1:
			P.ReceiveLocalizedMessage(class'Rainbow.RainbowKillMessageLine1', Switch, VictimPRI, KillerPRI);
			return;
		case 2:
			P.ReceiveLocalizedMessage(class'Rainbow.RainbowKillMessageLine2', Switch, VictimPRI, KillerPRI);
			return;
		case 3:
			P.ReceiveLocalizedMessage(class'Rainbow.RainbowKillMessageLine3', Switch, VictimPRI, KillerPRI);
			return;
		case 4:
			P.ReceiveLocalizedMessage(class'Rainbow.RainbowKillMessageLine4', Switch, VictimPRI, KillerPRI);
			return;
	}

	P.ReceiveLocalizedMessage(class'Rainbow.RainbowKillMessageLine5', Switch, VictimPRI, KillerPRI);
}

static function string EffectName(int Effect)
{
	switch (Effect)
	{
		case 1: return "rocket";
		case 2: return "nuke";
		case 3: return "disintegrate";
		case 4: return "freeze";
		case 5: return "fat";
		case 6: return "lava";
		case 7: return "blackhole";
		case 8: return "teleport";
		case 9: return "push";
		case 10: return "fling";
	}

	return "unknown";
}

static function LogEvent(string Status, Pawn Killer, Pawn Victim, int Effect, name Source)
{
	local string KillerName;
	local string VictimName;
	local int KillerHealth;
	local int VictimHealth;
	local float TimeSeconds;

	if (!class'Rainbow.Color_Eightball'.default.bLogEightballKills)
		return;

	if (Killer != None)
	{
		KillerHealth = Killer.Health;
		TimeSeconds = Killer.Level.TimeSeconds;
		if (Killer.PlayerReplicationInfo != None)
			KillerName = Killer.PlayerReplicationInfo.PlayerName;
	}
	if (KillerName == "")
		KillerName = "None";

	if (Victim != None)
	{
		VictimHealth = Victim.Health;
		if (Victim.PlayerReplicationInfo != None)
			VictimName = Victim.PlayerReplicationInfo.PlayerName;
	}
	if (VictimName == "")
		VictimName = "None";

	Log(
		"EightballKill "
		$ Status
		$ " source=" $ string(Source)
		$ " effect=" $ string(Effect) $ "/" $ EffectName(Effect)
		$ " killer=" $ KillerName $ " health=" $ string(KillerHealth)
		$ " victim=" $ VictimName $ " health=" $ string(VictimHealth)
		$ " time=" $ string(TimeSeconds),
		'EightballKill'
	);
}

static function bool IsDuplicate(Pawn Killer, Pawn Victim, int Effect)
{
	if (Killer == None || Victim == None)
		return false;

	return (Killer.PlayerReplicationInfo == Default.LastKillerPRI)
		&& (Victim.PlayerReplicationInfo == Default.LastVictimPRI)
		&& (Effect == Default.LastEffect)
		&& ((Killer.Level.TimeSeconds - Default.LastSendTime) < 0.35);
}

static function Remember(Pawn Killer, Pawn Victim, int Effect)
{
	Default.LastKillerPRI = Killer.PlayerReplicationInfo;
	Default.LastVictimPRI = Victim.PlayerReplicationInfo;
	Default.LastEffect = Effect;
	Default.LastSendTime = Killer.Level.TimeSeconds;
}

static function LogMultiKill(Pawn Killer, int Switch, name Source)
{
	if (!class'Rainbow.Color_Eightball'.default.bLogEightballKills)
		return;

	Log(
		"EightballMultiKill send"
		$ " source=" $ string(Source)
		$ " switch=" $ string(Switch)
		$ " killer=" $ Killer.PlayerReplicationInfo.PlayerName
		$ " time=" $ string(Killer.Level.TimeSeconds),
		'EightballKill'
	);
}

// v1.09: counted on the killer's own TournamentPlayer, with the same counters
// (LastKillTime, MultiLevel) the stock kill message uses. Each player keeps a
// separate streak (in single player and on a listen host, a stock kill and a
// Color Eightball kill also count together). There is no double announcement: the stock count only runs when the stock
// kill line reaches the killer, and for a Color Eightball kill it is hidden.
static function MaybeSendMultiKill(Pawn Killer, name Source)
{
	local TournamentPlayer TP;

	TP = TournamentPlayer(Killer);
	if (TP == None)
		return;

	if (Killer.Level.TimeSeconds >= TP.LastKillTime && Killer.Level.TimeSeconds - TP.LastKillTime < 3.0)
	{
		TP.MultiLevel++;
		TP.ReceiveLocalizedMessage(class'Botpack.MultiKillMessage', Min(TP.MultiLevel, 4), None, Killer.PlayerReplicationInfo);
		LogMultiKill(Killer, Min(TP.MultiLevel, 4), Source);
	}
	else
		TP.MultiLevel = 0;

	TP.LastKillTime = Killer.Level.TimeSeconds;
}

static function BeginSplash(Pawn Killer)
{
	Default.SplashKillerPRI = None;
	if (Killer != None)
		Default.SplashKillerPRI = Killer.PlayerReplicationInfo;
}

static function EndSplash()
{
	Default.SplashKillerPRI = None;
}

// v1.09, logging only: the last damage another player did to this player
// (from the mutator's MutatorTakeDamage), with the push it gave.
static function NoteHit(Pawn Victim, Pawn By, name DmgType, vector Momentum)
{
	local EightballTouchLog T;

	if (!class'Rainbow.Color_Eightball'.default.bLogEightballKills)
		return;
	if (Victim == None || By == None || By == Victim || !Victim.bIsPlayer)
		return;

	NoteTouch(Victim, By, 3);
	foreach Victim.AllActors(class'Rainbow.EightballTouchLog', T)
		if (T.Victim == Victim && !T.bDeleteMe)
		{
			T.HitType = DmgType;
			T.HitMomentum = VSize(Momentum);
		}
}

// v1.09, logging only: who last moved this player (0 black hole, 1 push,
// 2 teleport, 3 damage from another player).
static function NoteTouch(Pawn Victim, Pawn By, int Kind)
{
	local EightballTouchLog T, Found;

	if (!class'Rainbow.Color_Eightball'.default.bLogEightballKills)
		return;
	if (Victim == None || Victim.Health <= 0 || !Victim.bIsPlayer)
		return;

	foreach Victim.AllActors(class'Rainbow.EightballTouchLog', T)
		if (T.Victim == Victim && !T.bDeleteMe)
			Found = T;

	if (Found == None)
	{
		Found = Victim.Spawn(class'Rainbow.EightballTouchLog',,, Victim.Location);
		if (Found == None)
			return;
		Found.Victim = Victim;
	}
	Found.Note(By, Kind);
}

// v1.10, logging only: one EightballFallLog per level, when kill logging is on.
static function StartFallLog(Actor From)
{
	local EightballFallLog F;

	if (!class'Rainbow.Color_Eightball'.default.bLogEightballKills || From == None)
		return;
	foreach From.AllActors(class'Rainbow.EightballFallLog', F)
		return;
	From.Spawn(class'Rainbow.EightballFallLog');
}

// v1.09, logging only: a death that no one was credited for (a fall, space, a
// kill area), with what last touched the player. One line per such death.
static function LogUnexplainedDeath(Pawn Killed, Pawn Killer, name DmgType)
{
	local EightballTouchLog T;
	local EightballFallLog F;
	local TeleportDeathCredit C;
	local string Touched, Credit, DmgName, BotInfo, Fall;

	if (!class'Rainbow.Color_Eightball'.default.bLogEightballKills || Killed == None
		|| Killed.PlayerReplicationInfo == None)
		return;

	// Only deaths with no killer, or the victim named as their own killer
	// without one of their own Color Eightball shots.
	if (Killer != None && Killer != Killed)
		return;
	if (SelfEffect(Killed, DmgType) > 0)
		return;
	// v1.10: explained by the victim's own teleport or black hole (own line sent).
	if (SelfTagEffect(Killed) > 0 && DmgType != 'Suicided' && DmgType != 'dropped')
		return;

	Touched = "blackhole=none push=none teleport=none hit=none";
	foreach Killed.AllActors(class'Rainbow.EightballTouchLog', T)
		if (T.Victim == Killed && !T.bDeleteMe)
			Touched = T.Describe();

	// v1.10: how their fall began (EightballFallLog).
	Fall = "fall=untracked";
	foreach Killed.AllActors(class'Rainbow.EightballFallLog', F)
		Fall = F.Describe(Killed);

	Credit = "none";
	C = FindCredit(Killed);
	if (C != None)
	{
		Credit = "not-applied";
		if (C.CreditOver())
			Credit = "expired";
	}

	// What the bot was doing: its state and where it was heading.
	BotInfo = "state=" $ string(Killed.GetStateName());
	if (Killed.MoveTarget != None)
		BotInfo = BotInfo $ " target=" $ string(Killed.MoveTarget.Name);
	BotInfo = BotInfo $ " speed=" $ string(int(VSize(Killed.Velocity)))
		$ " vz=" $ string(int(Killed.Velocity.Z));

	DmgName = string(DmgType);
	if (DmgName == "" || DmgName == "None")
		DmgName = "Unknown";

	Log(
		"EightballDeath unexplained victim=" $ Killed.PlayerReplicationInfo.PlayerName
		$ " dmg=" $ DmgName
		$ " falling=" $ string(Killed.Physics == PHYS_Falling)
		$ " " $ BotInfo
		$ " " $ Touched
		$ " " $ Fall
		$ " credit=" $ Credit
		$ " time=" $ string(Killed.Level.TimeSeconds),
		'EightballKill'
	);
}

// v1.09: teleport and Purple push credit (see TeleportDeathCredit).
static function TeleportDeathCredit FindCredit(Pawn Victim)
{
	local TeleportDeathCredit C;

	if (Victim == None)
		return None;

	foreach Victim.AllActors(class'Rainbow.TeleportDeathCredit', C)
		if (C.Victim == Victim && !C.bDeleteMe)
			return C;

	return None;
}

static function TagCredit(Pawn Victim, Pawn Killer, float Duration, name DmgType, int Effect, name Source)
{
	local TeleportDeathCredit C;

	if (Victim == None || Killer == None || Victim == Killer || Victim.Health <= 0 || !Victim.bIsPlayer)
		return;

	if (Victim.PlayerReplicationInfo == None || Killer.PlayerReplicationInfo == None)
		return;

	// No credit for pushing or teleporting a teammate.
	if (Victim.Level.Game.bTeamGame && Victim.PlayerReplicationInfo.Team == Killer.PlayerReplicationInfo.Team)
		return;

	if (Effect == 9)
		NoteTouch(Victim, Killer, 1);
	else if (Effect == 8)
		NoteTouch(Victim, Killer, 2);

	C = FindCredit(Victim);
	if (C == None)
		C = Victim.Spawn(class'Rainbow.TeleportDeathCredit',,, Victim.Location);
	if (C != None)
		C.InitCredit(Victim, Killer, Duration, DmgType, Effect, Source);
}

// v1.10: your own teleport or black hole moved you. If you then die with no
// killer before the usual credit ends (15 s, or 3 s after landing), you get
// your own line ("You teleported yourself somewhere fatal."). No score change:
// the death stays a suicide. A newer teleport, push or pull by anyone replaces it.
static function TagSelf(Pawn Victim, int Effect, name Source)
{
	local TeleportDeathCredit C;

	if (Victim == None || Victim.Health <= 0 || !Victim.bIsPlayer || Victim.PlayerReplicationInfo == None)
		return;

	if (Effect == 8)
		NoteTouch(Victim, Victim, 2);

	C = FindCredit(Victim);
	if (C == None)
		C = Victim.Spawn(class'Rainbow.TeleportDeathCredit',,, Victim.Location);
	if (C != None)
		C.InitCredit(Victim, Victim, 15.0, 'None', Effect, Source);
}

// v1.10: the effect of a running self tag (0 = none).
static function int SelfTagEffect(Pawn Killed)
{
	local TeleportDeathCredit C;

	C = FindCredit(Killed);
	if (C != None && C.Killer == Killed && !C.CreditOver())
		return C.CreditEffect;
	return 0;
}

// v1.10: a hit from another player that lands while you are in the air, or
// knocks you off your feet, is credited if you then die with no killer before
// the credit ends: "You knocked X to their death." (Live 2026-12-04: rockets
// and lava balls knocked bots off DM-Phobos and DM-Barricade with no credit.)
// Any hit that moves you counts, but this credit ends half a second after you
// are back on solid ground (not 3 s), so only a fall that starts right away is
// credited. (Live 2026-12-04: rockets with momentum 491-753 knocked bots off
// DM-SpaceNoxx within 0.03 s and were missed at the first cut-off of 2000.)
static function NoteAirHit(Pawn Victim, Pawn By, vector Momentum)
{
	local TeleportDeathCredit C;

	if (Victim == None || By == None || By == Victim || Victim.Health <= 0 || !Victim.bIsPlayer)
		return;
	if (Victim.Physics != PHYS_Falling && VSize(Momentum) <= 0)
		return;
	// A teleport, push or black hole (anyone's, your own too) that is why they
	// are falling keeps its credit: a stray hit on the way down does not take it.
	C = FindCredit(Victim);
	if (C != None && C.CreditSource != 'MidAirHit' && !C.CreditOver())
		return;
	TagCredit(Victim, By, 15.0, 'RainbowPushDamage', 9, 'MidAirHit');
	C = FindCredit(Victim);
	if (C != None && C.Killer == By && C.CreditSource == 'MidAirHit')
		C.LandedGrace = 0.5;
}

// v1.10, logging only: every Color Eightball shot (who fired, which kind),
// so each kill line can be checked against the shot that caused it.
static function LogShot(Pawn Shooter, Actor Shot)
{
	if (!class'Rainbow.Color_Eightball'.default.bLogEightballKills || Shooter == None || Shot == None
		|| Shooter.PlayerReplicationInfo == None)
		return;
	Log("EightballShot shooter=" $ Shooter.PlayerReplicationInfo.PlayerName
		$ " shot=" $ string(Shot.Class.Name)
		$ " time=" $ string(Shooter.Level.TimeSeconds), 'EightballKill');
}

// Asked by the mutator first, for every death: true = hold this death for one
// frame so it can be re-applied with the shooter as killer.
static function bool HoldForCredit(Pawn Killed, Pawn Killer, name DmgType)
{
	local TeleportDeathCredit C;

	C = FindCredit(Killed);
	return C != None && C.HoldDeath(Killed, Killer, DmgType);
}

// Which Color Eightball effect killed its own shooter (0 = not one).
static function int SelfEffect(Pawn Killed, name DmgType)
{
	switch (DmgType)
	{
		case 'RainbowRocketDamage':        return 1;
		case 'RainbowRedeemerDamage':      return 2;
		case 'RainbowDisintegratedDamage': return 3;
		case 'RainbowFrozenDamage':        return 4;
		case 'RainbowFatDamage':           return 5;
		case 'RainbowLavaDamage':          return 6;
		case 'RainbowBlackHoleDamage':     return 7;
		case 'RainbowTeleportDamage':      return 8;
	}

	// Your own disintegrate goo.
	if (DmgType == 'Corroded' && Default.SplashKillerPRI != None
		&& Killed.PlayerReplicationInfo == Default.SplashKillerPRI)
		return 3;

	return 0;
}

static function NoteSelfDeath(Pawn Killed, name DmgType)
{
	local int Effect;

	Effect = SelfEffect(Killed, DmgType);
	// v1.10: or a fall your own teleport or black hole started (not a typed suicide).
	if (Effect == 0 && DmgType != 'Suicided' && DmgType != 'dropped')
		Effect = SelfTagEffect(Killed);
	if (Effect == 0 || Killed.PlayerReplicationInfo == None)
		return;

	Default.SelfDeathPRI = Killed.PlayerReplicationInfo;
	Default.SelfDeathTime = Killed.Level.TimeSeconds;
	LogEvent("self", Killed, Killed, Effect, DmgType);

	if (PlayerPawn(Killed) != None)
		SendTo(PlayerPawn(Killed), NextSlot(), 200 + Effect, Killed.PlayerReplicationInfo, Killed.PlayerReplicationInfo);
}

// Called by the mutator for every death about to happen.
static function NoteDeath(Pawn Killed, Pawn Killer, name DmgType)
{
	if (Killed == None)
		return;

	if (Killer == None || Killer == Killed)
		NoteSelfDeath(Killed, DmgType);

	if (Left(string(DmgType), 7) ~= "Rainbow"
		|| (Default.SplashKillerPRI != None && Killer != None && Killer != Killed
			&& Killer.PlayerReplicationInfo == Default.SplashKillerPRI))
	{
		Default.LastDeathPRI = Killed.PlayerReplicationInfo;
		Default.LastDeathTime = Killed.Level.TimeSeconds;
	}
	else
		Default.LastDeathPRI = None;
}

// True when this killer/victim pair is a Color Eightball kill happening now:
// either the victim just died to a Color Eightball damage type, or a kill line
// was just sent for the pair (disintegrate and freeze call Killed directly).
static function bool IsEightballKill(PlayerReplicationInfo KillerPRI, PlayerReplicationInfo VictimPRI, float Now)
{
	if (VictimPRI == None || KillerPRI == None)
		return false;

	if (VictimPRI == Default.LastDeathPRI && Now >= Default.LastDeathTime && Now - Default.LastDeathTime < 0.1)
		return true;

	return KillerPRI == Default.LastKillerPRI
		&& VictimPRI == Default.LastVictimPRI
		&& Now >= Default.LastSendTime
		&& Now - Default.LastSendTime < 0.35;
}

// The mutators ask this for every localized message. Hides the stock kill line
// (DeathMessagePlus) only from the killer and the victim of a Color Eightball
// kill, who get their own line instead. Logs once per kill (at the victim).
static function bool HideStockKill(
	Pawn Receiver,
	class<LocalMessage> Message,
	int Switch,
	PlayerReplicationInfo KillerPRI,
	PlayerReplicationInfo VictimPRI
)
{
	if (Message != class'Botpack.DeathMessagePlus')
		return false;

	if (Receiver == None || Receiver.PlayerReplicationInfo == None)
		return false;

	// v1.09: a self-kill by a Color Eightball shot: hide the stock line from
	// that player only (they got their own line); everyone else keeps it.
	if (Switch != 0 && Switch != 8)
		return KillerPRI != None
			&& Receiver.PlayerReplicationInfo == KillerPRI
			&& KillerPRI == Default.SelfDeathPRI
			&& Receiver.Level.TimeSeconds >= Default.SelfDeathTime
			&& Receiver.Level.TimeSeconds - Default.SelfDeathTime < 0.1;

	if (Receiver.PlayerReplicationInfo != KillerPRI && Receiver.PlayerReplicationInfo != VictimPRI)
		return false;

	if (!IsEightballKill(KillerPRI, VictimPRI, Receiver.Level.TimeSeconds))
		return false;

	if (Receiver.PlayerReplicationInfo == VictimPRI && class'Rainbow.Color_Eightball'.default.bLogEightballKills)
		Log("EightballKill stock line hidden for killer=" $ KillerPRI.PlayerName $ " victim=" $ VictimPRI.PlayerName, 'EightballKill');

	return true;
}

static function Send(Pawn Killer, Pawn Victim, int Effect, optional name Source)
{
	local int Slot;

	if (Victim == None || Killer == None || Killer == Victim)
	{
		LogEvent("skip-invalid", Killer, Victim, Effect, Source);
		return;
	}

	if (Killer.PlayerReplicationInfo == None || Victim.PlayerReplicationInfo == None)
	{
		LogEvent("skip-no-pri", Killer, Victim, Effect, Source);
		return;
	}

	if (IsDuplicate(Killer, Victim, Effect))
	{
		LogEvent("skip-duplicate", Killer, Victim, Effect, Source);
		return;
	}

	Remember(Killer, Victim, Effect);
	LogEvent("send", Killer, Victim, Effect, Source);
	MaybeSendMultiKill(Killer, Source);

	Slot = NextSlot();

	if (PlayerPawn(Killer) != None)
		SendTo(
			PlayerPawn(Killer),
			Slot,
			Effect,
			Victim.PlayerReplicationInfo,
			Killer.PlayerReplicationInfo
		);

	if (PlayerPawn(Victim) != None)
		SendTo(
			PlayerPawn(Victim),
			Slot,
			Effect + 100,
			Victim.PlayerReplicationInfo,
			Killer.PlayerReplicationInfo
		);
}
