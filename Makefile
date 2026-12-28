# Usage: make FILE=model.scad [PART=top]
sources := $(wildcard *.scad)
ifeq ($(strip $(FILE)),)
$(error Specify a model, e.g. make FILE=toiletries_shelf.scad. Available: $(sources))
endif
ifneq ($(words $(FILE)),1)
$(error Select one .scad file at a time)
endif
ifeq ($(filter $(sources),$(FILE)),)
$(error Unknown model. Available: $(sources))
endif

model := $(basename $(FILE))
# Read printable parts from the OpenSCAD Customizer list, excluding assembly.
parts := $(filter-out assembly,$(shell sed -n 's|^[[:space:]]*part[[:space:]]*=.*//[[:space:]]*\[\([^]]*\)\].*|\1|p' "$(FILE)" | tr ',' ' '))

.PHONY: all
.DELETE_ON_ERROR:
ifdef PART
ifneq ($(filter $(parts),$(PART)),$(PART))
$(error Invalid PART for $(FILE). Available: $(parts))
endif
endif

ifneq ($(parts),)
all: $(addprefix build/$(model)/,$(addsuffix .stl,$(if $(PART),$(PART),$(parts))))

build/$(model)/%.stl: $(FILE) Makefile
	mkdir -p "$(@D)"
	openscad -o "$@" -D 'part="$*"' "$<"
else
all: build/$(model).stl

build/$(model).stl: $(FILE) Makefile
	mkdir -p "$(@D)"
	openscad -o "$@" "$<"
endif
