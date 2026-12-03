--!strict
--[[
    Signal.luau
    Lightweight typed event signal for internal server/client module communication.
]]

export type Connection = {
    Disconnect: (self: Connection) -> (),
    Connected: boolean,
}

export type Signal<T...> = {
    Connect: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
    Once: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
    Fire: (self: Signal<T...>, T...) -> (),
    Destroy: (self: Signal<T...>) -> (),
}

local Signal = {}
Signal.__index = Signal

function Signal.new<T...>(): Signal<T...>
    local self = setmetatable({
        _listeners = {} :: { [number]: (T...) -> () },
        _nextId = 1,
    }, Signal)
    return (self :: unknown) :: Signal<T...>
end

function Signal:Connect<T...>(fn: (T...) -> ()): Connection
    local id = self._nextId
    self._nextId += 1
    self._listeners[id] = fn

    local conn: Connection = {
        Connected = true,
        Disconnect = function(connSelf: Connection)
            if connSelf.Connected then
                connSelf.Connected = false
                self._listeners[id] = nil
            end
        end,
    }
    return conn
end

function Signal:Once<T...>(fn: (T...) -> ()): Connection
    local conn: Connection
    conn = self:Connect(function(...)
        conn:Disconnect()
        fn(...)
    end)
    return conn
end

function Signal:Fire<T...>(...: T...)
    local snapshot = {}
    for _, fn in pairs(self._listeners) do
        table.insert(snapshot, fn)
    end
    for _, fn in ipairs(snapshot) do
        task.spawn(fn, ...)
    end
end

function Signal:Destroy()
    table.clear(self._listeners)
end

return Signal
