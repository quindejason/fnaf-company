return {   -- every place: the Night 4 Pack's one-time gift (old owners too) and what its card says
{ at = "SSS", name = "N4Items",
	{ [[	local gt = SS:FindFirstChild("GrantTitle") :: BindableEvent?]], [[	do   -- u250: revives and Shutdown Remotes, once per account (ReviveBank.once keeps the count across places)
		local kit = RS:FindFirstChild("KnockoutItems")
		local bank = SS:FindFirstChild("ReviveBank")
		if kit and bank then
			local okB, gave = pcall(function() return (require(bank) :: any).once(plr.UserId, "n4_pack", (require(kit) :: any).PASS_ONCE.n4_pack) end)
			if okB and gave then toast(plr, "Night 4 Pack: 3 revives, 1 Golden Freddy, 2 Shutdown Remotes!") end
		end
	end
	local gt = SS:FindFirstChild("GrantTitle") :: BindableEvent?]] },
},
{ at = "RS", name = "N4Shop",
	{ [[desc = "Freddle Buddy, Fredbear Plush, a title and 500 CR.", preview]], [[desc = "3 revives, 1 Golden Freddy, 2 Shutdown Remotes, Buddy, Plush, 500 CR.", preview]],
		[[desc = "Freddle Buddy, Fredbear Plush, Haunted Lantern, a title and 500 CR.", preview]] },
},
}
