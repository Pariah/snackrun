-- Buying from the Snackrun tab: enough of one item to fill its Want, after the player has seen the exact cost.
--
-- Commodities (sold by the unit, one quantity box in Blizzard's Buy tab) follow Blizzard's own quote flow:
--   StartCommoditiesPurchase(id, qty)  needs a hardware event: a row click or one of our buttons
--   COMMODITY_PRICE_UPDATED(unit, total)  the server's exact price; the dialog shows it and waits
--   ConfirmCommoditiesPurchase(id, qty)  only from the player's click on "Buy for <total>"
-- Fast path: a row click on a known commodity asks for the quote straight away. When the quote is refused (fewer
-- listed than wanted) or never comes, a search finds what is listed, and a click asks again for what can be had.
--
-- Items sold by the auction (whole stacks, Blizzard's item list) are bought one auction per click with PlaceBid at
-- the listed buyout, cheapest per unit first, until the stacks cover the need.
--
-- Bought goods may arrive by mail, so a purchase is remembered as "incoming" (SR.char.incoming) until the bag count
-- has grown by that much over the count taken at the click (so goods that go straight to the bags clear it at once).
-- Want minus (bags + incoming) is what is still needed.
local _, SR = ...

local AH = C_AuctionHouse
local ANSWER_TIMEOUT = 5
local INCOMING_DAYS = 30

local B = { state = "idle" }
SR.buy = B

local function Set(state, msg)
    B.state, B.msg = state, msg
    B.since = GetTime()
    SR.Notify("buy")
end

--------------------------------------------------------------------------------
-- Incoming: bought, not in the bags yet.
--------------------------------------------------------------------------------
-- How many of id are still on their way, given the bag count now. Clears itself once the bags have caught up.
function SR.Incoming(id, bags)
    local inc = SR.char and SR.char.incoming
    local e = inc and inc[id]
    if not e then return 0 end
    bags = bags or SR.BagCount(id)
    local left = e.n - math.max(0, bags - e.base)
    if left <= 0 or time() - (e.t or 0) > INCOMING_DAYS * 86400 then
        inc[id] = nil
        return 0
    end
    return left
end

-- n more bought; base = the bag count when the player clicked Buy (before anything could arrive).
local function AddIncoming(id, n, base)
    if n <= 0 then return end
    local e = SR.char.incoming[id]
    if e and SR.Incoming(id) > 0 then
        e.n, e.t = e.n + n, time() -- a series of purchases keeps the first base
    else
        SR.char.incoming[id] = { n = n, base = base or SR.BagCount(id), t = time() }
    end
    SR.Incoming(id) -- already arrived? clears now
    SR.Notify("want", id) -- the row's need changes
end

-- Clear arrivals as the bags change, whether or not the panel is open to redraw.
SR.On("BAG_UPDATE_DELAYED", function()
    for id in pairs(SR.char and SR.char.incoming or {}) do SR.Incoming(id) end
end)

-- Want minus what you have and what is on its way.
function SR.Need(id, want)
    local bags = SR.BagCount(id)
    return math.max(0, want - bags - SR.Incoming(id, bags)), bags
end

--------------------------------------------------------------------------------
-- Steps
--------------------------------------------------------------------------------
local function Key(id) return AH.MakeItemKey(id) end

local function Search()
    B.tiers, B.plan = nil, nil
    B.need = SR.Need(B.id, B.want) -- again: a retry after some auctions were bought needs fewer
    if not AH.IsThrottledMessageSystemReady() then
        B.pending = true -- sent on AUCTION_HOUSE_THROTTLED_SYSTEM_READY
    else
        B.pending = false
        AH.SendSearchQuery(Key(B.id), { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } }, false)
    end
    Set("search")
end

-- Click only (StartCommoditiesPurchase is restricted to hardware events).
local function Quote()
    if not B.qty or B.qty <= 0 then return end
    B.quote = nil
    AH.StartCommoditiesPurchase(B.id, B.qty)
    Set("quote")
end

-- Row click. Want is the row's Want (Auto may have zeroed it for an outclassed tier or an alternative).
function SR.Buy(id, want, why)
    SR.CloseBuy()
    local need, bags = SR.Need(id, want or SR.Want(id))
    B.id, B.want, B.bags, B.need = id, want or SR.Want(id), bags, need
    B.incoming = SR.Incoming(id, bags)
    B.qty, B.quote, B.tiers, B.plan, B.bought, B.fast = nil, nil, nil, nil, 0, false
    SR.HoldScan(true)
    if need <= 0 then
        local msg = why == "dim" and "Outclassed: a better tier is on your list, so its Want is 0."
            or why == "alt" and "An alternative: another item gives the same buff. Set a Want here to buy this one instead."
            or B.want == 0 and "Its Want is 0. Set a Want to buy some."
            or "You already have your Want of " .. B.want .. (B.incoming > 0 and " (counting the ones on their way)." or ".")
        return Set("enough", msg)
    end
    local info = AH.GetItemKeyInfo(Key(id))
    if not info then
        C_Item.RequestLoadItemDataByID(id)
        return Set("info") -- goes on to Search on ITEM_KEY_ITEM_INFO_RECEIVED
    end
    B.commodity = info.isCommodity
    if B.commodity then
        B.qty, B.fast = need, true
        return Quote()
    end
    Search()
end

-- "Get exact price" / "Try again" / "Buy for …" / "Buy n of m": whatever the state's one action is.
function SR.BuyAction()
    local s = B.state
    if s == "ready" or s == "expired" then
        return Quote()
    elseif s == "confirm" then
        local q = B.quote
        if not q or q.total > GetMoney() then return end
        B.base = SR.BagCount(B.id)
        AH.ConfirmCommoditiesPurchase(B.id, B.qty)
        return Set("buying")
    elseif s == "plan" then
        local a = B.plan and B.plan[B.step]
        if not a or a.buyout > GetMoney() then return end
        B.base = SR.BagCount(B.id)
        AH.PlaceBid(a.auctionID, a.buyout)
        return Set("bidding")
    elseif s == "error" then
        if B.commodity and B.qty then
            B.fast = false
            return Quote()
        end
        return Search()
    end
end

function SR.CloseBuy()
    if B.state == "quote" or B.state == "confirm" then AH.CancelCommoditiesPurchase() end
    if B.state ~= "idle" then
        B.id = nil
        Set("idle")
        SR.HoldScan(false)
    end
end

-- What the dialog shows: the cheapest and dearest unit price the purchase would touch, and the average.
function SR.BuyEstimate()
    if B.quote then
        return B.qty, B.quote.total, B.quote.unit
    end
    if B.tiers and B.qty then
        local left, total, top = B.qty, 0, 0
        for _, t in ipairs(B.tiers) do
            if left <= 0 then break end
            local take = math.min(left, t.q)
            total, left, top = total + take * t.p, left - take, t.p
        end
        return B.qty, total, top, B.tiers[1] and B.tiers[1].p
    end
    if B.plan then
        local n, total = 0, 0
        for _, a in ipairs(B.plan) do n, total = n + a.q, total + a.buyout end
        return n, total
    end
end

--------------------------------------------------------------------------------
-- Answers
--------------------------------------------------------------------------------
local function Fail(msg) Set("error", msg) end

SR.On("ITEM_KEY_ITEM_INFO_RECEIVED", function(_, id)
    if B.state ~= "info" or id ~= B.id then return end
    local info = AH.GetItemKeyInfo(Key(id))
    if not info then return end
    B.commodity = info.isCommodity
    Search() -- no click behind us now: the quote waits for "Get exact price"
end)

SR.On("AUCTION_HOUSE_THROTTLED_SYSTEM_READY", function()
    if B.state == "search" and B.pending then Search() end
end)

SR.On("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED", function()
    if B.state == "search" then B.pending = true end -- sent again when the throttle is ready
end)

SR.On("COMMODITY_PRICE_UPDATED", function(_, unit, total)
    if B.state ~= "quote" then return end
    B.quote = { unit = unit, total = total }
    Set("confirm")
end)

SR.On("COMMODITY_PRICE_UNAVAILABLE", function()
    if B.state ~= "quote" then return end
    AH.CancelCommoditiesPurchase()
    B.fast = false
    Search() -- usually fewer listed than asked for: find out how many there are
end)

SR.On("COMMODITY_SEARCH_RESULTS_UPDATED", function(_, id)
    if B.state ~= "search" or B.pending or id ~= B.id then return end
    B.commodity = true
    local tiers, own = {}, 0
    for i = 1, AH.GetNumCommoditySearchResults(id) or 0 do
        local r = AH.GetCommoditySearchResultInfo(id, i)
        if r then
            local q = (r.quantity or 0) - (r.numOwnerItems or 0) -- your own listings are not for sale to you
            own = own + (r.numOwnerItems or 0)
            if q > 0 then tiers[#tiers + 1] = { p = r.unitPrice, q = q } end
        end
    end
    local listed = math.max(0, (AH.GetCommoditySearchResultsQuantity(id) or 0) - own)
    SR.RecordPrice(id, tiers[1] and tiers[1].p, listed)
    B.tiers, B.listed = tiers, listed
    if listed == 0 or #tiers == 0 then return Set("none", "None listed right now.") end
    B.qty = math.min(B.need, listed)
    Set("ready", listed < B.need and ("Only %d listed. You need %d."):format(listed, B.need) or nil)
end)

SR.On("ITEM_SEARCH_RESULTS_UPDATED", function(_, itemKey)
    if B.state ~= "search" or B.pending or not itemKey or itemKey.itemID ~= B.id then return end
    B.commodity = false
    local all = {}
    for i = 1, AH.GetNumItemSearchResults(itemKey) or 0 do
        local r = AH.GetItemSearchResultInfo(itemKey, i)
        if r and r.buyoutAmount and r.buyoutAmount > 0 and not r.containsOwnerItem and r.auctionID then
            local q = math.max(1, r.quantity or 1)
            all[#all + 1] = { auctionID = r.auctionID, buyout = r.buyoutAmount, q = q, unit = r.buyoutAmount / q }
        end
    end
    table.sort(all, function(a, b)
        if a.unit ~= b.unit then return a.unit < b.unit end
        return a.q < b.q
    end)
    local listed = 0
    for _, a in ipairs(all) do listed = listed + a.q end
    SR.RecordPrice(B.id, all[1] and math.floor(all[1].unit), listed)
    if #all == 0 then return Set("none", "None listed with a buyout right now.") end
    -- Cheapest per unit first until the stacks cover the need.
    local plan, got = {}, 0
    for _, a in ipairs(all) do
        if got >= B.need then break end
        plan[#plan + 1] = a
        got = got + a.q
    end
    B.plan, B.step, B.listed = plan, 1, listed
    Set("plan", got < B.need and ("Only %d listed. You need %d."):format(got, B.need) or nil)
end)

SR.On("COMMODITY_PURCHASE_SUCCEEDED", function()
    if B.state ~= "buying" then return end
    B.bought = B.qty
    AddIncoming(B.id, B.qty, B.base)
    Set("done")
end)

SR.On("COMMODITY_PURCHASE_FAILED", function()
    if B.state ~= "buying" then return end
    Fail("The purchase didn't go through. Someone may have bought those first.")
end)

SR.On("AUCTION_HOUSE_PURCHASE_COMPLETED", function(_, auctionID)
    local a = B.state == "bidding" and B.plan and B.plan[B.step]
    if not a or a.auctionID ~= auctionID then return end
    B.bought = B.bought + a.q
    AddIncoming(B.id, a.q, B.base)
    B.step = B.step + 1
    if B.step > #B.plan then return Set("done") end
    Set("plan")
end)

SR.On("AUCTION_HOUSE_SHOW_ERROR", function()
    if B.state == "bidding" then Fail("That auction is gone. Search again for what's left.") end
end)

SR.On("AUCTION_HOUSE_CLOSED", function() SR.CloseBuy() end)

-- Watchdog: a search or quote that never answers, and a quote that runs out.
C_Timer.NewTicker(0.25, function()
    local s = B.state
    if (s == "search" and not B.pending) or s == "info" then
        if GetTime() - B.since > ANSWER_TIMEOUT then Fail("The Auction House didn't answer.") end
    elseif s == "quote" then
        if GetTime() - B.since > ANSWER_TIMEOUT then
            AH.CancelCommoditiesPurchase()
            if B.fast then
                B.fast = false
                Search() -- the quick quote got nothing back: look the item up the long way
            else
                Fail("The Auction House didn't give a price.")
            end
        end
    elseif s == "confirm" and AH.GetQuoteDurationRemaining then
        if (AH.GetQuoteDurationRemaining() or 1) <= 0 then
            AH.CancelCommoditiesPurchase()
            B.quote = nil
            Set("expired", "The price ran out. Ask again for a fresh one.")
        end
    elseif s == "buying" or s == "bidding" then
        if GetTime() - B.since > ANSWER_TIMEOUT * 2 then Fail("No word back on the purchase. Check your mailbox before trying again.") end
    end
end)
