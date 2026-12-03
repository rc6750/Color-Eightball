//=============================================================================
// RainbowClientWindow.
//=============================================================================
class RainbowClientWindow expands UWindowDialogClientWindow;

var UWindowCheckBox Redeemers;
var UWindowCheckBox RandomizeLoadedRockets;
var UWindowCheckBox ArenaBlue;
var UWindowCheckBox ArenaGreen;
var UWindowCheckBox ArenaGold;
var UWindowCheckBox ArenaFreeze;
var UWindowCheckBox ArenaPurple;
var UWindowCheckBox ArenaLava;
var UWindowCheckBox ArenaTeleport;
var UWindowCheckBox ArenaBlackHole;
var UWindowCheckBox ArenaRedeemer;
var UWindowSmallButton RainbowPresetButton;
var UWindowSmallButton DisintegratePresetButton;
var UWindowSmallButton FatPresetButton;
var UWindowSmallButton FreezePresetButton;
var UWindowSmallButton LavaPresetButton;
var UWindowSmallButton TeleportPresetButton;
var UWindowSmallButton BlackHolePresetButton;
var UWindowSmallButton RedeemerPresetButton;
var UWindowSmallButton ApplyPoolButton;
var UWindowSmallButton StatusButton;
var UWindowSmallCloseButton CloseButton;
// v1.09: a checkbox in the arena pool changed since it was last sent; Finished sends it.
var bool bPoolChanged;

function Created()

{
	// Use Redeemers
	Redeemers = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 10, 25, 150, 1));
	Redeemers.SetText("Use Redeemers: ");
	Redeemers.SetHelpText("Enable Red Redeemer Balls.");
	Redeemers.bChecked = class'Color_Eightball'.default.bRedeemer;

	// Randomize loaded rockets
	RandomizeLoadedRockets = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 10, 50, 190, 1));
	RandomizeLoadedRockets.SetText("Randomize Loaded Rockets: ");
	RandomizeLoadedRockets.SetHelpText("Loaded rockets each get a random color/effect.");
	RandomizeLoadedRockets.bChecked = class'Color_Eightball'.default.bRandomizeLoadedRockets;

	// Arena preset buttons. These affect the live server when used by an admin.
	RainbowPresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 10, 95, 90, 16));
	RainbowPresetButton.SetText("All Colors");
	DisintegratePresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 105, 95, 105, 16));
	DisintegratePresetButton.SetText("Disintegrate");
	FatPresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 215, 95, 80, 16));
	FatPresetButton.SetText("Fat Arena");
	FreezePresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 300, 95, 105, 16));
	FreezePresetButton.SetText("Freeze Arena");
	LavaPresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 10, 117, 90, 16));
	LavaPresetButton.SetText("Lava Arena");
	TeleportPresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 105, 117, 110, 16));
	TeleportPresetButton.SetText("Teleport Arena");
	BlackHolePresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 220, 117, 115, 16));
	BlackHolePresetButton.SetText("Black Hole Arena");
	RedeemerPresetButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 10, 139, 110, 16));
	RedeemerPresetButton.SetText("Redeemer Arena");

	// Custom arena pool. v1.09: starts from the saved pool on this machine (online,
	// the server's own pool may differ: "Pool Status" shows it).
	ArenaBlue = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 10, 180, 105, 1));
	ArenaBlue.SetText("Blue");
	ArenaBlue.bChecked = class'Color_Eightball'.default.bEnableBlue;
	ArenaGreen = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 145, 180, 105, 1));
	ArenaGreen.SetText("Green");
	ArenaGreen.bChecked = class'Color_Eightball'.default.bEnableGreen;
	ArenaGold = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 280, 180, 105, 1));
	ArenaGold.SetText("Gold");
	ArenaGold.bChecked = class'Color_Eightball'.default.bEnableGold;
	ArenaFreeze = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 10, 205, 105, 1));
	ArenaFreeze.SetText("Freeze");
	ArenaFreeze.bChecked = class'Color_Eightball'.default.bEnableGrey;
	ArenaPurple = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 145, 205, 105, 1));
	ArenaPurple.SetText("Purple");
	ArenaPurple.bChecked = class'Color_Eightball'.default.bEnablePurple;
	ArenaLava = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 280, 205, 105, 1));
	ArenaLava.SetText("Lava");
	ArenaLava.bChecked = class'Color_Eightball'.default.bEnableLava;
	ArenaTeleport = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 10, 230, 105, 1));
	ArenaTeleport.SetText("Teleport");
	ArenaTeleport.bChecked = class'Color_Eightball'.default.bEnableTeleport;
	ArenaBlackHole = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 145, 230, 105, 1));
	ArenaBlackHole.SetText("Black Hole");
	ArenaBlackHole.bChecked = class'Color_Eightball'.default.bEnableBlackHole;
	ArenaRedeemer = UWindowCheckBox(CreateControl(class'UWindowCheckBox', 280, 230, 105, 1));
	ArenaRedeemer.SetText("Redeemer");
	ArenaRedeemer.bChecked = class'Color_Eightball'.default.bEnableRedeemer;

	ApplyPoolButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 10, 275, 120, 16));
	ApplyPoolButton.SetText("Apply to Server");
	StatusButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', 135, 275, 95, 16));
	StatusButton.SetText("Pool Status");

	// Finished button
	CloseButton = UWindowSmallCloseButton(CreateWindow(class'UWindowSmallCloseButton', 335, 335, 70, 16));
	CloseButton.SetText( "Finished" );	
}

