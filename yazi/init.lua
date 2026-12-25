require("full-border"):setup()

require("eza-preview"):setup({})

if os.getenv("HX") then
	-- Parent-Current-Preview Ratios
	-- Set custiom ratios when run inside helix
	rt.mgr.ratio = { 1, 4, 5 }
	require("toggle-pane"):entry("min-parent")
end
