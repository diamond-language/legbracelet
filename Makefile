# d6 and facet come from PATH unless DIAMOND_BIN and FACET_BIN name them.
DIAMOND_BIN ?= d6
FACET_BIN ?= facet
export DIAMOND_BIN FACET_BIN

CUTS := $(patsubst %/Cutfile,%,$(wildcard */Cutfile))

.PHONY: test $(addprefix test-,$(CUTS))
test: $(addprefix test-,$(CUTS))

$(addprefix test-,$(CUTS)): test-%:
	bash $*/test.sh
