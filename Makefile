.PHONY: install uninstall check run start stop restart logs

CONF := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)/mystical-widgets/config.json

install:  ## create your config if missing, start the widgets now (safe to run again), print the login-autostart line
	@mkdir -p $(dir $(CONF)) && { [ -e $(CONF) ] || { cp config.example.json $(CONF) && echo "Created $(CONF) (edit it; saved changes apply live)"; }; }
	@qs -n -d -p $(CURDIR) >/dev/null 2>&1 || true # -n skips it if already running
	@echo "Started. To start at login, add this to your Hyprland autostart (see README):"
	@echo '  hl.exec_cmd("sh -c '"'"'sleep 5; exec qs -n -d -p $(CURDIR)'"'"'")'

uninstall: stop  ## stop the widgets, remove your config if you never edited it, delete saved app-time state
	@if [ -e $(CONF) ]; then \
		if cmp -s config.example.json $(CONF); then rm -f $(CONF); rmdir $(dir $(CONF)) 2>/dev/null; echo "Removed unedited $(CONF)"; \
		else echo "Kept $(CONF) (you edited it; delete it yourself if you want)"; fi; fi
	@rm -f $(HOME)/.local/state/quickshell-apptime-*.json
	@echo "Now delete the autostart line from your Hyprland config (see README) and this folder."

check:    ## smoke test (stops running widgets): loads every widget, fails on any QML warning/error
	@qs kill -p . >/dev/null 2>&1 || true
	@d=$$(mktemp -d); mkdir $$d/mystical-widgets; \
	echo '{"enabledWidgets":["clock","stats","appTime","globe"]}' > $$d/mystical-widgets/config.json; \
	out=$$(XDG_CONFIG_HOME=$$d timeout 8 qs -p . 2>&1 | grep -E "WARN|ERROR" | grep -v "built against Qt"); \
	rm -rf $$d; \
	if [ -n "$$out" ]; then echo "$$out"; echo "check: FAILED"; exit 1; else echo "check: ok"; fi

run:      ## foreground, Ctrl+C to quit
	qs -p .

start:    ## background
	qs -d -p .

stop:
	-qs kill -p .

restart: stop start

logs:
	qs log -p .
