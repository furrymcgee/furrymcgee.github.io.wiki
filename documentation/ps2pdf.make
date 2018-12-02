# include this in a makefile to convert documents
# in ${PS2PDF} variable into a ${.DEFAULT_GOAL}.pdf

.INTERMEDIATE: pdfmarks ${PS2PDF}

ifdef PS2PDF
${.DEFAULT_GOAL}.ps: ${PS2PDF}
	psmerge $^ > $@

# gs(1): -q switch, to prevent Ghostscript
# from writing messages to standard output
${.DEFAULT_GOAL}.pdf: pdfmarks ${.DEFAULT_GOAL}.ps
	gs	-q -sOutputFile=- -sDEVICE=pdfwrite \
		-dPrinted=false -dBATCH -dNOPAUSE \
		-dPDFSETTINGS=/ebook -DSAFER \
	$^ | ./pdf2md5.sh > $@
endif

# http://milan.kupcevic.net/ghostscript-ps-pdf/ 
.ONESHELL:
pdfmarks:
	cat > $@ <<-'EOF'
		[ /Title (Document title)
		  /Author (Author name)
		  /Subject (Subject description)
		  /Keywords (comma, separated, keywords)
		  /ModDate (D:20061204092842)
		  /CreationDate (D:20061204092842)
		  /Creator (application name or creator note)
		  /Producer (PDF producer name or note)
		  /DOCINFO pdfmark
	EOF

%.ps: %.pdf
	< $< pdf2ps - - > $@

%.ps: %.BMP
	convert $< $@

%.ps: %.tif
	convert $< $@

