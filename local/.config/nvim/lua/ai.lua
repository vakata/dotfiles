
local M = {}

local uv = vim.uv or vim.loop
local chats = {}

local state_dir = vim.fn.stdpath("state") .. "/ai"
local state_file = state_dir .. "/projects.json"

local function workspace()
    local cwd = vim.fn.getcwd(-1, -1)
    return uv.fs_realpath(cwd) or cwd
end

local function read_state()
    if vim.fn.filereadable(state_file) == 0 then
        return {}
    end

    local ok, data = pcall(
        vim.json.decode,
        table.concat(vim.fn.readfile(state_file), "\n")
    )

    return ok and type(data) == "table" and data or {}
end

local function write_state(state)
    vim.fn.mkdir(state_dir, "p")
    vim.fn.writefile({
        vim.json.encode(state)
    }, state_file)
end

local function profile()
    local entry = read_state()[workspace()] or {}
    return entry.profile or "default"
end


local function adapter()
    return profile() == "default"
        and "hermes"
        or "hermes_work"
end

local function current_chat()
    local chat = chats[workspace()]

    if chat and vim.api.nvim_buf_is_valid(chat.bufnr) then
        return chat
    end

    chats[workspace()] = nil
end

local function create_chat()
    local chat = require("codecompanion").chat({
        params = {
            adapter = adapter(),
        },
        window_opts = {
            layout = "float",
            width = 0.85,
            height = 0.85,
        },
        stop_context_insertion = true,
    })

    if chat then
        chats[workspace()] = chat
    end

    return chat
end

local function slash(chat, command)
    local module = require(
        "codecompanion.interactions.chat.slash_commands.builtin."
        .. command
    )

    module.new({
        Chat = chat,
        config = { opts = {} },
        context = chat.buffer_context,
    }):execute()
end

function M.detach()
    local chat = current_chat()

    if chat and chat.ui:is_visible() then
        chat.ui:hide()
    end
end

local function when_ready(chat, callback)
    local root = workspace()
    local prof = profile()
    local attempts = 0

    local function check()
        if root ~= workspace()
            or prof ~= profile()
            or not vim.api.nvim_buf_is_valid(chat.bufnr)
        then
            return
        end

        local conn = chat.acp_connection

        if conn and conn:is_ready() then
            callback(conn)
            return
        end

        attempts = attempts + 1

        if attempts < 100 then
            vim.defer_fn(check, 100)
        else
            vim.notify(
                "Hermes ACP connection not ready",
                vim.log.levels.ERROR
            )
        end
    end

    vim.schedule(check)
end

function M.open()
    local chat = current_chat()

    if chat then
        require("codecompanion").restore(chat.bufnr)
        return chat
    end

    return create_chat()
end

function M.toggle()
    local chat = current_chat()

    if chat and chat.ui:is_visible() then
        chat.ui:hide()
        return
    end

    M.open()
end

function M.new()
    M.detach()
    return create_chat()
end

function M.resume()
    local chat = M.new()

    if chat then
        when_ready(chat, function()
            slash(chat, "resume")
        end)
    end
end

function M.model()
    local chat = M.open()

    if chat then
        when_ready(chat, function()
            slash(chat, "acp_session_options")
        end)
    end
end

function M.profile()
    local root = workspace()

    vim.ui.select(
        { "default", "work" },
        {
            prompt = "Hermes profile: " .. profile(),
        },
        function(selected)
            if not selected then
                return
            end

            if root ~= workspace() then
                return
            end

            M.detach()
            chats[root] = nil

            local state = read_state()
            state[root] = state[root] or {}
            state[root].profile = selected
            write_state(state)

            vim.notify("Hermes profile: " .. selected)
        end
    )
end

function M.info()
    local chat = current_chat()

    vim.print({
        workspace = workspace(),
        profile = profile(),
        adapter = adapter(),
        session = chat
            and chat.acp_connection
            and chat.acp_connection.session_id
            or nil,
    })
end

local function editor_context()
    local buf = vim.api.nvim_get_current_buf()

    if vim.bo[buf].buftype ~= "" then
        return nil
    end

    local path = vim.api.nvim_buf_get_name(buf)

    if path == "" then
        return nil
    end

    local cursor = vim.api.nvim_win_get_cursor(0)
    local mode = vim.fn.mode()
    local ft = vim.bo[buf].filetype

    local context = {
        "Current editor file: " .. path,
        "Cursor line: " .. cursor[1],
        "Filetype: " .. ft,
    }

    -- Capture an active visual selection
    if mode == "v" or mode == "V" or mode == "\22" then
        local first = vim.fn.getpos("v")
        local last = vim.fn.getpos(".")

        local lines = vim.fn.getregion(first, last, {
            type = mode,
        })

        context[#context + 1] = string.format(
            "Selected lines: %d-%d",
            math.min(first[2], last[2]),
            math.max(first[2], last[2])
        )

        context[#context + 1] =
            "```" .. ft .. "\n"
            .. table.concat(lines, "\n")
            .. "\n```"

    elseif vim.bo[buf].modified then
        -- The agent cannot reliably read unsaved edits from disk
        context[#context + 1] =
            "Buffer contains unsaved changes:"

        context[#context + 1] =
            "```" .. ft .. "\n"
            .. table.concat(
                vim.api.nvim_buf_get_lines(buf, 0, -1, false),
                "\n"
            )
            .. "\n```"
    end

    return table.concat(context, "\n")
end

function M.ask()
    -- Capture context BEFORE opening the float
    local context = editor_context()

    local mode = vim.fn.mode()

    if mode == "v" or mode == "V" or mode == "\22" then
        vim.cmd("normal! " .. string.char(27))
    end

    local chat = M.open()

    if chat and context then
        chat.prompt:add({
            content = context .. "\n\n",
        })
    end

    return chat
end

return M

