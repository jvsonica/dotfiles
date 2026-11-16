return {
    "folke/noice.nvim",
    opts = {
        cmdline = {
            view = "cmdline_popup",
            format = {
                filter = false,
            },
        },
        routes = {
            {
                filter = { event = "msg_show", cmdline = "^:! " },
                view = "cmdline_output",
            },
        },
    },
}