function SendRainbowMutate(string Command)
{
	GetPlayerOwner().ConsoleCommand("mutate " $ Command);
}

function SetArenaChecks(bool bBlue, bool bGreen, bool bGold, bool bFreeze, bool bPurple, bool bLava, bool bTeleport, bool bBlackHole, bool bRedeemer)
{
	ArenaBlue.bChecked = bBlue;
	ArenaGreen.bChecked = bGreen;
	ArenaGold.bChecked = bGold;
	ArenaFreeze.bChecked = bFreeze;
	ArenaPurple.bChecked = bPurple;
	ArenaLava.bChecked = bLava;
	ArenaTeleport.bChecked = bTeleport;
	ArenaBlackHole.bChecked = bBlackHole;
	ArenaRedeemer.bChecked = bRedeemer;
	bPoolChanged = false;  // a preset is sent the moment it is clicked
}

function ApplyArenaPool()
{
	local string List;

	// v1.09: one command with the whole list (it used to send up to 11, each with its own chat line).
	if (ArenaBlue.bChecked)      List = List $ ",Blue";
	if (ArenaGreen.bChecked)     List = List $ ",Green";
	if (ArenaGold.bChecked)      List = List $ ",Gold";
	if (ArenaFreeze.bChecked)    List = List $ ",Freeze";
	if (ArenaPurple.bChecked)    List = List $ ",Purple";
	if (ArenaLava.bChecked)      List = List $ ",Lava";
	if (ArenaTeleport.bChecked)  List = List $ ",Teleport";
	if (ArenaBlackHole.bChecked) List = List $ ",BlackHole";
	if (ArenaRedeemer.bChecked)  List = List $ ",Redeemer";

	if (List == "")
	{
		GetPlayerOwner().ClientMessage("Color Eightball arena: tick at least one projectile first.");
		return;
	}
	SendRainbowMutate("EightballPool" $ Mid(List, 1));
	bPoolChanged = false;
}

function Notify(UWindowDialogControl C, byte E)
{

	switch(E) {
		case DE_Change: // the message sent by sliders and checkboxes
			switch(C) {
				case Redeemers:
					class'Color_Eightball'.default.bRedeemer=Redeemers.bChecked;
					class'Color_Eightball'.static.StaticSaveConfig();
					break;
				case RandomizeLoadedRockets:
					class'Color_Eightball'.default.bRandomizeLoadedRockets=RandomizeLoadedRockets.bChecked;
					class'Color_Eightball'.static.StaticSaveConfig();
					break;
				case ArenaBlue:
				case ArenaGreen:
				case ArenaGold:
				case ArenaFreeze:
				case ArenaPurple:
				case ArenaLava:
				case ArenaTeleport:
				case ArenaBlackHole:
				case ArenaRedeemer:
					bPoolChanged = true;
					break;
				}
			break;
		case DE_Click:
			switch(C){		
				case RainbowPresetButton:
					SetArenaChecks(true, true, true, true, true, true, true, true, true);
					SendRainbowMutate("EightballPresetAll");
					break;
				case DisintegratePresetButton:
					SetArenaChecks(false, true, false, false, false, false, false, false, false);
					SendRainbowMutate("EightballPresetDisintegrateArena");
					break;
				case FatPresetButton:
					SetArenaChecks(false, false, true, false, false, false, false, false, false);
					SendRainbowMutate("EightballPresetFatArena");
					break;
				case FreezePresetButton:
					SetArenaChecks(false, false, false, true, false, false, false, false, false);
					SendRainbowMutate("EightballPresetFreezeArena");
					break;
				case LavaPresetButton:
					SetArenaChecks(false, false, false, false, false, true, false, false, false);
					SendRainbowMutate("EightballPresetLavaArena");
					break;
				case TeleportPresetButton:
					SetArenaChecks(false, false, false, false, false, false, true, false, false);
					SendRainbowMutate("EightballPresetTeleportArena");
					break;
				case BlackHolePresetButton:
					SetArenaChecks(false, false, false, false, false, false, false, true, false);
					SendRainbowMutate("EightballPresetBlackHoleArena");
					break;
				case RedeemerPresetButton:
					SetArenaChecks(false, false, false, false, false, false, false, false, true);
					SendRainbowMutate("EightballPresetRedeemerArena");
					break;
				case ApplyPoolButton:
					ApplyArenaPool();
					break;
				case StatusButton:
					SendRainbowMutate("EightballStatus");
					break;
				case CloseButton:
					// v1.09: Finished also sends the arena pool, if a checkbox was changed and not yet sent.
					if (bPoolChanged)
						ApplyArenaPool();
					class'Color_Eightball'.default.bRedeemer=Redeemers.bChecked;
					class'Color_Eightball'.default.bRandomizeLoadedRockets=RandomizeLoadedRockets.bChecked;
					class'Color_Eightball'.static.StaticSaveConfig();
					break;
				}	
						
		break;
		}
}
	

defaultproperties
{
}
