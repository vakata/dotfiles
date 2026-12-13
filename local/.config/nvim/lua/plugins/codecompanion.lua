local function hermes_adapter(profile)
    return function()
        return require("codecompanion.adapters").extend("opencode", {
            name = "hermes_" .. profile,
            formatted_name = "Hermes (" .. profile .. ")",
            commands = {
                default = {
                    "hermes", "-p", profile, "acp"
                },
            },
        })
    end
end

return {
    "olimorris/codecompanion.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
    },
    opts = {
        log_level = "TRACE",
        adapters = {
            acp = {
                hermes = hermes_adapter("default"),
                hermes_work = hermes_adapter("work"),
            },
        },
        display = {
            chat = {
                window = {
                    layout = "float",
                    width = 0.90,
                    height = 0.75,
                    border = "rounded",
                    buflisted = false,
                    sticky = false,
                },
            },
        },
        interactions = {
            chat = {
                adapter = "hermes_work",
            },
        },
    },
}
