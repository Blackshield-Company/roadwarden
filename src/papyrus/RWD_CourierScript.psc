Scriptname RWD_CourierScript extends Actor
{Roadwarden: lets the wounded courier walk on after the player has helped him.
RWD_RoadScript calls MoveOn and returns at once. The walk itself (PathToReference,
which waits until he arrives or gives up) runs here, on this actor's own update,
so the road controller never waits on it.}

ObjectReference walkTarget

Function MoveOn(ObjectReference akTarget)
	walkTarget = akTarget
	RegisterForSingleUpdate(0.5)
EndFunction

Event OnUpdate()
	ObjectReference target = walkTarget
	walkTarget = None
	If target && !IsDead() && !IsDisabled()
		PathToReference(target, 0.5)
	EndIf
EndEvent
