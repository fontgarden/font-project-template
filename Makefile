# The core commands for this project. Run `make` or `make help` for the list.
#
# Most targets run one command for fgtools (https://github.com/fontgarden/fgtools),
# the shared tools of Font.Garden projects. `.venv/bin/fgtools --help` lists
# every command, and `.venv/bin/fgtools <command> --help` lists its options.
# Make handles build dependencies and project entry points. Shared font
# operations live in fgtools.
#
# Each target has a comment above it: the first line is the command, and the
# lines after it say what it does. A line `##@ Title` starts a section of
# `make help`, and the text after `##` on the line of a target is its
# description there.

PYTHON = .venv/bin/python
FGTOOLS = .venv/bin/fgtools
# The revision that diff, check-changes and render compare with:
# make diff BASE=<revision>
BASE = main
# A target that says "Build, then" builds the fonts first. NO_BUILD=1 skips
# the build and uses the fonts that are in fonts/: make test NO_BUILD=1
BUILD = $(if $(NO_BUILD),,build)
X_ANIMATIONS = $(wildcard documentation/media/x/animations/*.rs)

##@ Help

# make help
# Prints each target that has a `## description`, under the `##@` section
# titles, then the note on NO_BUILD. It is the first target, so `make` alone
# runs it.
help: ## Print this list
	@awk -F ':.*## ' '/^##@ / {printf "\n%s\n", substr($$0, 5)} /^[a-z-]+:.*## / {printf "  make %-18s %s\n", $$1, $$2}' Makefile
	@echo
	@echo 'A target that says "Build, then" skips the build with NO_BUILD=1, for example: make test NO_BUILD=1'

##@ Setup

# make setup
# Installs every tool of the project, Python and Rust, at its pinned version
# into .venv/. Nothing is installed outside the project, so each project can
# use other versions.
#   Python: fgtools and gftools, from requirements.txt
#   Rust:   fontc and Fontspector, downloaded release binaries in .venv/bin/
#           DesignBot, which Cargo compiles from the commit that fgtools pins
#           into .venv/bin/. The first compile takes about two minutes and
#           needs the `cargo` command (https://rustup.rs).
# Setup names ffmpeg and Runebender if they are missing; they are installed
# once for the computer. Run it again after a change of requirements.txt.
setup: ## Install the pinned Python and Rust tools of the project into .venv/
	python3 -m venv .venv
	$(PYTHON) -m pip install -r requirements.txt
	# fgtools commits can share a package version. Verify the installed Git pin.
	@pin="$$(sed -n '/^fgtools @ /p' requirements.txt)"; \
	if ! $(PYTHON) -m pip freeze | grep -Fxq "$$pin"; then \
		$(PYTHON) -m pip install --no-deps --force-reinstall "$$pin" && \
		$(PYTHON) -m pip freeze | grep -Fx "$$pin"; \
	fi
	$(FGTOOLS) install-tools

# make venv
# Another name for `make setup`. The Google Fonts packager runs `make venv`
# when it builds the fonts with the environment of this project (--their-venv).
venv: setup

# make customize FAMILY="My Face" DESIGNER="Name" EMAIL=me@example.com
# Run it once, after you make a repository from the template. It renames the
# family in the sources, the documents and the configuration. REPOSITORY=...
# also sets the URL of the repository.
customize: ## Rename the template once: make customize FAMILY="My Face" DESIGNER="Name" EMAIL=me@example.com
	@test -n "$(FAMILY)" || { echo 'Set FAMILY="My Face" DESIGNER="Name" EMAIL=me@example.com' >&2; exit 2; }
	$(FGTOOLS) customize --family "$(FAMILY)" --designer "$(DESIGNER)" --email "$(EMAIL)" $(if $(REPOSITORY),--repository "$(REPOSITORY)",)

##@ Build and test

# make build
# Builds the fonts with the recipe in sources/config.yaml.
build: ## Build the fonts into fonts/ with fontc
	$(FGTOOLS) build

# make test
# Builds, then runs every check. CI runs it on each push. Run it before a commit.
#   1. The repository: each file is in the folder where Font.Garden projects
#      keep it, and each file and `make` target that a document names exists.
#   2. The fonts, with Fontspector: the Google Fonts checks, the Font.Garden
#      checks and the checks of this font in sources/fontspector_checks.py.
# It skips only the known faults in [qa.exclude] of CONTEXT.md, each with
# its reason, so that a FAIL is a new fault. The font is ready for release
# when that list is empty. Some Google Fonts checks need the internet.
# The reports are in output/qa/.
test: $(BUILD) ## Build, then run every check, except the known faults in CONTEXT.md
	$(FGTOOLS) check-repository
	$(FGTOOLS) qa

# make test-google-fonts
# The Google Fonts checks of `make test` only.
test-google-fonts: $(BUILD) ## Build, then run only the Google Fonts checks
	$(FGTOOLS) qa --checks google-fonts

# make test-fontgarden
# The Font.Garden checks and the checks of this font, of `make test` only.
test-fontgarden: $(BUILD) ## Build, then run only the Font.Garden checks and the checks of this font
	$(FGTOOLS) qa --checks fontgarden

##@ Design work

# make status
# Counts the mark colors of the glyphs, which are their states, and writes
# the counts to STATUS.md.
status: ## Count the glyphs of each mark color into STATUS.md
	$(FGTOOLS) status

# make queue
# Lists the glyphs that are not green, with the glyphs that most composites
# wait on first.
queue: ## List the glyphs that are not green, the ones that most composites use first
	$(FGTOOLS) queue

# make check-design GLYPHS="n a"
# Checks glyphs against the rules and the values in CONTEXT.md. Without
# GLYPHS, it checks every glyph that is not green.
check-design: ## Check glyphs against the rules of CONTEXT.md: make check-design GLYPHS="n a"
	$(FGTOOLS) check-design $(if $(GLYPHS),$(GLYPHS),--not-green)

# make check-changes
# Compares the sources with BASE. Run it after an agent edits glyphs. It fails
# when a green glyph changed, or when the contours of a glyph changed and the
# glyph is not purple. GLYPHS="n a" limits it to some glyphs.
check-changes: ## Check the source changes since main, or BASE=...: green glyphs unchanged, changed glyphs purple
	$(FGTOOLS) check-changes --base "$(BASE)" $(if $(GLYPHS),--glyphs "$(GLYPHS)",)

# make render GLYPHS="a n"
# Draws glyphs large in one picture for review: the change since BASE, the
# filled glyph, its points, the reference fonts and the glyph in a block of text.
render: ## Draw glyphs large for review into output/render/: make render GLYPHS="a n"
	@test -n "$(GLYPHS)" || { echo 'Name the glyphs: make render GLYPHS="a n"' >&2; exit 2; }
	$(FGTOOLS) render "$(GLYPHS)" --base "$(BASE)"

# make diff
# Builds BASE and the working tree, and compares the fonts with diffenator3.
# The reports are in output/diff/.
diff: ## Build main, or BASE=..., and the working tree, and compare them with diffenator3 into output/diff/
	$(FGTOOLS) diff --base "$(BASE)"

# make reference-fonts
# Downloads the reference fonts that CONTEXT.md lists into reference-fonts/,
# which Git ignores. Runebender and `make proof-web` show them beside this font.
reference-fonts: ## Download the reference fonts that CONTEXT.md lists into reference-fonts/
	$(FGTOOLS) fetch-reference-fonts --project

# make runebender
# Opens the designspace in the Runebender font editor, or the UFO if there is
# no designspace.
runebender: ## Open the sources in Runebender
	runebender "$(firstword $(wildcard sources/*.designspace) $(wildcard sources/*.ufo))" &

##@ Proofs, specimen and media

# The proof, the specimen and the media use one layout system: the lattice of
# the typeface. Its numbers are the defaults of fgtools, and a `[layout]`
# block in CONTEXT.md changes them. A checker verifies each
# layout, and DesignBot draws it. A video also needs `ffmpeg`. The output is
# in output/, which Git ignores. The last line of each target is `Open:` and
# the file to look at.

# make index
# Refresh the page from the files already in output/. No font or artwork is rendered.
index: ## Refresh output/index.html from the existing proofs, specimen, images and animations
	$(FGTOOLS) index

# make formats
# Lists the names that the targets below take: the formats of the media, the
# canvases, and the pages of the proof and of the specimen.
formats: ## List the names that FORMAT, CANVAS and PAGE take
	$(FGTOOLS) media --list

# make proof
# Builds, then writes the print proof to output/proof/proof.pdf. It is for the
# designer, to find faults: the character set, the sizes, reading text,
# spacing, kerning, diacritics, the weight axis and the tables of the Arabic
# script. The short lines of sources/proof-samples.toml are in it.
# Some pages only: make proof PAGE="spacing kerning"
proof: $(BUILD) ## Build, then write the print proof to output/proof/proof.pdf, or its pages PAGE=...
	$(FGTOOLS) media --proof $(PAGE)
	$(FGTOOLS) index

# make proofs
# Open output/index.html to review the four PDFs alongside existing media.
# PAGE selects the detail pages of the Full Proof.
proofs: $(BUILD) ## Render the Print and Full proofs, their grid editions and the review index
	$(FGTOOLS) proofs $(PAGE)
	$(FGTOOLS) index

# make specimen
# Builds, then writes the print specimen to output/specimen/. It is for a
# reader: the formats of the marketing media on A4 pages.
# Some pages only: make specimen PAGE=words
specimen: $(BUILD) ## Build, then write the print specimen to output/specimen/, or its pages PAGE=...
	$(FGTOOLS) media --specimen $(PAGE)
	$(FGTOOLS) index

# make media
# Builds, then renders the images, carousels and videos for the social
# platforms into output/media/. The combined review page is output/index.html.
# The brand of this font is documentation/media/brand.toml.
# A part only:
#   make media FORMAT=videos                one kind: images, carousels or videos
#   make media FORMAT="words glyph"         some formats; `glyph` is the technical image
#   make media FORMAT=weight-axis CANVAS=landscape    one format on one canvas
#   make media LATTICE=1                    also each picture with the lattice drawn on it
# A family can supply DesignBot scripts for additional animations. Run them
# with the unfiltered project media so the published index has their MP4s.
media: $(BUILD) ## Render all marketing media, or filter with FORMAT=... CANVAS=...
media-generic: $(BUILD) ## Render the shared Font.Garden layouts with this family's branding
media-custom: $(BUILD) ## Render this family's own media layouts
ifneq ($(X_ANIMATIONS),)
media media-custom: $(if $(strip $(FORMAT)$(CANVAS)),,x-animation)
endif
media media-generic media-custom:
	$(FGTOOLS) media $(if $(filter media-%,$@),--layouts $(patsubst media-%,%,$@)) $(FORMAT) $(if $(CANVAS),--canvas $(CANVAS),) $(if $(LATTICE),--lattice,)
	$(FGTOOLS) index

# make x-animation ANIMATION=weight-axis
# Each optional DesignBot script renders its clips into output/x/. With no name, run every script.
x-animation: $(if $(X_ANIMATIONS),$(BUILD)) ## Render the family's X clips, or one script with ANIMATION=name
	@set -e; rendered=; \
	for script in documentation/media/x/animations/*.rs; do \
		test -f "$$script" || continue; \
		name=$${script##*/}; \
		if test -n "$$ANIMATION" && test "$${name%.rs}" != "$$ANIMATION"; then continue; fi; \
		.venv/bin/designbot "$$script"; rendered=1; \
	done; \
	if test -n "$$rendered"; then $(FGTOOLS) index; \
	elif test -n "$$ANIMATION"; then printf 'Unknown X animation: %s\n' "$$ANIMATION" >&2; exit 2; \
	else echo "This family has no X animation scripts."; fi

