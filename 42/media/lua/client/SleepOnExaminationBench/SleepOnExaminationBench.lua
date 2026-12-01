require "ISUI/ISWorldObjectContextMenu"

-- Examination benches are vanilla beds, but their Patient Chair name
-- is rejected by the native chair check unless Patient is an exception.
local goodList = ISWorldObjectContextMenu.chairCheckList.goodList
for _, group in ipairs(goodList) do
    if group == "Patient" then return end
end
table.insert(goodList, "Patient")
