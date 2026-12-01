//=============================================================================
// RainbowModMenuItem.
//=============================================================================
class RainbowModMenuItem expands UMenuModMenuItem;

function Execute()
{ 
	MenuItem.Owner.Root.CreateWindow(class'RainbowConfigWindow',10,10,150,100);
}

defaultproperties
{
     MenuCaption="&Color Eightball Launcher Setup v1.09"
     MenuHelp="Configure Color Eightball and Rainbow Arena controls (v1.09)."
}
