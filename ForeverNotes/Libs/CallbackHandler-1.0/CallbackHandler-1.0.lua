--[[ $Id: CallbackHandler-1.0.lua 1296 2022-11-04 18:13:35Z nevcairiel $ ]]
local MAJOR, MINOR = "CallbackHandler-1.0", 8
local CallbackHandler = LibStub:NewLibrary(MAJOR, MINOR)

if not CallbackHandler then return end -- No upgrade needed

local meta = {__index = function(tbl, key) tbl[key] = {} return tbl[key] end}

-- Lua APIs
local tconcat = table.concat
local assert, error, loadstring = assert, error, loadstring
local setmetatable, rawset, rawget = setmetatable, rawset, rawget
local next, select, pairs, type, tostring = next, select, pairs, type, tostring

-- Global vars/functions that we don't upvalue since they might get hooked, or upgraded
-- List them here for Mikk's FindGlobals script
-- GLOBALS: geterrorhandler

local xpcall = xpcall

local function errorhandler(err)
	return geterrorhandler()(err)
end

local function Dispatch(handlers, ...)
	local index, method = next(handlers)
	if not method then return end
	repeat
		xpcall(method, errorhandler, ...)
		index, method = next(handlers, index)
	until not method
end

--------------------------------------------------------------------------
-- CallbackHandler:New
--
--   target            - target object to embed CallbackHandler in
--   RegisterName      - name of the callback registration function, default "RegisterCallback"
--   UnregisterName    - name of the callback unregistration function, default "UnregisterCallback"
--   UnregisterAllName - name of the function to unregister all callbacks, default "UnregisterAllCallbacks"
--
-- returns the created object
function CallbackHandler:New(target, RegisterName, UnregisterName, UnregisterAllName)

	RegisterName = RegisterName or "RegisterCallback"
	UnregisterName = UnregisterName or "UnregisterCallback"
	if UnregisterAllName==nil then	-- false is used to disable "UnregisterAllCallbacks"
		UnregisterAllName = "UnregisterAllCallbacks"
	end

	-- we declare all objects and methods as locals first for speed, and then set them on target
	local events = setmetatable({}, meta)
	local recurse = 0
	local OnUnused = nil

	-- container of functions to execute on next Fire()
	local queues = {}

	-- if we're recursively fired, we save the events to fire after the outer loop finishes
	local function Fire(self, eventname, ...)
		if not rawget(events, eventname) or not next(events[eventname]) then return end
		if recurse > 0 then
			local newq = {}
			for i = 1, select("#", ...) do
				newq[i] = select(i, ...)
			end
			newq.n = select("#", ...)
			queues[#queues + 1] = {eventname, newq}
			return
		end
		recurse = recurse + 1
		Dispatch(events[eventname], eventname, ...)
		recurse = recurse - 1
		if recurse == 0 and #queues > 0 then
			local q = table.remove(queues, 1)
			Fire(self, q[1], unpack(q[2], 1, q[2].n))
		end
	end

	-- Registration of a callback, handles:
	--   self["RegisterCallback"](self, "eventname", method, ...): self is implicit
	--   self["RegisterCallback"]("eventname", method, ...): self is explicit
	target[RegisterName] = function(self, eventname, method, ... --[[actually just a single arg]])
		if type(eventname) ~= "string" then
			error("Usage: "..RegisterName.."(eventname, method[, arg]): 'eventname' - string expected.", 2)
		end

		method = method or eventname

		local first = not rawget(events, eventname) or not next(events[eventname])	-- test for duplicate before registering

		if type(method) ~= "string" and type(method) ~= "function" then
			error("Usage: "..RegisterName.."(\"eventname\", \"methodname\"): 'methodname' - string or function expected.", 2)
		end

		local regfunc

		if type(method) == "string" then
			-- self["method"] calling style
			if type(self) ~= "table" then
				error("Usage: "..RegisterName.."(\"eventname\", \"methodname\"): self was not a table?", 2)
			elseif self==target then
				error("Usage: "..RegisterName.."(\"eventname\", \"methodname\"): do not use Library:"..RegisterName.."(), use your own 'self'", 2)
			elseif type(self[method]) ~= "function" then
				error("Usage: "..RegisterName.."(\"eventname\", \"methodname\"): 'methodname' - method '"..tostring(method).."' on self not found.", 2)
			end

			if select("#",...)>=1 then	-- this is not the same as testing for arg==nil!
				local arg=select(1,...)
				regfunc = function(...) self[method](self,arg,...) end
			else
				regfunc = function(...) self[method](self,...) end
			end
		else
			-- function ref with self=object or self="addonId" or self=thread
			if type(self)~="table" and type(self)~="string" and type(self)~="thread" then
				error("Usage: "..RegisterName.."(self or \"addonId\", eventname, method): 'self or \"addonId\"' - string or table expected.", 2)
			end

			if select("#",...)>=1 then	-- this is not the same as testing for arg==nil!
				local arg=select(1,...)
				regfunc = function(...) method(arg,...) end
			else
				regfunc = method
			end
		end


		if events[eventname][self] or first then
			events[eventname][self] = regfunc
			if target.OnUsed and first then
				target.OnUsed(target, target, eventname)
			end
		else
			events[eventname][self] = regfunc
		end
	end

	-- Unregister a callback
	target[UnregisterName] = function(self, eventname)
		if not self or self==target then
			error("Usage: "..UnregisterName.."(eventname): bad 'self'", 2)
		end
		if type(eventname) ~= "string" then
			error("Usage: "..UnregisterName.."(eventname): 'eventname' - string expected.", 2)
		end
		if rawget(events, eventname) and events[eventname][self] then
			events[eventname][self] = nil
			-- Fire OnUnused callback?
			if target.OnUnused and not next(events[eventname]) then
				target.OnUnused(target, target, eventname)
			end
		end
	end

	-- OPTIONAL: Unregister all callbacks for given self/addonId
	if UnregisterAllName then
		target[UnregisterAllName] = function(...)
			if select("#",...)<1 then
				error("Usage: "..UnregisterAllName.."([whatFor]): missing 'self' or \"addonId\" to unregister events for.", 2)
			end
			if select("#",...)==1 and ...==target then
				error("Usage: "..UnregisterAllName.."([whatFor]): supply a meaningful 'self' or \"addonId\"", 2)
			end


			for i=1,select("#",...) do
				local self = select(i,...)
				if rawget(events, self) then
					for eventname, callbacks in pairs(events) do
						if callbacks[self] then
							callbacks[self] = nil
							-- Fire OnUnused callback?
							if target.OnUnused and not next(callbacks) then
								target.OnUnused(target, target, eventname)
							end
						end
					end
				end
				for eventname, callbacks in pairs(events) do
					if callbacks[self] then
						callbacks[self] = nil
						-- Fire OnUnused callback?
						if target.OnUnused and not next(callbacks) then
							target.OnUnused(target, target, eventname)
						end
					end
				end
			end
		end
	end

	return Fire
end


-- CallbackHandler does not embed itself into any object
local function Embed(target)
	error("Cannot embed CallbackHandler-1.0 into an object", 2)
end
