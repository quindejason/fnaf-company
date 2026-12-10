--!strict
-- PrankConfig (shared, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls): the fake jumpscare developer products.
-- Cosmetic only: the buyer's purchase plays Freddy's jumpscare to everyone else in the server; nobody is hurt.
return {
	TEAM = 3742291707, TEAM_PRICE = 25,     -- "Fake Jumpscare Teammates": sold in Nights 1-3 (the whole crew, dead/spectating too)
	LOBBY = 3742291736, LOBBY_PRICE = 49,   -- "Jumpscare Lobby": sold in the Lobby (everyone in that Lobby server)
	LOBBY_PLACE = 105872289367070,          -- PlaceId that shows the Lobby product; every other place shows TEAM
	BUTTON_Y = 0,                           -- buy button: right edge, this many px below the screen's vertical centre
}
