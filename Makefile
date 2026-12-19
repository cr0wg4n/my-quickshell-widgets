.PHONY: install uninstall run start stop restart logs

NAME := mystical-widgets
DEST := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)/quickshell/$(NAME)

install:  ## link into ~/.config/quickshell so `qs -c mystical-widgets` works
	mkdir -p $(dir $(DEST))
	ln -sfn $(CURDIR) $(DEST)
	@echo "Installed: $(DEST)"
	@echo "Autostart: add to hl.on(\"hyprland.start\", ...):  hl.exec_cmd(\"qs -n -d -c $(NAME)\")"

uninstall:
	rm -f $(DEST)


run:      ## foreground, Ctrl+C to quit
	qs -p .

start:    ## background
	qs -d -p .

stop:
	qs kill -p .

restart: stop start

logs:
	qs log -p .
