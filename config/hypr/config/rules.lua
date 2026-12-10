-- ── Global rules (first, so specific rules below can override them) ──────────
hl.window_rule({
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

-- ── Tags ──────────────────────────────────────────────────────────────────────
hl.window_rule({
	match = { tag = "floating-window" },
	float = true,
	center = true,
	size = { 900, 650 },
})

hl.window_rule({
	match = {
		class = "^(btop|blueberry\\.py|wlctl|bluetui|Wiremix|org\\.gnome\\.NautilusPreviewer|com\\.gabm\\.satty|Omarchy|About|TUI\\.float)$",
	},
	tag = "+floating-window",
})

hl.window_rule({
	match = {
		class = "^(xdg-desktop-portal-gtk|sublime_text|DesktopEditors|org\\.gnome\\.Nautilus)$",
		title = "^(Open.*Files?|Open Folder|Save.*Files?|Save.*As|Save|All Files)",
	},
	tag = "+floating-window",
})

-- ── Focus behavior ─────────────────────────────────────────────────────────────
-- Only affects X11 rofi; rofi-wayland is a layer surface and ignores window rules.
hl.window_rule({
	match = { class = "^(Rofi)$" },
	stay_focused = true,
	focus_on_activate = true,
})

-- ── Workspace assignments ──────────────────────────────────────────────────────
hl.window_rule({
	match = { class = "^(firefox|org\\.mozilla\\.firefox)$" },
	workspace = "1",
})

hl.window_rule({
	match = { class = "(?i)^(thunar|org\\.kde\\.dolphin|org\\.gnome\\.Nautilus)$" },
	workspace = "5",
})

-- Office suites
hl.window_rule({
	match = { class = "(?i)^(libreoffice.*|soffice|onlyoffice.*|desktopeditors|wps|et|wpp)$" },
	workspace = "6",
})

-- PDF / document viewers & annotation
hl.window_rule({
	match = {
		class = "(?i)^(org\\.pwmt\\.zathura|zathura|org\\.kde\\.okular|org\\.gnome\\.(evince|papers)|com\\.github\\.xournalpp\\.xournalpp)$",
	},
	workspace = "6",
})

hl.window_rule({
	match = { class = "(?i)^.*(obsidian|logseq).*$" },
	workspace = "7",
})

hl.window_rule({
	match = { class = "^(org\\.gnome\\.Evolution|outlook-for-linux)$" },
	workspace = "8",
})

hl.window_rule({
	match = { class = "(?i)^.*(teams).*$" },
	workspace = "9",
})

-- Screen share active window
hl.window_rule({
	match = { class = "(?i)^.*(teams).*$", title = "(?i).*(shared).*$" },
	float = true,
	size = { 1000, 500 },
})

-- xdph screen-share picker: otherwise spawns at global 0,0 (off-screen on home layout)
hl.window_rule({
	match = { class = "^(hyprland-share-picker)$" },
	float = true,
	center = true,
})

-- Spotify sets its class after mapping, so this rule usually misses it.
-- Launch it as: exec [workspace 10 silent] spotify
hl.window_rule({
	match = { class = "(?i)^.*(spotify|tidal|signal).*$" },
	workspace = "10",
})

-- ── Common modal dialogs (float) ───────────────────────────────────────────────
hl.window_rule({
	match = { title = "^(Open|Choose Files|Save As|Confirm to replace files|File Operation Progress)$" },
	float = true,
})

hl.window_rule({
	match = { class = "^(google-chrome)$", title = "^(Open File)$" },
	float = true,
})

-- ── Floating + centered dialogs ────────────────────────────────────────────────
hl.window_rule({
	match = { class = "^(nm-openconnect-auth-dialog)$" },
	float = true,
	center = true,
})

hl.window_rule({
	match = { class = "^(org\\.kde\\.kcalc|org\\.gnome\\.Calculator)$" },
	float = true,
	center = true,
})

-- Matches all Nextcloud windows, incl. settings. To only trap focus on the
-- login popup, add a title match (check it with `hyprctl clients`).
hl.window_rule({
	match = { class = "(?i)^.*nextcloud.*$" },
	float = true,
	center = true,
	stay_focused = true,
	pin = true,
})

hl.window_rule({
	match = { class = "^(evolution-alarm-notify)$" },
	float = true,
	center = true,
})

-- bluetui is handled by the floating-window tag
hl.window_rule({
	match = { class = "^(blueman-manager)$" },
	float = true,
	center = true,
})

-- ── impala (not tagged; own size) ────────────────────────────────────────────
hl.window_rule({
	match = { class = "(?i)^(impala)$" },
	float = true,
	center = true,
	size = { 950, 600 },
})

-- ── KiCad ─────────────────────────────────────────────────────────────────────
hl.window_rule({
	match = { class = "^(KiCad)$" },
	workspace = "3",
})

hl.window_rule({
	match = { class = "^(KiCad)$", title = "^.*Properties.*$" },
	float = true,
})

-- ── FreeCAD (after the global rule, so activatefocus suppression sticks) ─────
hl.window_rule({
	match = { class = "^(FreeCAD)$" },
	suppress_event = "maximize activatefocus",
	no_initial_focus = true,
	stay_focused = false,
})

hl.window_rule({
	match = { class = "^(FreeCAD)$", title = "^.*Preferences.*$" },
	float = true,
	no_initial_focus = true,
})

-- ── hyprland-run ──────────────────────────────────────────────────────────────
hl.window_rule({
	match = { class = "^(hyprland-run)$" },
	float = true,
	move = "20 monitor_h-120",
})