# make copy-format FORMAT=002 AS=myface-001 keeps both layouts.
# make copy-format FORMAT=words overrides words for this family.
# Make defines AS as the system assembler. Use it only when the caller supplies AS= on the command line.
copy-format: ## Copy a shared layout for the family, optionally under a new ID with AS=...
	@test -n "$(FORMAT)" || { echo 'Name the format: make copy-format FORMAT=words' >&2; exit 2; }
	$(FGTOOLS) media --copy "$(FORMAT)" $(if $(and $(filter command,$(origin AS)),$(strip $(AS))),--as "$(AS)",)

# make site packages the finished assets for review or GitHub Pages.
site: index ## Package the existing index, proofs and media in output/site/
	$(FGTOOLS) site

# make release-site rebuilds all the collections before packaging.
release-site: proofs specimen media ## Render the complete set, then package it for release
	$(MAKE) site

# make proof-web
# Builds, then serves this font beside the fonts of reference-fonts/ in a
# browser, at one size and weight.
proof-web: $(BUILD) ## Build, then serve the font beside the fonts of reference-fonts/ in a browser
	$(FGTOOLS) proof-web --current

##@ Housekeeping

# make clean
# Removes fonts/ and output/. `make build` makes them again.
clean: ## Remove fonts/ and output/
	rm -rf fonts output

.PHONY: help setup venv customize build test test-google-fonts test-fontgarden status queue check-design check-changes render diff reference-fonts runebender index formats proof proofs specimen media media-generic media-custom x-animation copy-format site release-site proof-web clean
