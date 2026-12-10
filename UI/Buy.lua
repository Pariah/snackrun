-- The buy dialog: a card over the Snackrun panel that shows what a purchase will cost and takes the click that pays.
-- It draws SR.buy (Core/Buy.lua) and calls SR.BuyAction from its one action button: that click is the hardware event
-- the purchase calls need. Escape or Cancel backs out (and lets go of a pending price quote).
local _, SR = ...
local T, W = SR.Theme, SR.W
local C = T.C

local CARD_W = 360
local D -- the dialog

local function Caps(parent, text, size, color)
    local fs = T.Text(parent, "caps", size or 8.5, color or C.dim)
    fs:SetText(text:upper())
    return fs
end

local function Line(parent, key, y, big)
    local k = Caps(parent, key)
    k:SetPoint("TOPLEFT", 18, y)
    local v = T.Text(parent, "mono", big and 16 or 12.5, C.text)
    v:SetPoint("RIGHT", parent, "TOPRIGHT", -18, y - (big and 4 or 5))
    v:SetJustifyH("RIGHT")
    return v, k
end

local function Money(c) return T.Money(c) or "—" end

-- States that wait on the Auction House: their message, and the action button's label, greyed out meanwhile.
local WAITING = {
    info = { "Looking the item up…", "Get exact price" },
    search = { "Checking what's listed…", "Get exact price" },
    quote = { "Asking the Auction House for the exact price…", "Get exact price" },
    buying = { "Buying…", "Buying…" },
    bidding = { "Buying…", "Buying…" },
}

