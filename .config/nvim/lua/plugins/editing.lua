return {
  -- Auto close brackets and quotes: ( ) [ ] { } " ' `
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      check_ts = true,
    },
  },

  -- Add/change/delete surrounding pairs: ysiw" / cs"' / ds"
  { "kylechui/nvim-surround", version = "*", event = "VeryLazy", opts = {} },

	-- Auto close HTML/JSX tags
	{
		"windwp/nvim-ts-autotag",
		event = "VeryLazy",
		opts = {
			opts = {
				enable_close = true,
				enable_rename = true,
				enable_close_on_slash = false,
			},
		},
	},
}
