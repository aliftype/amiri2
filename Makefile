.PHONY: all clean ttf web pack

NAME=AmiriNext
TAG=$(shell git describe --tags --abbrev=0)
VERSION=$(TAG:v%=%)

SRC=sources
BUILDDIR=build
SCRIPTSDIR=scripts
FONTSDIR=fonts
DOC=documentation
FONTS=$(NAME)-Regular $(NAME)-Bold
DIST=$(NAME)-$(VERSION)

PY ?= python

TTF=$(FONTS:%=${FONTSDIR}/%.ttf)
HTML=$(DOC)/Documentation-Arabic.html

export SOURCE_DATE_EPOCH ?= 0

.SECONDARY:

all: ttf

ttf: $(TTF)
doc: $(HTML)

$(BUILDDIR)/%.glyphspackage: $(SRC)/%.glyphspackage
	@echo "   PREPARE  $(@F)"
	@mkdir -p $(BUILDDIR)
	@$(PY) $(SCRIPTSDIR)/setversion.py $< $@ $(VERSION)

$(BUILDDIR)/%.designspace: $(BUILDDIR)/%.glyphspackage
	@echo "   UFO	$@"
	@$(PY) -m glyphsLib glyphs2ufo --minimal --generate-GDEF --no-preserve-glyphsapp-metadata --output-dir=$(BUILDDIR) $<

$(BUILDDIR)/%.ufo: $(BUILDDIR)/$(NAME).designspace
	@echo "   UFO	$@"

${FONTSDIR}/%.ttf: $(BUILDDIR)/%.ufo
	@echo "   GEN	$@"
	@$(PY) -m fontmake $< --output ttf --output-path=$@ --verbose=WARNING

$(DOC)/Documentation-Arabic.html: $(DOC)/Documentation-Arabic.md
	@echo "   GEN	$@"
	@pandoc $< -o $@ -f markdown-smart -t html -s -c Documentation-Arabic.css

clean:
	rm -rfv $(TTF) $(HTML)

distclean: clean
	rm -rf $(DIST){,.zip}

dist: ttf pack doc
	@echo "   DIST	$(DIST)"
	@rm -rf $(DIST){,.zip}
	@install -Dm644 -t $(DIST) LICENSE
	@install -Dm644 -t $(DIST) $(TTF)
	@install -Dm644 -t $(DIST) README.md
	@install -Dm644 -t $(DIST) README-Arabic.md
	@install -Dm644 -t $(DIST) NEWS.md
	@install -Dm644 -t $(DIST) NEWS-Arabic.md
	@install -Dm644 -t $(DIST) $(HTML)
	@echo "   ZIP  $(DIST)"
	@zip -rq $(DIST).zip $(DIST)
