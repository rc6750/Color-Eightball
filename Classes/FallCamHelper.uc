//=============================================================================
// FallCamHelper.uc
// Third person while a teleported player tumbles, then back to how they were.
//
// v1.10: runs on the server only. In UT "behindview" is always carried out on
// the server (a client's behindview is sent there), so a copy on the client
// and one on the server raced each other and could leave the player stuck in
// third person. One helper per player: a second teleport while still tumbling
// extends the running helper, so the view always returns to what the player
// had before the first teleport. Start, extend and end go to the server log
// (tag EightballCam).
//=============================================================================
class FallCamHelper extends Actor;

var() float MaxTime;
var PlayerPawn PP;
var float StartTime;
var bool bWasBehind;
var bool bStarted;

function PostBeginPlay()
{
    Super.PostBeginPlay();

    PP = PlayerPawn(Owner);
    if (PP == None)
        PP = PlayerPawn(Instigator);

    // MaxTime and Instigator are set right after Spawn: start on the next tick.
    SetTimer(0.01, false);
}

function string WhoName()
{
    if (PP != None && PP.PlayerReplicationInfo != None)
        return PP.PlayerReplicationInfo.PlayerName;
    return "?";
}

function string ViewName(bool bBehind)
{
    if (bBehind)
        return "third";
    return "first";
}

function Extend(float MoreTime)
{
    StartTime = Level.TimeSeconds;
    MaxTime = FMax(MaxTime, MoreTime);
    Log("Eightball teleport camera: extended for" @ WhoName(), 'EightballCam');
}

function StartHelper()
{
    local FallCamHelper Other;

    PP.ReceiveLocalizedMessage(class'Rainbow.Teleported');

    // Already tumbling from an earlier teleport: keep that helper (and its
    // record of the player's own view) and just give it more time.
    foreach AllActors(class'FallCamHelper', Other)
    {
        if (Other != self && Other.bStarted && Other.PP == PP && !Other.bDeleteMe)
        {
            Other.Extend(MaxTime);
            Destroy();
            return;
        }
    }

    bStarted = true;
    bWasBehind = PP.bBehindView;
    PP.ConsoleCommand("behindview 1");
    StartTime = Level.TimeSeconds;
    Log("Eightball teleport camera: start for" @ WhoName() @ "(was" @ ViewName(bWasBehind) @ "person)", 'EightballCam');
    SetTimer(0.10, true);
}

function Timer()
{
    if (!bStarted)
    {
        if (PP == None)
            PP = PlayerPawn(Instigator);
        if (PP == None || PP.bDeleteMe)
        {
            Destroy();
            return;
        }
        StartHelper();
        return;
    }

    if (PP == None || PP.bDeleteMe)
    {
        Destroy();
        return;
    }

    if (PP.Physics != PHYS_Falling || (Level.TimeSeconds - StartTime) > MaxTime)
    {
        // Stop the tumble spin.
        PP.bRotateToDesired = false;
        PP.RotationRate = rot(0,0,0);

        if (bWasBehind)
            PP.ConsoleCommand("behindview 1");
        else
            PP.ConsoleCommand("behindview 0");

        Log("Eightball teleport camera: end for" @ WhoName() @ "(back to" @ ViewName(bWasBehind) @ "person)", 'EightballCam');
        Destroy();
    }
}

defaultproperties
{
    RemoteRole=ROLE_None
    bHidden=True
    MaxTime=3.0
}
