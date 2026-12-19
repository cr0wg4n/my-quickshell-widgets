.PHONY: run start stop restart logs

run:      ## foreground, Ctrl+C to quit
	qs -p .

start:    ## background
	qs -d -p .

stop:
	qs kill -p .

restart: stop start

logs:
	qs log -p .
