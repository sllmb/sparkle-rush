--[[
	Signal (version minimaliste)
	Permet aux services de communiquer sans se référencer directement entre eux.
	Usage :
		local signal = Signal.new()
		local connection = signal:Connect(function(...) ... end)
		signal:Fire(...)
		connection:Disconnect()
]]

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _handlers = {} }, Signal)
end

function Signal:Connect(fn)
	local handler = { fn = fn }
	table.insert(self._handlers, handler)

	local connection = {}
	function connection.Disconnect()
		for i, h in ipairs(self._handlers) do
			if h == handler then
				table.remove(self._handlers, i)
				break
			end
		end
	end

	return connection
end

function Signal:Fire(...)
	for _, handler in ipairs(self._handlers) do
		task.spawn(handler.fn, ...)
	end
end

return Signal
