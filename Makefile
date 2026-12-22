# Buch bauen: make help
NAME     := it-sicherheit
OUT      := build
CHAPTERS := $(sort $(filter-out 00-%,$(wildcard [0-9][0-9]-*.md)))
IMAGES   := $(wildcard [0-9][0-9]-*.svg)

PANDOC   ?= pandoc
PDFENGINE ?= xelatex

COMMON   := --from=markdown+lists_without_preceding_blankline \
            --metadata-file=metadata.yaml --lua-filter=tools/buch.lua \
            --resource-path=. --standalone
DEPS     := $(CHAPTERS) $(IMAGES) metadata.yaml tools/buch.lua Makefile

# Formatvorlagen: in Word bzw. LibreOffice öffnen und die Stile ändern
REFDOCX  := tools/reference.docx
REFODT   := tools/reference.odt

.PHONY: all html docx odt pdf check offen release clean help
.DELETE_ON_ERROR:

all: html docx odt pdf        ## Alle vier Formate bauen
html: $(OUT)/$(NAME).html     ## Eine HTML-Datei mit eingebetteten Bildern
docx: $(OUT)/$(NAME).docx     ## Word
odt:  $(OUT)/$(NAME).odt      ## LibreOffice
pdf:  $(OUT)/$(NAME).pdf      ## PDF über LaTeX

$(OUT):
	mkdir -p $@

$(OUT)/$(NAME).html: $(DEPS) tools/buch.css | $(OUT)
	$(PANDOC) $(COMMON) --embed-resources --css=tools/buch.css -o $@ $(CHAPTERS)

$(OUT)/$(NAME).docx: $(DEPS) $(REFDOCX) | $(OUT)
	$(PANDOC) $(COMMON) --reference-doc=$(REFDOCX) -o $@ $(CHAPTERS)

$(OUT)/$(NAME).odt: $(DEPS) $(REFODT) | $(OUT)
	$(PANDOC) $(COMMON) --reference-doc=$(REFODT) -o $@ $(CHAPTERS)

$(OUT)/$(NAME).pdf: $(DEPS) tools/pdf.tex | $(OUT)
	$(PANDOC) $(COMMON) --number-sections -M toc-depth=1 --pdf-engine=$(PDFENGINE) -H tools/pdf.tex -o $@ $(CHAPTERS)

check:                        ## Fehlende Bilder und kaputte SVG finden
	@fail=0; \
	for img in $$(grep -hoE '\]\([^)]+\.svg\)' $(CHAPTERS) | sed 's/^](//; s/)$$//' | sort -u); do \
	  [ -f "$$img" ] || { echo "Bild fehlt: $$img"; fail=1; }; done; \
	for svg in $(IMAGES); do \
	  rsvg-convert "$$svg" >/dev/null || { echo "SVG defekt: $$svg"; fail=1; }; done; \
	[ $$fail -eq 0 ] && echo "Bilder in Ordnung"; exit $$fail

offen:                        ## Offene [PRÜFEN]-Stellen auflisten
	@grep -nE '\[PRÜFEN' $(CHAPTERS) || echo "Keine offenen Stellen"

release: check                ## Wie all, bricht aber bei offenen [PRÜFEN]-Stellen ab
	@if grep -nE '\[PRÜFEN' $(CHAPTERS); then echo "Abbruch: offene Stellen"; exit 1; fi
	$(MAKE) all

clean:                        ## Ergebnisse löschen
	rm -rf $(OUT)

help:                         ## Diese Übersicht
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | sed -E 's/^([a-z]+):.*## /\1|/' | awk -F'|' '{printf "  %-10s %s\n",$$1,$$2}'
