
%.pdf: %.md
	pandoc $< \
		--metadata=papersize=a4 \
		--metadata=lang=gb \
		--metadata=bookmarks=true \
		--metadata=colorlinks=true \
		--output $@
