.PHONY: install check run start stop restart logs

install:  ## start the widgets now (safe to run again) and print the login-autostart line
	@qs -n -d -p $(CURDIR) >/dev/null 2>&1 || true # -n skips it if already running
	@echo "Started. To start at login, add this to your Hyprland autostart (see README):"
	@echo '  hl.exec_cmd("sh -c '"'"'sleep 5; exec qs -n -d -p $(CURDIR)'"'"'")'

check:    ## smoke test (stops running widgets): loads all three widgets, fails on any QML warning/error
	@qs kill -p . >/dev/null 2>&1 || true
	@d=$$(mktemp -d); mkdir $$d/mystical-widgets; \
	echo '{"enabledWidgets":["clock","stats","appTime"]}' > $$d/mystical-widgets/config.json; \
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
