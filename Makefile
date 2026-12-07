server:
	bundle exec jekyll serve	

post:
	./new-post.sh $(if $(slug),$(slug) "$(title)")

rename:
	./rename-post.sh $(args)

draft:
	./new-post.sh -D $(if $(slug),$(slug) "$(title)")

publish:
	./publish-post.sh $(slug)

drafts:
	bundle exec jekyll serve --drafts

check:
	./check.sh

webp:
	./make-webp.sh $(args)
