-- MapAudit config for Night 4 (u125). Installed as ServerStorage.MapQA.Night4Config.
-- local A = require(game.ServerStorage.MapQA.MapAudit)
-- local r = A.run(require(game.ServerStorage.MapQA.Night4Config)()); print(A.summary(r))
return function()
	local F, BR = workspace.Facility, workspace.BedroomMap2
	return {
		-- the house: walls/floors/stairs, furniture by room, hide wardrobes, the upstairs bedroom mesh scene, doors
		roots = { F.Walls, F.Solids, F.HideSpots, BR, workspace.House.Doors },
		structRoots = { F.Walls, BR.Colliders, BR.Room, BR.Floor, BR.celling1, BR.ClosetCeling },
		-- Solids.<Room>.<Prop>, HideSpots.<Locker>, Walls.<Group>.<Piece>; BedroomMap2 is one imported scene (one unit)
		unitDepth = { [F.Solids] = 2, [F.HideSpots] = 1, [BR] = 0, [workspace.House.Doors] = 1, [F.Walls] = 2 },
		allowSinkNames = { "Bush", "Tree", "Hedge", "Rug", "PorchStep" },
		nav = false, -- PathfindingService returns NoPath in Edit; run nav checks on the Server during a playtest
	}
end
