# Build the book: make help
NAME     := it-sicherheit
OUT      := build
# Order of the chapters, and the numbers of the parts that already have chapters
LABELS   := $(shell awk '/^[a-z]/' chapters/order.txt)
PARTS    := $(shell awk '/^[^a-z]/ {n++} /^[a-z]/ && !seen[n]++ {print n}' chapters/order.txt)
CHAPTERS := $(foreach label,$(LABELS),chapters/$(label)/content/$(label).md)
IMAGES   := $(sort $(wildcard chapters/*/images/*.svg))
DIAGRAMS := $(sort $(wildcard chapters/*/scripts/diagrams.py))
GLOSSARY := chapters/glossar/scripts/glossary.py

# Every tool runs in a container. The tag follows the content of the Containerfile,
# so a change there builds a new image. "make RUN=" uses the tools of this machine instead.
IMAGE    := localhost/$(NAME)-tools:$(firstword $(shell cksum < Containerfile))
RUN      := podman run --rm --network=none --security-opt label=disable -v "$(CURDIR)":/book $(IMAGE)

# rebase_relative_paths: image links are relative to the chapter file
COMMON   := --from=markdown+lists_without_preceding_blankline+rebase_relative_paths \
            --metadata-file=metadata.yaml --lua-filter=tools/book.lua \
            --standalone
DEPS     := $(CHAPTERS) chapters/order.txt $(IMAGES) metadata.yaml tools/book.lua Makefile Containerfile

# Style templates: open them in Word or LibreOffice and change the styles
REFDOCX  := tools/reference.docx
REFODT   := tools/reference.odt

.PHONY: all image html docx odt pdf parts check open-marks diagrams glossary release clean help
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

$(OUT)/$(NAME).docx: $(DEPS) $(REFDOCX) | $(OUT) image
	$(RUN) pandoc $(COMMON) --reference-doc=$(REFDOCX) -o $@ $(CHAPTERS)

$(OUT)/$(NAME).odt: $(DEPS) $(REFODT) | $(OUT) image
	$(RUN) pandoc $(COMMON) --reference-doc=$(REFODT) -o $@ $(CHAPTERS)

$(OUT)/$(NAME).pdf: $(DEPS) tools/pdf.tex | $(OUT) image
	$(RUN) pandoc $(COMMON) --number-sections -M toc-depth=1 --pdf-engine=xelatex -H tools/pdf.tex -o $@ $(CHAPTERS)

$(OUT)/$(NAME)-teil-%.pdf: $(DEPS) tools/pdf.tex | $(OUT) image
	$(RUN) pandoc $(COMMON) --number-sections -M toc-depth=1 -M part=$* --pdf-engine=xelatex -H tools/pdf.tex -o $@ $(CHAPTERS)

check: image                  ## Find missing images and broken SVG files
	@fail=0; \
	for dir in chapters/*/; do \
	  grep -qx "$$(basename "$$dir")" chapters/order.txt || { echo "Not in chapters/order.txt: $$dir"; fail=1; }; done; \
	for md in $(CHAPTERS); do \
	  for img in $$(grep -oE '\]\([^)]+\.svg\)' "$$md" | sed 's/^](//; s/)$$//' | sort -u); do \
	    [ -f "$$(dirname "$$md")/$$img" ] || { echo "Missing image: $$img in $$md"; fail=1; }; done; done; \
	$(RUN) sh -c 'fail=0; for svg in "$$@"; do \
	  rsvg-convert "$$svg" >/dev/null || { echo "Broken SVG: $$svg"; fail=1; }; done; exit $$fail' sh $(IMAGES) || fail=1; \
	[ $$fail -eq 0 ] && echo "Images are fine"; exit $$fail

open-marks:                   ## List open [PRÜFEN] marks
	@grep -nE '\[PRÜFEN' $(CHAPTERS) || echo "No open marks"

diagrams: image               ## Redraw the diagrams from the chapter scripts
	@$(RUN) sh -ec 'export PYTHONPATH=tools; for script in "$$@"; do python3 "$$script"; done' sh $(DIAGRAMS)

glossary: image               ## Rebuild the glossary chapter and check its terms
	@$(RUN) python3 $(GLOSSARY)

release: check                ## Like all, but stops at open [PRÜFEN] marks
	@if grep -nE '\[PRÜFEN' $(CHAPTERS); then echo "Stopped: open marks"; exit 1; fi
	$(MAKE) all

clean:                        ## Delete the results
	rm -rf $(OUT)

help:                         ## This overview
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | sed -E 's/^([a-z-]+):.*## /\1|/' | awk -F'|' '{printf "  %-11s %s\n",$$1,$$2}'
