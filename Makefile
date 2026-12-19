.PHONY: install uninstall check run start stop restart logs

NAME := mystical-widgets
DEST := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)/quickshell/$(NAME)

install:  ## safe to run repeatedly; links into ~/.config/quickshell and starts the widgets
	@mkdir -p $(dir $(DEST))
	@if [ -e "$(DEST)" ] && [ ! -L "$(DEST)" ]; then \
		echo "$(DEST) exists and is not a symlink; move it away first" >&2; exit 1; fi
	@ln -sfn $(CURDIR) $(DEST)
	@echo "Installed: $(DEST) -> $(CURDIR)"
	@qs -n -d -c $(NAME) >/dev/null 2>&1 || true # start now; -n skips it if already running
	@echo "Autostart: add to hl.on(\"hyprland.start\", ...):  hl.exec_cmd(\"qs -n -d -c $(NAME)\")"

uninstall:
	@if [ -L "$(DEST)" ]; then rm "$(DEST)" && echo "Removed $(DEST)"; else echo "Nothing to remove"; fi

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