function SR.PaintBuy()
    if not D then return end
    local B = SR.buy
    if B.state == "idle" or not B.id then
        D:Hide()
        return
    end
    D:Show()
    local name, quality, icon = SR.ItemInfo(B.id)
    D.icon:SetTexture(icon or 134400)
    local qr, qg, qb = T.Quality(quality)
    D.iconBox:SetBorder({ qr, qg, qb, 0.55 })
    D.name:SetText(name or ("Item " .. B.id))
    D.name:SetTextColor(qr, qg, qb, 1)
    local have = B.bags .. (B.incoming > 0 and (" + " .. B.incoming .. " on the way") or "")
    D.sub:SetText(("Want %d · have %s"):format(B.want, have))

    local qty, total, top, low = SR.BuyEstimate()
    local s = B.state
    local exact = s == "confirm" or s == "buying"
    local est = (s == "ready" or s == "expired") and "~" or ""
    D.qty:SetText(qty and (tostring(qty) .. (B.plan and ("  (%d auction%s)"):format(#B.plan, #B.plan == 1 and "" or "s") or "")) or "—")
    D.each:SetText(qty and total and qty > 0 and (est .. Money(total / qty)) or "—")
    D.total:SetText(total and (est .. Money(total)) or "—")
    D.totalKey:SetText((exact and "Total, exact" or (s == "plan" or s == "bidding") and "Total, listed" or "Total"):upper())

    -- Message: the state's own words, then the warnings that matter for the money.
    local msg = { WAITING[s] and WAITING[s][1] or B.msg }
    if (s == "ready" or s == "expired") and B.tiers then
        msg[#msg + 1] = "This is from the listings. Next, the Auction House quotes the exact price before you pay."
    end
    if (s == "ready" or s == "expired") and low and top and top > low * 1.5 then
        msg[#msg + 1] = ("Prices climb from %s to %s a unit as the cheap ones run out."):format(Money(low), Money(top))
    end
    if s == "confirm" then
        local p = SR.Prices()[B.id]
        local each = total / math.max(1, qty)
        if p and p.p and each > p.p * 1.5 then
            msg[#msg + 1] = ("That averages %s each; the cheapest listing was %s. Fewer may be cheaper."):format(Money(each), Money(p.p))
        end
        local left = C_AuctionHouse.GetQuoteDurationRemaining and C_AuctionHouse.GetQuoteDurationRemaining()
        if type(left) == "number" and left > 0 then msg[#msg + 1] = ("Price held for %ds."):format(math.ceil(left)) end
    end
    if s == "plan" then
        local a = B.plan[B.step]
        msg[#msg + 1] = ("Sold as whole auctions, one per click. Next: %d for %s."):format(a.q, Money(a.buyout))
        if B.bought > 0 then msg[#msg + 1] = ("Bought %d so far."):format(B.bought) end
    end
    if s == "done" then
        msg[1] = ("Bought %d. If they're not in your bags, they're in your mailbox."):format(B.bought)
    end
    local cost = s == "confirm" and total or s == "plan" and B.plan[B.step].buyout
    local broke = cost and cost > GetMoney()
    if broke then msg[#msg + 1] = T.Code(C.low) .. "You don't have enough gold for this.|r" end
    D.msg:SetText(table.concat(msg, "\n"))

    -- The one action.
    local label, on = nil, true
    if s == "ready" or s == "expired" then label = "Get exact price"
    elseif s == "confirm" then label = "Buy for " .. Money(total)
    elseif s == "plan" then label = #B.plan > 1 and ("Buy %d of %d · %s"):format(B.step, #B.plan, Money(B.plan[B.step].buyout)) or ("Buy for " .. Money(B.plan[1].buyout))
    elseif s == "error" then label = "Try again"
    elseif s == "done" then label = "Done"
    elseif WAITING[s] then label, on = WAITING[s][2], false
    end
    D.action:SetShown(label ~= nil)
    if label then
        D.action:SetText(label)
        D.action:SetEnabledLook(on and not broke)
    end
    D.cancel:SetText((s == "none" or s == "enough") and "Close" or "Cancel")
    D.cancel:SetShown(s ~= "done")
    D.cancel:ClearAllPoints()
    if label then
        D.cancel:SetPoint("RIGHT", D.action, "LEFT", -8, 0)
    else
        D.cancel:SetPoint("BOTTOMRIGHT", -18, 16)
    end
    -- Size the card to the message: 170 above it, a gap, the 32px buttons and 16 below.
    D.card:SetHeight(170 + math.max(15, D.msg:GetStringHeight()) + 18 + 32 + 16)
end

local function Build(parent)
    D = CreateFrame("Frame", "SnackrunBuyDialog", parent)
    D:SetAllPoints(parent)
    D:SetFrameLevel(parent:GetFrameLevel() + 40)
    D:EnableMouse(true) -- the shade swallows clicks meant for the list
    local shade = D:CreateTexture(nil, "BACKGROUND")
    shade:SetAllPoints()
    shade:SetColorTexture(0, 0, 0, 0.55)

    local card = CreateFrame("Frame", nil, D)
    D.card = card
    card:SetSize(CARD_W, 220)
    card:SetPoint("CENTER", 0, 20)
    T.Box(card, 9, C.window, C.borderHover)

    local eyebrow = Caps(card, "Buy", 9, C.accent)
    eyebrow:SetPoint("TOPLEFT", 18, -16)

    local iconFrame = CreateFrame("Frame", nil, card)
    iconFrame:SetSize(36, 36)
    iconFrame:SetPoint("TOPLEFT", 18, -34)
    D.iconBox = T.Box(iconFrame, 5, C.control, C.border, "ARTWORK")
    D.icon = iconFrame:CreateTexture(nil, "ARTWORK", nil, 3)
    D.icon:SetPoint("TOPLEFT", 2, -2)
    D.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    D.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    D.name = T.Text(card, "bold", 14, C.text)
    D.name:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 11, -2)
    D.name:SetPoint("RIGHT", -18, 0)
    D.sub = T.Text(card, "medium", 11, C.dim)
    D.sub:SetPoint("BOTTOMLEFT", iconFrame, "BOTTOMRIGHT", 11, 2)
    D.sub:SetPoint("RIGHT", -18, 0)

    local rule = card:CreateTexture(nil, "BORDER")
    rule:SetColorTexture(T.RGBA(C.line))
    rule:SetHeight(T.Px(card))
    rule:SetPoint("TOPLEFT", 18, -82)
    rule:SetPoint("TOPRIGHT", -18, -82)

    D.qty = Line(card, "Quantity", -96)
    D.each = Line(card, "Each", -118)
    D.total, D.totalKey = Line(card, "Total", -142, true) -- the key says "exact" once the price is quoted

    D.msg = T.Text(card, "medium", 11.5, C.quiet)
    D.msg:SetPoint("TOPLEFT", 18, -170)
    D.msg:SetPoint("RIGHT", -18, 0)
    D.msg:SetWordWrap(true)
    D.msg:SetSpacing(3)

    D.action = W.Button(card, "Buy", { height = 32, style = "strong", onClick = function()
        if SR.buy.state == "done" then SR.CloseBuy() else SR.BuyAction() end
    end })
    D.action:SetPoint("BOTTOMRIGHT", -18, 16)
    D.cancel = W.Button(card, "Cancel", { height = 32, style = "ghost", onClick = function() SR.CloseBuy() end })

    -- The quote countdown ticks in the message.
    local acc = 0
    D:SetScript("OnUpdate", function(_, dt)
        acc = acc + dt
        if acc < 0.5 then return end
        acc = 0
        if SR.buy.state == "confirm" then SR.PaintBuy() end
    end)
    -- Hidden before OnHide is wired: built in the middle of a purchase, it must not cancel that purchase.
    D:Hide()
    D:SetScript("OnHide", function() SR.CloseBuy() end) -- Escape, Cancel, or the panel going away
    tinsert(UISpecialFrames, "SnackrunBuyDialog") -- Escape closes it before the AH
end

SR.Listen("buy", function()
    if not D and SR.panel then Build(SR.panel) end
    SR.PaintBuy()
end)
SR.Listen("names", function() if D and D:IsShown() then SR.PaintBuy() end end)
