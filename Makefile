# Build the book: make help
NAME     := it-sicherheit
OUT      := build
CHAPTERS := $(sort $(wildcard chapters/*/content/*.md))
IMAGES   := $(sort $(wildcard chapters/*/images/*.svg))
DIAGRAMS := $(sort $(wildcard chapters/*/scripts/diagrams.py))
GLOSSARY := chapters/21-glossar/scripts/glossary.py

PANDOC   ?= pandoc
PYTHON   ?= python3
PDFENGINE ?= xelatex

# rebase_relative_paths: image links are relative to the chapter file
COMMON   := --from=markdown+lists_without_preceding_blankline+rebase_relative_paths \
            --metadata-file=metadata.yaml --lua-filter=tools/book.lua \
            --standalone
DEPS     := $(CHAPTERS) $(IMAGES) metadata.yaml tools/book.lua Makefile

# Style templates: open them in Word or LibreOffice and change the styles
REFDOCX  := tools/reference.docx
REFODT   := tools/reference.odt

.PHONY: all html docx odt pdf check open-marks diagrams glossary release clean help
.DELETE_ON_ERROR:

all: html docx odt pdf        ## Build all four formats
html: $(OUT)/$(NAME).html     ## One HTML file with embedded images
docx: $(OUT)/$(NAME).docx     ## Word
odt:  $(OUT)/$(NAME).odt      ## LibreOffice
pdf:  $(OUT)/$(NAME).pdf      ## PDF through LaTeX

$(OUT):
	mkdir -p $@

$(OUT)/$(NAME).html: $(DEPS) tools/book.css | $(OUT)
	$(PANDOC) $(COMMON) --embed-resources --css=tools/book.css -o $@ $(CHAPTERS)

$(OUT)/$(NAME).docx: $(DEPS) $(REFDOCX) | $(OUT)
	$(PANDOC) $(COMMON) --reference-doc=$(REFDOCX) -o $@ $(CHAPTERS)

$(OUT)/$(NAME).odt: $(DEPS) $(REFODT) | $(OUT)
	$(PANDOC) $(COMMON) --reference-doc=$(REFODT) -o $@ $(CHAPTERS)

$(OUT)/$(NAME).pdf: $(DEPS) tools/pdf.tex | $(OUT)
	$(PANDOC) $(COMMON) --number-sections -M toc-depth=1 --pdf-engine=$(PDFENGINE) -H tools/pdf.tex -o $@ $(CHAPTERS)

check:                        ## Find missing images and broken SVG files
	@fail=0; \
	for md in $(CHAPTERS); do \
	  for img in $$(grep -oE '\]\([^)]+\.svg\)' "$$md" | sed 's/^](//; s/)$$//' | sort -u); do \
	    [ -f "$$(dirname "$$md")/$$img" ] || { echo "Missing image: $$img in $$md"; fail=1; }; done; done; \
	for svg in $(IMAGES); do \
	  rsvg-convert "$$svg" >/dev/null || { echo "Broken SVG: $$svg"; fail=1; }; done; \
	[ $$fail -eq 0 ] && echo "Images are fine"; exit $$fail

open-marks:                   ## List open [PRÜFEN] marks
	@grep -nE '\[PRÜFEN' $(CHAPTERS) || echo "No open marks"

diagrams:                     ## Redraw the diagrams from the chapter scripts
	@set -e; for script in $(DIAGRAMS); do PYTHONPATH=tools $(PYTHON) "$$script"; done

glossary:                     ## Rebuild the glossary chapter and check its terms
	@$(PYTHON) $(GLOSSARY)

release: check                ## Like all, but stops at open [PRÜFEN] marks
	@if grep -nE '\[PRÜFEN' $(CHAPTERS); then echo "Stopped: open marks"; exit 1; fi
	$(MAKE) all

clean:                        ## Delete the results
	rm -rf $(OUT)

help:                         ## This overview
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | sed -E 's/^([a-z-]+):.*## /\1|/' | awk -F'|' '{printf "  %-11s %s\n",$$1,$$2}'
