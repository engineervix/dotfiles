-- Like `copy`, but writes $HOME as ~. Usage: plugin tilde-copy -- path|dirpath|filename|name_without_ext
local targets = ya.sync(function(_, what)
	local out = {}
	local function add(url)
		local s
		if what == "dirpath" then
			local p = url.parent
			if not p then return end
			s = tostring(p)
		elseif what == "filename" then
			s = url.name or ""
		elseif what == "name_without_ext" then
			s = url.stem or ""
		else
			s = tostring(url)
		end
		out[#out + 1] = s
	end
	for _, f in pairs(cx.active.selected) do add(f.url) end
	if #out == 0 and cx.active.current.hovered then add(cx.active.current.hovered.url) end
	-- same as the built-in: empty directory still copies the cwd for dirpath
	if #out == 0 and what == "dirpath" then out[1] = tostring(cx.active.current.cwd) end
	return out
end)

return {
	entry = function(_, job)
		local home = os.getenv("HOME") or ""
		local list = targets(job.args[1] or "path")
		for i, s in ipairs(list) do
			if home == "" then
				break
			elseif s == home then
				list[i] = "~"
			elseif s:sub(1, #home + 1) == home .. "/" then
				list[i] = "~" .. s:sub(#home + 1)
			end
		end
		ya.clipboard(table.concat(list, "\n"))
	end,
}
