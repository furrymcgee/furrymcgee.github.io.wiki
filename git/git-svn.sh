
# Join subversion and github repositories

## Checkout btonline-btech and btmux repositories
bash -e -x <<-CHECKOUT
	# Clone a new master from svn origin
	git svn clone svn://svn.code.sf.net/p/btonline-btech/code .
	git checkout master -b btonline-btech
	git remote add btmux http://github.com/gtaylor/btmux
	git fetch btmux master
	git checkout btmux/master -b btmux/master
CHECKOUT

## Merge repositories with git-subtree and git-rebase
bash -e -x <<-'BASH'
	git checkout btonline-btech
	git ls-tree --name-only btonline-btech -- btmux/trunk btmux/tags/ btmux/branches/ | \
	while read; do

		# Split the subtree from btonline-btech
		git checkout btonline-btech
		git subtree -q split --prefix $REPLY | xargs git checkout -q

		# Find a commit prior initial git-svn-id and rebase subtree onto btmux
		git log heads/btmux/master | grep '^commit\|git-svn-id:' | \
		grep -B1 -f <( git log heads/btmux/master | \
		perl -n -l <(cat \
<<-PERL
					# Perl returns git-svn-id less then initial git-svn-id
					/git-svn-id: / and
					/(?<=@)[[:digit:]]+(?= )/ and
					$& <= $(
						# Get initial git-svn-id of subtree in a subshell
						git log HEAD | \
						grep -o -P '(?<=@)[[:digit:]]+(?= )' | \
						tail -n 1
					)
					? print $&
					: undef
PERL
			) | sed -e 's/^/@/' -e 's/$/ /'
		) | \
		grep commit | head -n1 | cut -d' ' -f2 | \
		xargs git rebase -q --strategy-option=theirs $(
			git log HEAD | grep '^commit\|git-svn-id:' | tail -n2 | \
			grep -o -P '(?<=commit )[[:alnum:]]*$'
		) HEAD --onto 2>&- && \
		git checkout -b $REPLY && \
		git checkout -q btonline-btech && \
		git rm -q -r $REPLY && \
		git stash || \
		git rebase --abort
	done
BASH

