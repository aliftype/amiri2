NAME=AmiriNext

FONTDIR=fonts
BUILDDIR=build
SOURCEDIR=sources
SCRIPTDIR=scripts
DOCDIR=documentation
FONTS=${NAME}-Regular ${NAME}-Bold
DIST=${NAME}-${VERSION}

PY ?= python3

TTF=${FONTS:%=${FONTDIR}/%.ttf}
HTML=${DOCDIR}/Documentation-Arabic.html

TAG=$(shell git describe --tags --abbrev=0)
VERSION=${TAG:v%=%}

MAKEFLAGS := -r -s

export SOURCE_DATE_EPOCH ?= $(shell stat -c "%Y" ${SOURCEDIR}/${NAME}.glyphspackage)

.SECONDARY:
.PHONY: all clean ttf web pack

all: ttf

ttf: ${TTF}
doc: ${HTML}

${BUILDDIR}/%.glyphspackage: ${SOURCEDIR}/%.glyphspackage
	$(info   PRE    ${@F})
	mkdir -p ${BUILDDIR}
	${PY} ${SCRIPTDIR}/setversion.py $< $@ ${VERSION}

${BUILDDIR}/%.designspace: ${BUILDDIR}/%.glyphspackage
	$(info   GEN    ${@F})
	${PY} -m glyphsLib glyphs2ufo --minimal --generate-GDEF --no-preserve-glyphsapp-metadata --output-dir=${BUILDDIR} $<

${BUILDDIR}/%.ufo: ${BUILDDIR}/${NAME}.designspace
	$(info   GEN    ${@F})

${FONTDIR}/%.ttf: ${BUILDDIR}/%.ufo
	$(info   GEN    ${@F})
	${PY} -m fontmake $< --output ttf --output-path=$@ --verbose=WARNING

${DOCDIR}/Documentation-Arabic.html: ${DOCDIR}/Documentation-Arabic.md
	$(info   GEN    ${@F})
	pandoc $< -o $@ -f markdown-smart -t html -s -c Documentation-Arabic.css

clean:
	rm -rfv ${TTF} ${HTML}

distclean: clean
	rm -rf ${DIST}{,.zip}

dist: ttf pack doc
	echo "   DIST	${DIST}"
	rm -rf ${DIST}{,.zip}
	install -Dm644 -t ${DIST} LICENSE
	install -Dm644 -t ${DIST} ${TTF}
	install -Dm644 -t ${DIST} README.md
	install -Dm644 -t ${DIST} README-Arabic.md
	install -Dm644 -t ${DIST} NEWS.md
	install -Dm644 -t ${DIST} NEWS-Arabic.md
	install -Dm644 -t ${DIST} ${HTML}
	echo "   ZIP  ${DIST}"
	zip -rq ${DIST}.zip ${DIST}
