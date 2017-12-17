# Welcome to the github wiki!

## Some useful git commands to maintain the wiki

### Clone github pages with wiki
git clone --recurse-submodules https://github.com/furrymcgee/furrymcgee.github.io.git  

### Pull the master branch with wiki submodule
git checkout --orphan master  
git remote add origin https://github.com/furrymcgee/furrymcgee.github.io.git  
git remote set-branches origin master  
git pull --recurse-submodules origin master  
git submodule add -b origin/master https://github.com/furrymcgee/furrymcgee.github.io.wiki wiki  
git submodule update --init wiki  
git submodule foreach git pull --strategy-option=ours origin master  
git pull --recurse-submodules --strategy-option=ours origin master  

### Commit changes
git reset HEAD^  
git commit --all --amend  

### Push wiki submodule to production
git branch --set-upstream-to=origin/master  
git push --recurse-submodules=on-demand  
git submodule foreach git push --delete origin master  
git submodule foreach git push --set-upstream origin master  

### Check current remote url and upstream branch
git remote get-url origin  
git config branch.$(git name-rev --name-only HEAD).remote  

### History of current branch
git log --stat --oneline --graph  

### Delete remote wiki branch
git submodule deinit wiki  
git push --delete origin master  
git remote prune origin  

