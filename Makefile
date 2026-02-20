# =============================================================================
# Makefile — Dev & Ops Knowledge Base
# Build LaTeX documents into PDF
# =============================================================================

LATEXMK  = latexmk
LATEX    = pdflatex
FLAGS    = -pdf -interaction=nonstopmode -halt-on-error -output-directory=../build
BUILDDIR = build

# Master book
MASTER   = master.tex

# Individual section main files (standalone compilable)
SECTIONS = $(wildcard ??-*/main.tex)

.PHONY: all master sections clean help

# Default: build everything
all: master

# Build the complete book
master: $(BUILDDIR)
	$(LATEXMK) $(FLAGS) -output-directory=$(BUILDDIR) $(MASTER)

# Build a specific section standalone (e.g., make section S=01-foundations)
section: $(BUILDDIR)
	@if [ -z "$(S)" ]; then \
		echo "Usage: make section S=01-foundations"; \
		exit 1; \
	fi
	cd $(S) && $(LATEXMK) $(FLAGS) main.tex

# Create build directory
$(BUILDDIR):
	mkdir -p $(BUILDDIR)

# Clean build artifacts
clean:
	rm -rf $(BUILDDIR)/*.aux $(BUILDDIR)/*.log $(BUILDDIR)/*.toc \
	       $(BUILDDIR)/*.out $(BUILDDIR)/*.fls $(BUILDDIR)/*.fdb_latexmk \
	       $(BUILDDIR)/*.synctex.gz $(BUILDDIR)/*.bbl $(BUILDDIR)/*.blg

# Full clean including PDFs
distclean:
	rm -rf $(BUILDDIR)

# Quick build (single pass, no cross-references)
quick: $(BUILDDIR)
	$(LATEX) -output-directory=$(BUILDDIR) $(MASTER)

help:
	@echo "Dev & Ops Knowledge Base - Build System"
	@echo "========================================"
	@echo ""
	@echo "  make              Build complete book (master.pdf)"
	@echo "  make master       Build complete book"
	@echo "  make section S=X  Build standalone section (e.g., S=01-foundations)"
	@echo "  make quick        Single-pass build (fast, no cross-refs)"
	@echo "  make clean        Remove build artifacts (keep PDFs)"
	@echo "  make distclean    Remove everything in build/"
	@echo "  make help         Show this help"
