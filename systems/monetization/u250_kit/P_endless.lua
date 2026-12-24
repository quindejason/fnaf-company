return {   -- ENDLESS: the Shutdown Remote's receipt (bought from its row in the item list, or left over from another place)
{ at = "SSS", name = "Endless.Revives",
	{ [[local function receipt(info)
	local kind, p = KIND[info.ProductId], Players:GetPlayerByUserId(info.PlayerId)]], [[local Knock = require(RS:WaitForChild("KnockoutItems"))       -- u250
local function receipt(info)
	if info.ProductId == Knock.IDS.shutdown then       -- u250: onto the account, like in the Nights
		return Bank.grantAll(info.PlayerId, Knock.GRANTS.shutdown, tostring(info.PurchaseId)) and Enum.ProductPurchaseDecision.PurchaseGranted or Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local kind, p = KIND[info.ProductId], Players:GetPlayerByUserId(info.PlayerId)]] },
},
}
