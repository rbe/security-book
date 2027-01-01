# Build the book: make help
NAME     := it-security
OUT      := build
# The editions. With "en de", a chapter without a translation appears in English (README.md, "The German edition")
LANGS    := en
BOOK_en  := $(NAME)
BOOK_de  := $(NAME)-de
# Order of the chapters, and the numbers of the parts that already have chapters
LABELS   := $(shell awk '/^[a-z]/' chapters/order.txt)
PARTS    := $(shell awk '/^[^a-z]/ {n++} /^[a-z]/ && !seen[n]++ {print n}' chapters/order.txt)
# The German edition shows the English text of a chapter as long as it is not translated
CHAPTERS_en := $(foreach label,$(LABELS),chapters/$(label)/content/$(label).md)
CHAPTERS_de := $(foreach file,$(CHAPTERS_en),$(firstword $(wildcard $(file:.md=.de.md) $(file))))
CHAPTERS := $(sort $(CHAPTERS_en) $(CHAPTERS_de))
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
DEPS     := chapters/order.txt chapters/glossary/scripts/glossary.txt $(IMAGES) metadata.yaml tools/book.lua tools/links.lua Makefile Containerfile
PDF      := --number-sections -M toc-depth=1 --pdf-engine=xelatex -H tools/pdf.tex
# The tests run in a container of their own, which holds the virtual machines and may change its own
# network. build/lab keeps what takes long: disks and downloads. PODMAN_OPTIONS adds options, for
# example the certificate of a proxy.
TESTS    := $(foreach label,$(LABELS),$(if $(wildcard chapters/$(label)/tests/debian.sh chapters/$(label)/tests/lab.sh),$(label)))
LABEL    ?= $(TESTS)
OPENBSD  ?= 8.0
LAB      := localhost/$(NAME)-lab:$(firstword $(shell cksum < tools/lab/Containerfile))

MARKS    := grep -nE '\[CHECK' $(CHAPTERS)

FORMATS  := html docx odt pdf
.PHONY: all en de $(FORMATS) parts image check links test status translated open-marks diagrams glossary code export release clean help
.DELETE_ON_ERROR:

all: $(LANGS)                 ## Build the book in all four formats, and one PDF per part
en:                           ## Only the English edition
de:                           ## Only the German edition, with LANGS="en de"
$(filter-out $(LANGS),en de):
	@echo "The edition \"$@\" is switched off. The Makefile builds: LANGS := $(LANGS)"; exit 1
html:                         ## One HTML file per edition, with embedded images
docx:                         ## Word
odt:                          ## LibreOffice
pdf:                          ## PDF through LaTeX
parts:                        ## One PDF per part, each with a glossary of its terms

image:                        ## Build the container image with the tools, if it is missing
ifneq ($(RUN),)
	@podman image exists $(IMAGE) || podman build -t $(IMAGE) - < Containerfile
endif

$(OUT):
	mkdir -p $@

# The rules for one edition. $(1) is its language.
define EDITION
$(1): $(FORMATS:%=$(OUT)/$(BOOK_$(1)).%) $(PARTS:%=$(OUT)/$(BOOK_$(1))-part-%.pdf)
html: $(OUT)/$(BOOK_$(1)).html
docx: $(OUT)/$(BOOK_$(1)).docx
odt: $(OUT)/$(BOOK_$(1)).odt
pdf: $(OUT)/$(BOOK_$(1)).pdf
parts: $(PARTS:%=$(OUT)/$(BOOK_$(1))-part-%.pdf)

$(OUT)/$(BOOK_$(1)).html: $(CHAPTERS_$(1)) $(DEPS) metadata.$(1).yaml tools/book.css | $(OUT) image
	$$(RUN) pandoc $$(COMMON) --metadata-file=metadata.$(1).yaml --embed-resources --css=tools/book.css -o $$@ $(CHAPTERS_$(1))

# The style templates: open them in Word or LibreOffice and change the styles
$(OUT)/$(BOOK_$(1)).docx $(OUT)/$(BOOK_$(1)).odt: $(OUT)/$(BOOK_$(1)).%: $(CHAPTERS_$(1)) $(DEPS) metadata.$(1).yaml tools/reference.% tools/odt_lines.py | $(OUT) image
	$$(RUN) pandoc $$(COMMON) --metadata-file=metadata.$(1).yaml --reference-doc=tools/reference.$$* -o $$@ $(CHAPTERS_$(1))
	$$(if $$(filter odt,$$*),$$(RUN) python3 tools/odt_lines.py $$@)

$(OUT)/$(BOOK_$(1)).pdf: $(CHAPTERS_$(1)) $(DEPS) metadata.$(1).yaml tools/pdf.tex | $(OUT) image
	$$(RUN) pandoc $$(COMMON) --metadata-file=metadata.$(1).yaml $$(PDF) -o $$@ $(CHAPTERS_$(1))

$(PARTS:%=$(OUT)/$(BOOK_$(1))-part-%.pdf): $(OUT)/$(BOOK_$(1))-part-%.pdf: $(CHAPTERS_$(1)) $(DEPS) metadata.$(1).yaml tools/pdf.tex | $(OUT) image
	$$(RUN) pandoc $$(COMMON) --metadata-file=metadata.$(1).yaml $$(PDF) -M part=$$* -o $$@ $(CHAPTERS_$(1))
