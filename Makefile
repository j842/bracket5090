# Parametric GPU mount — build + verify pipeline
SCAD    := cad/gpu_mount.scad
PARTS   := bracket_end far_end clamp
STLS    := $(addprefix stl/,$(addsuffix .stl,$(PARTS)))

.PHONY: all build test verify clean preview

all: build

build: $(STLS)

stl/%.stl: $(SCAD)
	@mkdir -p stl
	openscad -D 'part="$*"' -o $@ $(SCAD)

# Full gate: regenerate every STL, assert manifold + fits A1 Mini build volume.
test verify:
	bash scripts/build.sh

preview: $(SCAD)
	openscad -D 'part="assembly"' --imgsize=1000,750 \
	  --camera=180,20,60,55,0,20,900 -o preview_assembly.png $(SCAD)

clean:
	rm -f stl/*.stl preview_*.png
