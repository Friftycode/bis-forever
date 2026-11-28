local _, ns = ...

local Events = {}
ns.Events = Events

local frame = CreateFrame("Frame")
local handlers = {}
local callbacks = {}

frame:SetScript("OnEvent", function(_, event, ...)
	local list = handlers[event]
	if not list then return end
	for i = 1, #list do list[i](event, ...) end
end)

function Events.On(event, fn)
	if not handlers[event] then
		if not pcall(frame.RegisterEvent, frame, event) then return false end
		handlers[event] = {}
	end
	table.insert(handlers[event], fn)
	return true
end

function Events.Off(event)
	handlers[event] = nil
	frame:UnregisterEvent(event)
end

function Events.Listen(name, fn)
	callbacks[name] = callbacks[name] or {}
	table.insert(callbacks[name], fn)
end

function Events.Fire(name, ...)
	local list = callbacks[name]
	if not list then return end
	for i = 1, #list do list[i](...) end
end
