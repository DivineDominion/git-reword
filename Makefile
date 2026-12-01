BINDIR ?= $(HOME)/bin

.PHONY: help test install

help:
	@printf '%s\n' \
		'help     List available targets (default)' \
		'test     Run the integration tests in disposable Git repositories' \
		'install  Symlink git-reword into BINDIR (default: ~/bin)'

test:
	sh test/run

install:
	@mkdir -p "$(BINDIR)"
	@if [ "$$(readlink "$(BINDIR)/git-reword")" != "$(CURDIR)/git-reword" ]; then \
		ln -s "$(CURDIR)/git-reword" "$(BINDIR)/"; \
	fi
