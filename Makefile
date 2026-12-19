.PHONY: install uninstall run start stop restart logs

NAME := mystical-widgets
DEST := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)/quickshell/$(NAME)

install:  ## safe to run repeatedly; links into ~/.config/quickshell
	@mkdir -p $(dir $(DEST))
	@if [ -e "$(DEST)" ] && [ ! -L "$(DEST)" ]; then \
		echo "$(DEST) exists and is not a symlink; move it away first" >&2; exit 1; fi
	@ln -sfn $(CURDIR) $(DEST)
	@echo "Installed: $(DEST) -> $(CURDIR)"
	@echo "Autostart: add to hl.on(\"hyprland.start\", ...):  hl.exec_cmd(\"qs -n -d -c $(NAME)\")"

uninstall:
	@if [ -L "$(DEST)" ]; then rm "$(DEST)" && echo "Removed $(DEST)"; else echo "Nothing to remove"; fi

run:      ## foreground, Ctrl+C to quit
	qs -p .

start:    ## background
	qs -d -p .

stop:
	-qs kill -p .

restart: stop start

logs:
	qs log -p .