endef
$(foreach lang,$(LANGS),$(eval $(call EDITION,$(lang))))

# Runs the filter over a whole edition without writing a book. It stops at a reference that leads nowhere.
READ      = pandoc $(COMMON) --metadata-file=metadata.$(1).yaml -t native -o /dev/null $(CHAPTERS_$(1))

check: image                  ## Check chapters, contents, translations, sources, references, images and generated files
	@$(RUN) sh -c 'export PYTHONPATH=tools CHECK=1; fail=0; \
	  python3 tools/check.py || fail=1; \
	  $(foreach lang,$(LANGS),$(call READ,$(lang)) || fail=1;) \
	  python3 $(GLOSSARY) || fail=1; \
	  for script in $(DIAGRAMS); do for lang in $(LANGS); do BOOK_LANG=$$lang python3 "$$script" || fail=1; done; done; \
	  for svg in $(IMAGES); do rsvg-convert "$$svg" >/dev/null || { echo "Broken SVG: $$svg"; fail=1; }; done; \
	  exit $$fail'

links: image                  ## List where "step 3", "part B" or "rule 7" lead, to read through after a change
	@$(RUN) sh -c 'export LINKS=1; $(foreach lang,$(LANGS),$(call READ,$(lang)) 2>&1;)'

test:                         ## Run the tests of the chapters: all, or LABEL="vpn nmap"
	@podman image exists $(LAB) || podman build -t $(LAB) - < tools/lab/Containerfile
	@mkdir -p $(OUT)/lab
	@failed=; for label in $(LABEL); do \
	  podman run --rm --init --privileged $(PODMAN_OPTIONS) -v "$(CURDIR)":/book:ro -v "$(CURDIR)/$(OUT)/lab":/cache \
	    $(LAB) /book/tools/lab/run.sh "$$label" $(OPENBSD) || failed="$$failed $$label"; \
	done; \
	[ -z "$$failed" ] || { echo "Failed:$$failed"; exit 1; }

status: image                 ## List chapters whose translation is missing or behind
	@$(RUN) python3 tools/translation.py

translated: image             ## CHAPTER=label: note that the German chapter follows the English one
	@$(RUN) python3 tools/translation.py mark $(CHAPTER)

open-marks:                   ## List open [CHECK] marks
	@$(MARKS) || echo "No open marks"

diagrams: image               ## Redraw the diagrams of every edition in LANGS
	@$(RUN) sh -ec 'export PYTHONPATH=tools; for script in "$$@"; do for lang in $(LANGS); do BOOK_LANG=$$lang python3 "$$script"; done; done' sh $(DIAGRAMS)

glossary: image               ## Rebuild the glossary chapter and check its terms
	@$(RUN) python3 $(GLOSSARY)

code: image                   ## Generate the programs of all chapters in build/code, and nothing else
	@rm -rf $(OUT)/code
	@$(RUN) python3 tools/export.py $(OUT)/code
	@echo "Generated: $(OUT)/code"

# A file that left the book must also leave the repository with the code. So every file that Git
# knows there and that is no longer generated is removed. Git keeps the old state.
export:                       ## Run code, then make your clone of security-book-examples the same: EXAMPLES=FOLDER
	@[ -n "$(EXAMPLES)" ] || { echo "Which clone? make export EXAMPLES=../security-book-examples"; echo "To generate the programs only: make code"; exit 1; }
	@[ -e "$(EXAMPLES)/.git" ] && git -C "$(EXAMPLES)" remote -v | grep -q security-book-examples || { echo "Not a clone of security-book-examples: $(EXAMPLES)"; exit 1; }
	@[ -z "$$(git -C "$(EXAMPLES)" status --porcelain)" ] || { echo "It has changes that are not committed: $(EXAMPLES)"; exit 1; }
	@$(MAKE) --no-print-directory code
	@git -C "$(EXAMPLES)" -c core.quotePath=false ls-files | while IFS= read -r file; do \
	  [ -e "$(OUT)/code/$$file" ] || git -C "$(EXAMPLES)" rm -q -- "$$file" || exit 1; \
	done
	@cp -R $(OUT)/code/. "$(EXAMPLES)"
	@git -C "$(EXAMPLES)" add -A && git -C "$(EXAMPLES)" status --short
	@echo "Exported to $(EXAMPLES). The list shows what is different, nothing is committed yet."

release: check                ## Like all, but stops at open marks and missing translations
	@if $(MARKS); then echo "Stopped: open marks"; exit 1; fi
ifneq ($(filter de,$(LANGS)),)
	@$(RUN) python3 tools/translation.py --strict || { echo "Stopped: translations. The English edition alone: make release LANGS=en"; exit 1; }
endif
	$(MAKE) all

clean:                        ## Delete the results, and the disks of the tests
	rm -rf $(OUT)

help:                         ## This overview
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | sed -E 's/^([a-z-]+):.*## /\1|/' | awk -F'|' '{printf "  %-11s %s\n",$$1,$$2}'
