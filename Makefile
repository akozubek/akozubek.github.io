server:
	bundle exec jekyll serve	

post:
	./new-post.sh $(if $(slug),$(slug) "$(title)")

rename:
	./rename-post.sh $(args)
