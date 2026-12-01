BINDIR ?= $(HOME)/bin

.PHONY: install
install:
	@mkdir -p "$(BINDIR)"
	@if [ "$$(readlink "$(BINDIR)/git-reword")" != "$(CURDIR)/git-reword" ]; then \
		ln -s "$(CURDIR)/git-reword" "$(BINDIR)/"; \
	fi
