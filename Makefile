# Build the book: make help
NAME     := it-sicherheit
OUT      := build
# Order of the chapters, and the numbers of the parts that already have chapters
LABELS   := $(shell awk '/^[a-z]/' chapters/order.txt)
PARTS    := $(shell awk '/^[^a-z]/ {n++} /^[a-z]/ && !seen[n]++ {print n}' chapters/order.txt)
CHAPTERS := $(foreach label,$(LABELS),chapters/$(label)/content/$(label).md)
IMAGES   := $(sort $(wildcard chapters/*/images/*.svg))
DIAGRAMS := $(sort $(wildcard chapters/*/scripts/diagrams.py))
GLOSSARY := chapters/glossary/scripts/glossary.py

# Every tool runs in a container. The tag follows the content of the Containerfile,
# so a change there builds a new image. "make RUN=" uses the tools of this machine instead.
IMAGE    := localhost/$(NAME)-tools:$(firstword $(shell cksum < Containerfile))
RUN      := podman run --rm --network=none --security-opt label=disable -v "$(CURDIR)":/book $(IMAGE)

# rebase_relative_paths: image links are relative to the chapter file
COMMON   := --from=markdown+lists_without_preceding_blankline+rebase_relative_paths \
            --metadata-file=metadata.yaml --lua-filter=tools/book.lua \
            --standalone
DEPS     := $(CHAPTERS) chapters/order.txt chapters/glossary/scripts/glossary.txt $(IMAGES) metadata.yaml tools/book.lua Makefile Containerfile

PDF      := $(RUN) pandoc $(COMMON) --number-sections -M toc-depth=1 --pdf-engine=xelatex -H tools/pdf.tex
# The tests run in a container of their own, which holds the virtual machines and may change its own
# network. build/lab keeps what takes long: disks and downloads. PODMAN_OPTIONS adds options, for
# example the certificate of a proxy.
TESTS    := $(foreach label,$(LABELS),$(if $(wildcard chapters/$(label)/tests/debian.sh chapters/$(label)/tests/lab.sh),$(label)))
LABEL    ?= $(TESTS)
OPENBSD  ?= 8.0
LAB      := localhost/$(NAME)-lab:$(firstword $(shell cksum < tools/lab/Containerfile))

MARKS    := grep -nE '\[PRÜFEN' $(CHAPTERS)

.PHONY: all image html docx odt pdf parts check test open-marks diagrams glossary release clean help
.DELETE_ON_ERROR:

all: html docx odt pdf parts  ## Build all four formats, and one PDF per part
html: $(OUT)/$(NAME).html     ## One HTML file with embedded images
docx: $(OUT)/$(NAME).docx     ## Word
odt:  $(OUT)/$(NAME).odt      ## LibreOffice
pdf:  $(OUT)/$(NAME).pdf      ## PDF through LaTeX
parts: $(PARTS:%=$(OUT)/$(NAME)-teil-%.pdf) ## One PDF per part, each with a glossary of its terms

image:                        ## Build the container image with the tools, if it is missing
ifneq ($(RUN),)
	@podman image exists $(IMAGE) || podman build -t $(IMAGE) - < Containerfile
endif

$(OUT):
	mkdir -p $@

$(OUT)/$(NAME).html: $(DEPS) tools/book.css | $(OUT) image
	$(RUN) pandoc $(COMMON) --embed-resources --css=tools/book.css -o $@ $(CHAPTERS)

# The style templates: open them in Word or LibreOffice and change the styles
$(OUT)/$(NAME).docx $(OUT)/$(NAME).odt: $(OUT)/$(NAME).%: $(DEPS) tools/reference.% | $(OUT) image
	$(RUN) pandoc $(COMMON) --reference-doc=tools/reference.$* -o $@ $(CHAPTERS)

$(OUT)/$(NAME).pdf: $(DEPS) tools/pdf.tex | $(OUT) image
	$(PDF) -o $@ $(CHAPTERS)

$(OUT)/$(NAME)-teil-%.pdf: $(DEPS) tools/pdf.tex | $(OUT) image
	$(PDF) -M part=$* -o $@ $(CHAPTERS)

check: image                  ## Check the order of chapters, sources, images and generated files
	@$(RUN) sh -c 'export PYTHONPATH=tools CHECK=1; fail=0; \
	  python3 tools/check.py || fail=1; \
	  for script in $(GLOSSARY) $(DIAGRAMS); do python3 "$$script" || fail=1; done; \
	  for svg in $(IMAGES); do rsvg-convert "$$svg" >/dev/null || { echo "Broken SVG: $$svg"; fail=1; }; done; \
	  exit $$fail'

test:                         ## Run the tests of the chapters: all, or LABEL="vpn nmap"
	@podman image exists $(LAB) || podman build -t $(LAB) - < tools/lab/Containerfile
	@mkdir -p $(OUT)/lab
	@failed=; for label in $(LABEL); do \
	  podman run --rm --init --privileged $(PODMAN_OPTIONS) -v "$(CURDIR)":/book:ro -v "$(CURDIR)/$(OUT)/lab":/cache \
	    $(LAB) /book/tools/lab/run.sh "$$label" $(OPENBSD) || failed="$$failed $$label"; \
	done; \
	[ -z "$$failed" ] || { echo "Failed:$$failed"; exit 1; }

open-marks:                   ## List open [PRÜFEN] marks
	@$(MARKS) || echo "No open marks"

diagrams: image               ## Redraw the diagrams from the chapter scripts
	@$(RUN) sh -ec 'export PYTHONPATH=tools; for script in "$$@"; do python3 "$$script"; done' sh $(DIAGRAMS)

glossary: image               ## Rebuild the glossary chapter and check its terms
	@$(RUN) python3 $(GLOSSARY)

release: check                ## Like all, but stops at open [PRÜFEN] marks
	@if $(MARKS); then echo "Stopped: open marks"; exit 1; fi
	$(MAKE) all

clean:                        ## Delete the results, and the disks of the tests
	rm -rf $(OUT)

help:                         ## This overview
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | sed -E 's/^([a-z-]+):.*## /\1|/' | awk -F'|' '{printf "  %-11s %s\n",$$1,$$2}'
