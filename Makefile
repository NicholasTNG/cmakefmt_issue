FMT_CONFIGS=$(wildcard .cmakefmt*.yaml)
FMT_EXE ?= $(shell which cmakefmt 2>/dev/null)
LISTS_TXT = $(wildcard CMakeLists*.txt)
VARIANTS = $(patsubst CMakeLists%.txt,%,$(LISTS_TXT))
TARGETS = $(foreach suffix,$(VARIANTS), $(patsubst .cmakefmt_%.yaml,%$(suffix).diff,$(FMT_CONFIGS)))

$(if $(strip $(FMT_EXE)),:,$(error Could not find cmakefmt, please set FMT_EXE environment variable))

.PHONY: all
all: $(TARGETS)

define Template
%$(1).diff: .cmakefmt_%.yaml CMakeLists$(1).txt
	$$(FMT_EXE) --config-file $$< --diff CMakeLists$(1).txt > $$@
endef

$(foreach suffix,$(VARIANTS),$(eval $(call Template,$(suffix))))


.PHONY: clean
clean:
	rm -f *.diff
