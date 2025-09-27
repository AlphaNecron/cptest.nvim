local M = {}
local volt = require("volt")
local voltstate = require("volt.state")
local api = vim.api
local utils = require("cptest.utils")

local state = require("cptest.state")

state.ns = api.nvim_create_namespace("CPTest")
state.results_ns = api.nvim_create_namespace("CPTest_Results")
state.err_ns = api.nvim_create_namespace("CPTest_Error")
state.input_ns = api.nvim_create_namespace("CPTest_Input")
state.output_ns = api.nvim_create_namespace("CPTest_Output")
state.answer_ns = api.nvim_create_namespace("CPTest_Answer")

M.setup = function(opts)
	state.config = vim.tbl_deep_extend("force", state.config, opts or {})
end

M.get_command = function()
	local t = state.config.file_types[vim.bo.filetype]
	if t ~= nil then
		return t.compile() .. " && " .. t.exec()
	end
end

M.get_compile_command = function()
	local t = state.config.file_types[vim.bo.filetype]
	if t ~= nil then
		return t.compile()
	end
end

M.get_exec_command = function()
	local t = state.config.file_types[vim.bo.filetype]
	if t ~= nil then
		return t.exec()
	end
end

M.open = function(win_opts)
	local w_opts = vim.tbl_extend("force", {
		relative = "win",
		height = state.h,
		width = state.w,
		style = "minimal",
		border = "single",
		zindex = 100,
		col = vim.o.columns / 2 - state.w / 2,
		row = vim.o.lines / 2 - state.h / 2,
		title = { { "Results", "ExBlack3bg" } },
		title_pos = "center",
	}, win_opts or {})

	local nsmp = utils.rev_table(api.nvim_get_namespaces())

	--- @param ns integer
	--- @param win_opts vim.api.keyset.win_config
	local function render(ns, win_opts)
		key = nsmp[ns]
		state.w_bufs[key] = api.nvim_create_buf(false, true)
		vim.bo[state.w_bufs[key]].buftype = "prompt"
		state.wins[key] = api.nvim_open_win(state.w_bufs[key], true, win_opts)
		api.nvim_set_option_value("modifiable", false, {
			buf = state.w_bufs[key],
		})
		volt.gen_data({})
	end

	local function open_buf(title, modifiable)
		if state.bufs[title] == nil or not api.nvim_buf_is_loaded(state.bufs[title]) then
			state.bufs[title] = api.nvim_create_buf(true, true)
		end
		api.nvim_buf_set_name(state.bufs[title], title)
		if not modifiable then
			api.nvim_set_option_value("modifiable", false, {
				buf = state.bufs[title],
			})
		end
	end

	render(state.results_ns, w_opts)
	open_buf("stdin", false)
	open_buf("stdout", false)
	open_buf("stderr", false)
	open_buf("expected output", false)
end

return M
