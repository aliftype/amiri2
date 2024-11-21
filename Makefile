# Copyright (c) 2020-2024 Khaled Hosny
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as
# published by the Free Software Foundation, either version 3 of the
# License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

NAME = AmiriNext

SHELL = bash
MAKEFLAGS := -srj
PYTHON := venv/bin/python3

SOURCEDIR = sources
FONTDIR = fonts
TESTDIR = tests
BUILDDIR = build
DOCDIR = documentation

FONTS = ${FONTDIR}/${NAME}-Regular.ttf ${FONTDIR}/${NAME}-Bold.ttf

GLYPHSFILE = ${SOURCEDIR}/${NAME}.glyphspackage

HTML=${DOCDIR}/Documentation-Arabic.html

export SOURCE_DATE_EPOCH ?= $(shell stat -c "%Y" ${GLYPHSFILE})

TAG = $(shell git describe --tags --abbrev=0)
VERSION = ${TAG:v%=%}
DIST = ${NAME}-${VERSION}


.SECONDARY:
.ONESHELL:
.PHONY: all clean dist ttf test doc

all: ttf
ttf: ${FONTS}
doc: ${HTML}

${BUILDDIR}/${NAME}.designspace: ${GLYPHSFILE}
	$(info   GEN    ${@F})
	${PYTHON} -m glyphsLib glyphs2ufo --minimal --generate-GDEF --no-preserve-glyphsapp-metadata --output-dir=${BUILDDIR} $<

${BUILDDIR}/%.ufo: ${BUILDDIR}/${NAME}.designspace
	$(info   GEN    ${@F})

${FONTDIR}/%.ttf: ${BUILDDIR}/%.ufo
	$(info   GEN    ${@F})
	${PYTHON} -m fontmake $< \
			      --output-path=$@ \
			      -o ttf \
			      --verbose=WARNING \
			      --filter ... \
			      --filter "alifTools.filters::ClearPlaceholdersFilter()" \
			      --filter "alifTools.filters::FontVersionFilter(fontVersion=${VERSION})"

${DOCDIR}/Documentation-Arabic.html: ${DOCDIR}/Documentation-Arabic.md
	$(info   GEN    ${@F})
	pandoc $< -o $@ -f markdown-smart -t html -s -c Documentation-Arabic.css

dist: ${FONTS}
	$(info   DIST   ${DIST}.zip)
	install -Dm644 -t ${DIST} ${FONTS}
	install -Dm644 -t ${DIST} README.md
	install -Dm644 -t ${DIST} LICENSE
	install -Dm644 -t ${DIST} README-Arabic.md
	install -Dm644 -t ${DIST} NEWS.md
	install -Dm644 -t ${DIST} NEWS-Arabic.md
	install -Dm644 -t ${DIST} ${HTML}
	echo "   ZIP  ${DIST}"
	zip -rq ${DIST}.zip ${DIST}

clean:
	rm -rf ${BUILDDIR} ${FONTS} ${DIST} ${DIST}.zip
